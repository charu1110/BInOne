import type { Agent } from "./auth";

/**
 * Whether the owner approved this agent in the app (invite-only): an
 * /invites document for their email or phone, or an /admins document for
 * their uid. Read with the agent's own sign-in token, so the database rules
 * decide — the server holds no database password.
 */
export async function isApprovedInApp(
  agent: Agent,
  idToken: string,
  projectId: string,
  fetcher: typeof fetch = fetch,
): Promise<boolean> {
  const base = `https://firestore.googleapis.com/v1/projects/${projectId}/databases/(default)/documents`;
  const paths = [
    ...[agent.email, agent.phone]
      .filter((id): id is string => Boolean(id))
      .map((id) => `invites/${encodeURIComponent(id)}`),
    `admins/${encodeURIComponent(agent.uid)}`,
  ];
  for (const path of paths) {
    try {
      const response = await fetcher(`${base}/${path}`, {
        headers: { Authorization: `Bearer ${idToken}` },
      });
      if (response.ok) return true;
    } catch {
      // Network trouble counts as "not approved"; the app can try again.
    }
  }
  return false;
}
