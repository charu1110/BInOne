import { describe, expect, it } from "vitest";
import { createLocalJWKSet, exportJWK, generateKeyPair, SignJWT } from "jose";

import { agentFrom, bearerToken, verifyAgent } from "../src/auth";
import { indiaDay, isAllowed, takeScan, type CounterStore } from "../src/limits";
import { interpretResponse, jsonObjectIn } from "../src/read";
import { SCAN_SCHEMA, SYSTEM_PROMPT } from "../src/schema";
import { handle, type Env } from "../src/index";
import { isApprovedInApp } from "../src/approval";

const PROJECT = "binone-test";
const NOW = Math.floor(Date.now() / 1000);

async function signer() {
  const { publicKey, privateKey } = await generateKeyPair("RS256");
  const jwk = { ...(await exportJWK(publicKey)), kid: "k1", alg: "RS256" };
  const keys = createLocalJWKSet({ keys: [jwk] });
  const sign = (claims: Record<string, unknown>, options: { issuer?: string; audience?: string } = {}) =>
    new SignJWT(claims)
      .setProtectedHeader({ alg: "RS256", kid: "k1" })
      .setSubject("agent-1")
      .setIssuer(options.issuer ?? `https://securetoken.google.com/${PROJECT}`)
      .setAudience(options.audience ?? PROJECT)
      .setIssuedAt()
      .setExpirationTime("1h")
      .sign(privateKey);
  return { keys, sign };
}

const phoneClaims = {
  auth_time: NOW - 60,
  phone_number: "+919812345678",
  firebase: { sign_in_provider: "phone" },
};

describe("sign-in check", () => {
  it("reads the bearer token", () => {
    expect(bearerToken("Bearer abc.def")).toBe("abc.def");
    expect(bearerToken("abc.def")).toBeNull();
    expect(bearerToken(null)).toBeNull();
  });

  it("accepts a phone sign-in from this project", async () => {
    const { keys, sign } = await signer();
    const token = await sign(phoneClaims);
    expect(await verifyAgent(`Bearer ${token}`, PROJECT, keys)).toEqual({
      uid: "agent-1",
      email: undefined,
      phone: "+919812345678",
    });
  });

  it("rejects another project's token", async () => {
    const { keys, sign } = await signer();
    const token = await sign(phoneClaims, {
      issuer: "https://securetoken.google.com/someone-else",
      audience: "someone-else",
    });
    expect(await verifyAgent(`Bearer ${token}`, PROJECT, keys)).toBeNull();
  });

  it("rejects a token signed with another key", async () => {
    const real = await signer();
    const forged = await signer();
    const token = await forged.sign(phoneClaims);
    expect(await verifyAgent(`Bearer ${token}`, PROJECT, real.keys)).toBeNull();
  });

  it("rejects temporary (anonymous) accounts", () => {
    expect(
      agentFrom({ sub: "a", auth_time: NOW, firebase: { sign_in_provider: "anonymous" } }, NOW),
    ).toBeNull();
    expect(agentFrom({ sub: "a", auth_time: NOW }, NOW)).toBeNull();
  });

  it("takes a Google sign-in's email only when Google has checked it", () => {
    const google = { sub: "a", auth_time: NOW, firebase: { sign_in_provider: "google.com" } };
    expect(
      agentFrom({ ...google, email: "Agent@Example.com", email_verified: true }, NOW)?.email,
    ).toBe("agent@example.com");
    expect(
      agentFrom({ ...google, email: "agent@example.com", email_verified: false }, NOW)?.email,
    ).toBeUndefined();
  });

  it("rejects a sign-in time in the future", () => {
    expect(
      agentFrom({ sub: "a", auth_time: NOW + 600, firebase: { sign_in_provider: "phone" } }, NOW),
    ).toBeNull();
  });
});

class MemoryStore implements CounterStore {
  values = new Map<string, string>();
  async get(key: string) {
    return this.values.get(key) ?? null;
  }
  async put(key: string, value: string) {
    this.values.set(key, value);
  }
}

describe("daily limit", () => {
  it("uses the date in India", () => {
    // 20:00 UTC on 10 Nov is 01:30 on 11 Nov in India.
    expect(indiaDay(new Date("2026-11-10T20:00:00Z"))).toBe("2026-11-11");
    expect(indiaDay(new Date("2026-11-10T18:00:00Z"))).toBe("2026-11-10");
  });

  it("stops after the limit and starts again the next day", async () => {
    const store = new MemoryStore();
    const day1 = new Date("2026-11-11T06:00:00Z");
    expect(await takeScan(store, "a", 2, day1)).toBe(true);
    expect(await takeScan(store, "a", 2, day1)).toBe(true);
    expect(await takeScan(store, "a", 2, day1)).toBe(false);
    // Another agent has their own count.
    expect(await takeScan(store, "b", 2, day1)).toBe(true);
    expect(await takeScan(store, "a", 2, new Date("2026-11-12T06:00:00Z"))).toBe(true);
  });
});

