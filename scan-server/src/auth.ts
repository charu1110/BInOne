import {
  createRemoteJWKSet,
  jwtVerify,
  type JWTPayload,
  type JWTVerifyGetKey,
} from "jose";

// Google's public keys for Firebase sign-in tokens. jose caches them.
const FIREBASE_KEYS = createRemoteJWKSet(
  new URL(
    "https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com",
  ),
);

/** The token from an "Authorization: Bearer <token>" header. */
export function bearerToken(header: string | null): string | null {
  const match = /^Bearer\s+(\S+)$/.exec(header ?? "");
  return match ? match[1] : null;
}

/** Who is asking: their Firebase uid and the email / phone they signed in with. */
export interface Agent {
  uid: string;
  email?: string;
  phone?: string;
}

/**
 * The agent if the token was issued by this Firebase project to someone
 * signed in (Google or phone); null otherwise. Temporary (anonymous)
 * accounts can't scan.
 */
export function agentFrom(payload: JWTPayload, nowSeconds: number): Agent | null {
  if (!payload.sub) return null;
  const firebase = payload.firebase as { sign_in_provider?: string } | undefined;
  if (!firebase?.sign_in_provider || firebase.sign_in_provider === "anonymous") {
    return null;
  }
  const authTime = payload.auth_time;
  if (typeof authTime !== "number" || authTime > nowSeconds) return null;
  const email = payload.email;
  const phone = payload.phone_number;
  return {
    uid: payload.sub,
    // Only an email Google has checked counts.
    email:
      typeof email === "string" && payload.email_verified === true
        ? email.toLowerCase()
        : undefined,
    phone: typeof phone === "string" ? phone : undefined,
  };
}

/** Checks a Firebase ID token (signature, project, expiry) as Firebase's docs describe. */
export async function verifyAgent(
  authorization: string | null,
  projectId: string,
  keys: JWTVerifyGetKey = FIREBASE_KEYS,
): Promise<Agent | null> {
  const token = bearerToken(authorization);
  if (!token) return null;
  try {
    const { payload } = await jwtVerify(token, keys, {
      issuer: `https://securetoken.google.com/${projectId}`,
      audience: projectId,
      algorithms: ["RS256"],
    });
    return agentFrom(payload, Math.floor(Date.now() / 1000));
  } catch {
    return null;
  }
}
