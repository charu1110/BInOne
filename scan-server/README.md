# BInOne scan server

A small server that reads a policy document (PDF or photo) with Claude and sends the details back to the app, which opens the policy form filled in. It runs on **Cloudflare Workers' free plan** (no card needed for the free plan as far as their pricing page says; 100,000 requests a day; waiting for Claude doesn't count towards the 10 ms CPU limit).

Why a server at all: the Claude API key must never be inside the app — anyone can unpack an Android app and copy it. The key lives here as a Cloudflare **secret**.

## What it does, step by step

1. The app sends `POST /scan` with the document as the body and the agent's Firebase sign-in token.
2. The server checks the token (signed by Google, issued by our Firebase project, phone sign-in — not a temporary account). Otherwise: `401`.
3. It counts the scan against a **daily limit per agent** (`DAILY_SCAN_LIMIT`, default 100, resets at midnight India time) — a safety stop if a bug sends scans in a loop.
4. It uploads the document to Anthropic (Files API), asks Claude (`MODEL`, default Claude Haiku 5.5) to fill the fields in `src/schema.ts`, and **deletes the upload straight after** (with a one-hour expiry as a backstop).
5. It returns `{ "fields": … }` or `{ "error": "<code>" }`. Nothing is stored here; the logs hold only token counts, never document text.

## One-time setup (about 15 minutes)

You need: Node.js (already installed), a free Cloudflare account, and the Claude API key from your sponsor. **Never paste the key into a chat, a file, or the app.**

Open a terminal (PowerShell) and run each line:

```powershell
cd D:\charu\BInOne\scan-server
$env:NODE_OPTIONS = '--use-system-ca'
npm install
```

1. **Cloudflare account** — sign up at <https://dash.cloudflare.com/sign-up> (email + password).
2. **Log in from the terminal** (opens the browser to approve):
   ```powershell
   npx wrangler login
   ```
3. **Create the daily-count store** and copy the `id` it prints into `wrangler.toml` (replace `PASTE_THE_ID_HERE`):
   ```powershell
   npx wrangler kv namespace create SCAN_COUNTS
   ```
4. **Deploy** (the first time it asks you to pick a `workers.dev` name):
   ```powershell
   npx wrangler deploy
   ```
   It prints the address, e.g. `https://binone-scan.yourname.workers.dev`.
5. **Add the Claude key as a secret** — it asks for the value; paste the key there (it isn't shown or saved anywhere else):
   ```powershell
   npx wrangler secret put ANTHROPIC_API_KEY
   ```
6. **Tell the app where the server is**: put the address from step 4 in `lib/core/config/scan_config.dart` → `scanServerUrl`, then run the app again.

## Who may scan (allow list)

Only people you add can scan — anyone else who signs in gets "Scanning isn't switched on for your account yet". This keeps strangers from using the sponsor's Claude key. Add a person by the **Gmail address** they sign in with, or their **phone number** (+91…), from this folder:

```powershell
npx wrangler kv key put "allow:yourname@gmail.com" "1" --binding SCAN_COUNTS --remote
```
```powershell
npx wrangler kv key put "allow:+919812345678" "1" --binding SCAN_COUNTS --remote
```

Remove someone: `npx wrangler kv key delete "allow:yourname@gmail.com" --binding SCAN_COUNTS --remote`. The list never goes into the code or Git.

## Day to day

| To… | Do |
|---|---|
| See scans live (token counts per scan, to measure cost) | `npx wrangler tail` |
| Change the model, effort, daily limit per agent (`DAILY_SCAN_LIMIT`) or for everyone together (`TOTAL_DAILY_SCAN_LIMIT`) | edit `[vars]` in `wrangler.toml`, then `npx wrangler deploy` |
| Change which fields are read | `src/schema.ts` **and** `lib/features/scan/scan_rules.dart` in the app (a test checks the id lists match) |
| Replace the Claude key | `npx wrangler secret put ANTHROPIC_API_KEY` again |
| Run the tests / type check | `npm test`, `npm run check` |

## Cost

Each scan is one Claude call. The document's pages count as input tokens; the filled fields are a few thousand output tokens. With Claude Haiku 5.5 ($0.10 input / $0.50 output per million tokens while a request stays under 100,000 tokens, 5x above that) a typical policy should cost well under ₹1; the instructions are cached, so repeat scans pay less for them. Claude Opus 5.5 ($4 / $20) costs about 40x more — use it only if a document type reads badly. **These are estimates; measure real ones with `npx wrangler tail`** (each scan logs its token counts, including cache reads). Ask the sponsor to set a monthly spend limit on the API workspace as a safety net.

## Privacy (DPDP)

Documents contain personal data. The app asks the agent to confirm the client's consent before each scan. The upload is deleted right after reading. Uploaded files are visible to the whole Anthropic workspace until deleted, so use a **separate workspace just for BInOne**.
