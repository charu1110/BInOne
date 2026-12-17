# The solution: BInOne

**One app for every client, every policy, across all insurers** — and a daily list of what needs doing.

## Main flow (what a real agent does)
1. **Open the app → Home shows Today:** premiums due today, policies that lapse or expire tonight, maturities and money-backs, follow-up calls, client birthdays and anniversaries — each with its action button.
2. **Tap a list** (In grace · Due in 30 days · Lapsed · Expired) → one tap to **remind on WhatsApp** (English or Hindi) or **mark paid**.
3. **Add a policy by scanning it:** photo or PDF of the policy → AI reads it → the form opens filled in → the agent checks and saves.
4. **Open a client:** the whole family, every policy, money-backs coming, call / WhatsApp / follow-up.
5. **Share a PDF report** of a client, a family or a list.

## What it saves
- **Time:** no portal-hopping to find what's due; scanning replaces typing most of a policy.
- **Missed renewals:** grace, lapse and expiry are worked out automatically — motor with no grace, health 30 days, life by payment mode.
- **Client trust:** reminders and greetings go out on time, in the client's language.

## Key features
| Feature | Why it matters |
|---|---|
| Today checklist + lists | The day's work in one screen |
| AI document scanning (Claude Haiku) | Less typing, fewer mistakes; agent reviews before saving |
| WhatsApp reminders (EN/HI) | Clients actually read WhatsApp |
| Life, health, motor in detail | Paid-up value, revival dates, waiting periods, NCB, four motor parts |
| Families, nominees, agency codes | Matches how agents really work |
| PDF reports, Excel import/export | Easy start; data always theirs |

## How it's built
Flutter (Android, iOS later) · Firebase Auth + Firestore (security rules per agent) · Cloudflare Worker for AI scanning (API key never in the app) · Claude Haiku 5.5.

## Business model
Subscription per agent (market range ₹999–3,500 a year). AI scanning costs under ₹1 a scan with Haiku, so a ₹2,999/year plan stays profitable.
