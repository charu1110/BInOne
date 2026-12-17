/** The bits of a Cloudflare KV namespace the daily counter uses. */
export interface CounterStore {
  get(key: string): Promise<string | null>;
  put(key: string, value: string, options?: { expirationTtl?: number }): Promise<void>;
}

const IST_OFFSET_MS = (5 * 60 + 30) * 60 * 1000;

/**
 * Whether this agent may scan: their Gmail address or phone number has been
 * added to the allow list (KV keys "allow:<email>" / "allow:<+91…>"; see
 * README). Keeps strangers who sign in with any Google account from using
 * the sponsor's Claude key.
 */
export async function isAllowed(
  store: CounterStore,
  agent: { email?: string; phone?: string },
): Promise<boolean> {
  for (const id of [agent.email, agent.phone]) {
    if (id && (await store.get(`allow:${id}`)) !== null) return true;
  }
  return false;
}

/** Today's date in India as YYYY-MM-DD; the daily limit resets at IST midnight. */
export function indiaDay(now: Date): string {
  return new Date(now.getTime() + IST_OFFSET_MS).toISOString().slice(0, 10);
}

/**
 * Counts one scan for [agentId] today. False when the daily limit is used
 * up. It guards against a bug or misuse sending scans in a loop; it is not
 * exact when two scans arrive at the same moment, which is fine for that.
 */
export async function takeScan(
  store: CounterStore,
  agentId: string,
  limit: number,
  now: Date,
): Promise<boolean> {
  const key = `scans:${agentId}:${indiaDay(now)}`;
  const used = Number(await store.get(key)) || 0;
  if (used >= limit) return false;
  // Kept two days so it is gone well after the day ends.
  await store.put(key, String(used + 1), { expirationTtl: 2 * 24 * 60 * 60 });
  return true;
}