describe("allow list", () => {
  it("lets in only approved emails or phone numbers", async () => {
    const store = new MemoryStore();
    await store.put("allow:agent@example.com", "1");
    await store.put("allow:+919812345678", "1");
    expect(await isAllowed(store, { email: "agent@example.com" })).toBe(true);
    expect(await isAllowed(store, { phone: "+919812345678" })).toBe(true);
    expect(await isAllowed(store, { email: "stranger@example.com" })).toBe(false);
    expect(await isAllowed(store, {})).toBe(false);
  });
});

describe("approved in the app", () => {
  const ok = new Response("{}", { status: 200 });
  const missing = new Response("{}", { status: 404 });

  it("looks up the invite by email, then phone, then admin", async () => {
    const asked: string[] = [];
    const fetcher = (async (url: string) => {
      asked.push(url);
      return url.endsWith("admins/agent-1") ? ok.clone() : missing.clone();
    }) as unknown as typeof fetch;
    const agent = { uid: "agent-1", email: "a@example.com", phone: "+919812345678" };
    expect(await isApprovedInApp(agent, "token", PROJECT, fetcher)).toBe(true);
    expect(asked.map((u) => u.split("/documents/")[1])).toEqual([
      "invites/a%40example.com",
      "invites/%2B919812345678",
      "admins/agent-1",
    ]);
  });

  it("not found or no connection means not approved", async () => {
    const none = (async () => missing.clone()) as unknown as typeof fetch;
    const broken = (async () => {
      throw new Error("offline");
    }) as unknown as typeof fetch;
    const agent = { uid: "x", email: "b@example.com" };
    expect(await isApprovedInApp(agent, "token", PROJECT, none)).toBe(false);
    expect(await isApprovedInApp(agent, "token", PROJECT, broken)).toBe(false);
  });
});

describe("Claude's answer", () => {
  it("parses the JSON text block", () => {
    const outcome = interpretResponse({
      stop_reason: "end_turn",
      content: [{ type: "text", text: '{"policyNumber":"123"}', citations: null }],
    });
    expect(outcome).toEqual({ kind: "ok", fields: { policyNumber: "123" } });
  });

  it("finds the JSON inside a fence or a sentence", () => {
    expect(jsonObjectIn('```json\n{"a":"1"}\n```')).toEqual({ a: "1" });
    expect(jsonObjectIn('Here it is: {"a":{"b":"2"}} Done.')).toEqual({ a: { b: "2" } });
    expect(jsonObjectIn("no json here")).toBeNull();
    expect(jsonObjectIn('["a"]')).toBeNull();
    expect(jsonObjectIn('{"a": broken}')).toBeNull();
  });

  it("the prompt carries the whole schema", () => {
    expect(SYSTEM_PROMPT).toContain(JSON.stringify(SCAN_SCHEMA));
  });

  it("treats a refusal or a cut-off answer as not readable", () => {
    expect(interpretResponse({ stop_reason: "refusal", content: [] }).kind).toBe("refused");
    expect(
      interpretResponse({
        stop_reason: "max_tokens",
        content: [{ type: "text", text: '{"policy', citations: null }],
      }).kind,
    ).toBe("incomplete");
  });
});

describe("schema", () => {
  // Structured outputs need every object closed; making every field
  // required keeps it under the limit on optional fields.
  function check(node: Record<string, unknown>, path: string) {
    if (node.type === "object") {
      const properties = node.properties as Record<string, Record<string, unknown>>;
      expect(node.additionalProperties, path).toBe(false);
      expect(node.required, path).toEqual(Object.keys(properties));
      for (const [key, child] of Object.entries(properties)) check(child, `${path}.${key}`);
    }
    if (node.type === "array") check(node.items as Record<string, unknown>, `${path}[]`);
    // pattern / enum made the compiled grammar too large for the API (400).
    for (const banned of [
      "minimum",
      "maximum",
      "minLength",
      "maxLength",
      "format",
      "pattern",
      "enum",
    ]) {
      expect(node[banned], `${path} uses ${banned}`).toBeUndefined();
    }
  }

  it("stays small: no patterns, enums or unsupported keywords", () => {
    check(SCAN_SCHEMA as Record<string, unknown>, "$");
  });
});

describe("requests", () => {
  const env = {
    FIREBASE_PROJECT_ID: PROJECT,
    MAX_UPLOAD_MB: "30",
    DAILY_SCAN_LIMIT: "100",
    SCAN_COUNTS: new MemoryStore(),
  } as unknown as Env;

  it("only answers POST /scan", async () => {
    const response = await handle(new Request("https://x.dev/other"), env);
    expect(response.status).toBe(404);
  });

  it("needs a sign-in token", async () => {
    const response = await handle(
      new Request("https://x.dev/scan", { method: "POST", body: "x" }),
      env,
    );
    expect(response.status).toBe(401);
    expect(await response.json()).toEqual({ error: "signInNeeded" });
  });
});
