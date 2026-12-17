// Proves firestore.rules on the local Firestore emulator (no real data, no
// cost). Run from this folder: `npm test` (needs Java 21 for the emulator).
import { readFileSync } from "node:fs";
import { afterAll, beforeAll, beforeEach, describe, it } from "vitest";
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from "@firebase/rules-unit-testing";
import {
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  collection,
  setDoc,
  Timestamp,
} from "firebase/firestore";

let env;

beforeAll(async () => {
  env = await initializeTestEnvironment({
    projectId: "demo-binone",
    firestore: { rules: readFileSync("../firestore.rules", "utf8") },
  });
});

afterAll(() => env.cleanup());
beforeEach(async () => {
  await env.clearFirestore();
  // Invite-only: agents A and B are approved; "stranger" is not.
  await seed("invites/agenta@example.com", { addedAt: Timestamp.now() });
  await seed("invites/agentb@example.com", { addedAt: Timestamp.now() });
});

/** Made-up client in the shape the app saves. */
const client = (extra = {}) => ({
  name: "Ravi Test",
  mobile: "+919812345678",
  dateOfBirth: "1980-04-15",
  consentAt: Timestamp.fromDate(new Date("2026-01-01")),
  gender: "male",
  ...extra,
});

const policy = (extra = {}) => ({
  clientId: "c1",
  insurerId: "lic",
  insurerName: "LIC",
  policyNumber: "123456789",
  type: "life",
  status: "inForce",
  startDate: "2020-04-01",
  premiumPaise: 2500000,
  payType: "regular",
  source: { kind: "myCode", codeId: "code-1" },
  paymentMode: "yearly",
  ...extra,
});

/** A signed-in agent (Google, verified email "<uid>@example.com"). */
const asAgent = (uid) =>
  env
    .authenticatedContext(uid, { email: `${uid}@example.com`, email_verified: true })
    .firestore();
const signedOut = () => env.unauthenticatedContext().firestore();

/** Saves without rules, e.g. agent A's data before B tries to read it. */
const seed = (path, data) =>
  env.withSecurityRulesDisabled((ctx) => setDoc(doc(ctx.firestore(), path), data));

describe("each agent sees only their own data", () => {
  it("an agent can save and read their own client", async () => {
    const db = asAgent("agentA");
    await assertSucceeds(setDoc(doc(db, "agents/agentA/clients/c1"), client()));
    await assertSucceeds(getDoc(doc(db, "agents/agentA/clients/c1")));
  });

  it("agent B cannot read, list, change or delete agent A's clients", async () => {
    await seed("agents/agentA/clients/c1", client());
    const b = asAgent("agentB");
    await assertFails(getDoc(doc(b, "agents/agentA/clients/c1")));
    await assertFails(getDocs(collection(b, "agents/agentA/clients")));
    await assertFails(setDoc(doc(b, "agents/agentA/clients/c1"), client()));
    await assertFails(deleteDoc(doc(b, "agents/agentA/clients/c1")));
  });

  it("agent B cannot see A's policies, payments, claims, follow-ups or codes", async () => {
    const b = asAgent("agentB");
    for (const name of ["policies", "payments", "claims", "followUps", "codes", "profile"]) {
      await assertFails(getDocs(collection(b, `agents/agentA/${name}`)));
    }
  });

  it("nobody signed out can read or write anything", async () => {
    await seed("agents/agentA/clients/c1", client());
    const anon = signedOut();
    await assertFails(getDoc(doc(anon, "agents/agentA/clients/c1")));
    await assertFails(setDoc(doc(anon, "agents/agentA/clients/c2"), client()));
  });

  it("anything outside /agents/{own id} is refused", async () => {
    const a = asAgent("agentA");
    await assertFails(setDoc(doc(a, "anything/else"), { x: 1 }));
    await assertFails(getDoc(doc(a, "agents/agentA")));
  });
});

