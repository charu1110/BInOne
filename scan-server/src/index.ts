import Anthropic from "@anthropic-ai/sdk";

import { isApprovedInApp } from "./approval";
import { bearerToken, verifyAgent } from "./auth";
import { isAllowed, takeScan, type CounterStore } from "./limits";
import { DOCUMENT_TYPES, ReadFailure, readPolicyDocument, type Effort } from "./read";

export interface Env {
  /** Secret: set with `npx wrangler secret put ANTHROPIC_API_KEY`. */
  ANTHROPIC_API_KEY: string;
  FIREBASE_PROJECT_ID: string;
  DAILY_SCAN_LIMIT: string;
  /** Scans per day for everyone together — a cap on the sponsor's bill. */
  TOTAL_DAILY_SCAN_LIMIT: string;
  MODEL: string;
  EFFORT: string;
  MAX_UPLOAD_MB: string;
  SCAN_COUNTS: CounterStore;
}

/** Error codes the app turns into messages (scan_service.dart). */
type ErrorCode =
  | "notFound"
  | "signInNeeded"
  | "notAllowed"
  | "unsupportedType"
  | "tooLarge"
  | "empty"
  | "dailyLimit"
  | "notReadable"
  | "failed";

const json = (status: number, body: unknown) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json; charset=utf-8" },
  });

const fail = (status: number, error: ErrorCode) => json(status, { error });

/**
 * POST /scan with the document as the body (Content-Type: application/pdf
 * or an image type) and "Authorization: Bearer <Firebase ID token>".
 * Answers { fields } (see schema.ts) or { error }. Nothing is stored.
 */
export async function handle(request: Request, env: Env): Promise<Response> {
  const url = new URL(request.url);
  if (url.pathname !== "/scan" || request.method !== "POST") {
    return fail(404, "notFound");
  }

  const authorization = request.headers.get("Authorization");
  const agent = await verifyAgent(authorization, env.FIREBASE_PROJECT_ID);
  if (!agent) return fail(401, "signInNeeded");
  // Approved in the app (one list for everything), or added to the server's
  // own allow list.
  const approved =
    (await isApprovedInApp(agent, bearerToken(authorization)!, env.FIREBASE_PROJECT_ID)) ||
    (await isAllowed(env.SCAN_COUNTS, agent));
  if (!approved) return fail(403, "notAllowed");

  const mediaType = (request.headers.get("Content-Type") ?? "").split(";")[0].trim();
  if (!(mediaType in DOCUMENT_TYPES)) return fail(415, "unsupportedType");

  const maxBytes = Number(env.MAX_UPLOAD_MB) * 1024 * 1024;
  if (Number(request.headers.get("Content-Length") ?? 0) > maxBytes) {
    return fail(413, "tooLarge");
  }
  const bytes = await request.arrayBuffer();
  if (bytes.byteLength === 0) return fail(400, "empty");
  if (bytes.byteLength > maxBytes) return fail(413, "tooLarge");

  const now = new Date();
  if (
    !(await takeScan(env.SCAN_COUNTS, agent.uid, Number(env.DAILY_SCAN_LIMIT), now)) ||
    // "all" can't clash with a Firebase uid (always 28 characters).
    !(await takeScan(env.SCAN_COUNTS, "all", Number(env.TOTAL_DAILY_SCAN_LIMIT), now))
  ) {
    return fail(429, "dailyLimit");
  }

  const client = new Anthropic({ apiKey: env.ANTHROPIC_API_KEY });
  try {
    const outcome = await readPolicyDocument(
      client,
      { bytes, mediaType },
      { model: env.MODEL, effort: env.EFFORT as Effort },
    );
    if (outcome.kind !== "ok") return fail(422, "notReadable");
    return json(200, { fields: outcome.fields });
  } catch (error) {
    console.error(JSON.stringify(describeFailure(error)));
    return fail(502, "failed");
  }
}

/**
 * What went wrong, for the logs: which call, Anthropic's status, error code
 * and short explanation. API error messages describe the request (e.g. a
 * schema problem), not the document; they are cut short anyway.
 */
export function describeFailure(error: unknown) {
  const step = error instanceof ReadFailure ? error.step : "server";
  const cause = error instanceof ReadFailure ? error.cause : error;
  if (cause instanceof Anthropic.APIError) {
    return {
      event: "scanFailed",
      step,
      status: cause.status,
      type: cause.type,
      code: cause.errorCode,
      message: (cause.apiMessage ?? "").slice(0, 300),
      requestId: cause.requestID,
    };
  }
  return {
    event: "scanFailed",
    step,
    message: (cause instanceof Error ? cause.message : String(cause)).slice(0, 300),
  };
}

export default { fetch: handle };