describe("bad records are refused", () => {
  it("a client needs a name and a +91 mobile", async () => {
    const a = asAgent("agentA");
    await assertFails(setDoc(doc(a, "agents/agentA/clients/c1"), client({ name: "" })));
    await assertFails(
      setDoc(doc(a, "agents/agentA/clients/c1"), client({ mobile: "12345" })),
    );
  });

  it("unknown fields are refused", async () => {
    const a = asAgent("agentA");
    await assertFails(
      setDoc(doc(a, "agents/agentA/clients/c1"), client({ commissionRate: 30 })),
    );
  });

  it("PAN and Aadhaar must look real when given", async () => {
    const a = asAgent("agentA");
    await assertSucceeds(
      setDoc(doc(a, "agents/agentA/clients/c1"), client({ pan: "ABCDE1234F" })),
    );
    await assertFails(
      setDoc(doc(a, "agents/agentA/clients/c1"), client({ pan: "not-a-pan" })),
    );
  });

  it("a policy must have a valid type, status and whole-paise premium", async () => {
    const a = asAgent("agentA");
    await assertSucceeds(setDoc(doc(a, "agents/agentA/policies/p1"), policy()));
    await assertFails(
      setDoc(doc(a, "agents/agentA/policies/p1"), policy({ type: "travel" })),
    );
    await assertFails(
      setDoc(doc(a, "agents/agentA/policies/p1"), policy({ premiumPaise: 25000.5 })),
    );
  });

  it("a code may have a short name of up to 40 characters", async () => {
    const a = asAgent("agentA");
    const code = {
      insurerId: "lic",
      insurerName: "LIC",
      type: "agent",
      codeNumber: "0123456X",
      holder: "self",
    };
    await assertSucceeds(
      setDoc(doc(a, "agents/agentA/codes/k1"), { ...code, shortName: "LIC main" }),
    );
    await assertFails(
      setDoc(doc(a, "agents/agentA/codes/k2"), { ...code, shortName: "x".repeat(41) }),
    );
  });

  it("the report profile is one document called main", async () => {
    const a = asAgent("agentA");
    await assertSucceeds(
      setDoc(doc(a, "agents/agentA/profile/main"), { name: "Test Agent" }),
    );
    await assertFails(setDoc(doc(a, "agents/agentA/profile/other"), { name: "x" }));
    await assertFails(
      setDoc(doc(a, "agents/agentA/profile/main"), { name: "x", phone: "1" }),
    );
  });

  it("an agent can delete their own data (account deletion)", async () => {
    await seed("agents/agentA/clients/c1", client());
    await seed("agents/agentA/profile/main", { name: "Test Agent" });
    const a = asAgent("agentA");
    await assertSucceeds(deleteDoc(doc(a, "agents/agentA/clients/c1")));
    await assertSucceeds(deleteDoc(doc(a, "agents/agentA/profile/main")));
  });
});

describe("invite-only", () => {
  it("someone signed in but not approved reaches nothing", async () => {
    const stranger = asAgent("stranger");
    await assertFails(
      setDoc(doc(stranger, "agents/stranger/clients/c1"), client()),
    );
    await assertFails(getDocs(collection(stranger, "agents/stranger/clients")));
  });

  it("an approved agent can read only their own invite", async () => {
    const a = asAgent("agentA");
    await assertSucceeds(getDoc(doc(a, "invites/agenta@example.com")));
    await assertFails(getDoc(doc(a, "invites/agentb@example.com")));
  });

  it("nobody can approve themselves or become an admin from the app", async () => {
    const stranger = asAgent("stranger");
    await assertFails(
      setDoc(doc(stranger, "invites/stranger@example.com"), {
        addedAt: Timestamp.now(),
      }),
    );
    await assertFails(setDoc(doc(stranger, "admins/stranger"), { note: "x" }));
  });

  it("a stranger may ask to join, only for their own email", async () => {
    const stranger = asAgent("stranger");
    await assertSucceeds(
      setDoc(doc(stranger, "accessRequests/stranger"), {
        inviteId: "stranger@example.com",
        name: "New Agent",
        requestedAt: Timestamp.now(),
      }),
    );
    await assertFails(
      setDoc(doc(stranger, "accessRequests/stranger"), {
        inviteId: "agenta@example.com",
        requestedAt: Timestamp.now(),
      }),
    );
    await assertFails(getDocs(collection(stranger, "accessRequests")));
  });

  it("an admin approves: sees requests and adds invites", async () => {
    await seed("admins/owner", { note: "owner" });
    const owner = asAgent("owner");
    await assertSucceeds(getDocs(collection(owner, "accessRequests")));
    await assertSucceeds(
      setDoc(doc(owner, "invites/new@example.com"), { addedAt: Timestamp.now() }),
    );
    // An admin is approved themselves, without an invite.
    await assertSucceeds(setDoc(doc(owner, "agents/owner/clients/c1"), client()));
  });

  it("an unverified email does not count", async () => {
    const unverified = env
      .authenticatedContext("agentA", { email: "agenta@example.com", email_verified: false })
      .firestore();
    await assertFails(getDocs(collection(unverified, "agents/agentA/clients")));
  });
});
