# BInOne — project instructions

BInOne is a mobile app (Android first, iOS later) for Indian insurance agents/distributors and their customers:
one place for every client, every policy, across all insurers (LIC, HDFC Life, Niva Bupa, HDFC Ergo, …).
Full requirements: [BInOne_Project_Brief.md](BInOne_Project_Brief.md) — read it before starting any build step.

## Status
- Stage: **step 5 (dues, computed status, Mark paid, WhatsApp reminders) done** and verified on the owner's Samsung Galaxy A34 on 2026-11-08 — payments at `agents/{uid}/payments`, policy `paidUpTo` moves forward on each payment; status computed in `policy_status.dart`; Dues tab buckets overdue/today/week/month/lapsed; reminders in English or Hindi via `wa.me`. Built on step 4A (policies at `agents/{uid}/policies`: plan kinds, "who sold it" source pop-up, nominees, riders, payouts with pattern fill, unique policy number, inline new client) and steps 2–3 (codes at `agents/{uid}/codes`, clients at `agents/{uid}/clients`, families via `familyHeadId`). Anonymous auth; `firestore.rules` deployed to `binone-dev` (Firestore `(default)` in asia-south1). Design refresh of every screen done 2026-11-08 (commit `8b98f79`; owner: "looking good"). **4B part 1 (health details) done** and verified on the phone 2026-11-09; **part 2 (motor) done** and verified on the phone 2026-11-11, together with the demo data. Demo data: More → "Demo data (testing only)" (debug builds only) loads 11 made-up clients / 17 policies with ids `demo-…` (`lib/features/demo/demo_data.dart`, dates relative to today) and removes them in one tap. Advisor review of every field — manual vs auto vs scan vs lookup, with sources — in [docs/advisor-checklist.md](docs/advisor-checklist.md); its §8 is the recommended order. **4B part 3 built 2026-11-11** (phone check pending): **Renew** (health yearly + motor; `renewal_rules.dart`) moves the current term into `history` (`PolicyYear`), sets the new start/number/insurer/premium/cover, motor parts ending with the term move a year on (longer third-party keeps its date), NCB steps up or drops to 0 after a claim this term (unless NCB protector), health keeps `coveredSince` (waiting periods don't restart) and a changed insurer = ported; the renewal premium is saved in the same batch (payment due date = new start). Renew replaces Mark paid on the banner and Dues for these. **Claims** at `agents/{uid}/claims` (status filed/approved/settled/rejected, cashless/reimbursement) on every policy page; deleting a policy deletes its claims. Checklist fixes done: plan UIN, motor nominee when owner-driver cover is on, financier + chassis/engine last digits, motor "premium before tax + GST" line from parts, health TPA + helpline (call button) + member card ID, "usually revivable until" on lapsed life (5 years; ULIP 3 — `revival_rules.dart`). **Honest agent review (2026-11-11)**: product is relevant for multi-insurer agents, but needed real login + import before real data, and daily-habit features; owner said "do it as per your plan". **Stage A built 2026-11-11** (phone check pending): **phone-OTP login** (`lib/core/auth/auth_providers.dart` `AuthRepository`; the temporary anonymous account is **linked** to the phone so its data stays; router sends signed-out/anonymous users to `/login`; More → Account shows number + Sign out), **Export my data** (Excel: clients/policies/payments/claims, PAN/Aadhaar masked; `lib/features/backup/`), **Import from Excel** (`/import`: shareable template with Read me + Example sheets, one row per policy, clients matched by mobile+name, code matched by number or the only code with that company else a chosen fallback, row-by-row problems, consent tick; pure `import_rules.dart`). **Stage B built** (phone check pending): **morning reminder** at 9:00 IST via `flutter_local_notifications` (7 days planned ahead, re-planned whenever data changes, `ReminderSync` wraps the tab shell; desugaring + receivers in Android config), **birthdays & policy anniversaries** card on Home with English/Hindi WhatsApp greetings (`lib/features/occasions/`), **follow-ups/prospects** at `agents/{uid}/followUps` (Home card, add from client page, call / done), **share Dues list** as WhatsApp text. Debug-key SHA-1/256 registered with Firebase for phone auth. Real SMS for real users may need the Blaze plan (sources disagree) — decide before father's real use. Next: phone test of 4B part 3 + stages A/B, then document scanning, 4C (totals), step 6.
- Owner wants everything easy to change later (2026-11-08): keep look in `app_colors.dart` / `app_sizes.dart` (`textScale` 0.9 — owner found text too big), lists in config files, rules in pure domain functions; README §6 "Where to change things" lists each place — keep it current.
- Design system: semantic colours in `lib/core/theme/app_colors.dart` (`AppColors` + `Tone.of(context, seed)` for container/onContainer tones); sections are `SectionCard`s with a coloured icon chip; statuses are `ToneBadge` pills; success actions show a green ✓ snackbar.
- Riverpod 3 pauses providers nobody watches, so `ref.read(someStreamProvider.future)` can wait forever — `ref.watch` a provider in `build` if an action needs its data.
- Open items: automated tests for `firestore.rules` (Firebase emulator, needs Java 21+, run outside Claude's sandbox) before real data goes in; review the insurer list in `lib/core/config/insurers.dart` with the owner's father.
- Test on the real phone (`flutter run -d <device-id>`), not the emulator — the dev laptop (Core i3, 8 GB RAM) is too slow for the emulator.
- Builds/`flutter run` must be run from a normal terminal, not Claude's sandbox (Gradle fails there with "Unable to establish loopback connection").
- App ID: **`in.binone.app`** (Android applicationId/namespace and iOS bundle ID) — permanent, never change.
- Firebase dev project: **`binone-dev`** (Android + iOS apps registered). A separate prod project will come later.

## Tech stack (confirmed 2026-11-05)
- **App:** Flutter (Dart) — Android first, iOS and web later from the same codebase.
- **Backend:** Firebase
  - Authentication — phone number + OTP
  - Cloud Firestore — database; **access control lives in `firestore.rules`**
  - Cloud Storage — policy PDFs; **access control lives in `storage.rules`**
  - Cloud Functions (TypeScript) — scheduled reminders, commission calculations, anything that must not trust the client
  - Cloud Messaging (FCM) — push notifications
- **Local dev:** Firebase Emulator Suite for Auth/Firestore/Storage/Functions — test against emulators, not the live project.
- Firestore is NoSQL: design collections around the screens' queries, scope every agent-owned document by `agentId`, and keep aggregates (totals, dashboard numbers) up to date with Cloud Functions rather than computing them on the device.

## Commands
- Run: `flutter run` (emulator or USB device must be running)
- Analyze: `flutter analyze` — must report no issues
- Test: `flutter test`
- Format: `dart format lib test`
- Build check: `flutter build apk --debug`
- Regenerate UI strings: `flutter gen-l10n` (also happens on `flutter pub get` / `flutter run`)
- Regenerate Firebase config (git-ignored): `flutterfire configure --project=binone-dev --platforms=android,ios --android-package-name=in.binone.app --ios-bundle-id=in.binone.app`

## Folder layout & conventions
- `lib/core/` — app-wide: `router/` (go_router, `AppRoutes` path constants), `theme/` (Material 3 from one seed colour), `utils/` (pure helpers like `formatRupees`, `formatDate`).
- `lib/features/<feature>/` — feature-first: each feature owns its screens, widgets, data access and logic.
- `lib/shared/widgets/` — reusable widgets (e.g. `EmptyState`).
- `lib/l10n/app_en.arb` — **every** user-visible string; access via `AppLocalizations.of(context)`. Generated `app_localizations*.dart` are committed.
- `test/` mirrors `lib/`.
- State management: **Riverpod** (`flutter_riverpod`); app wrapped in `ProviderScope`. Navigation: **go_router**, with `routerProvider` so redirects can depend on auth state.
- Agent tabs use `StatefulShellRoute.indexedStack` (each tab keeps its own history).
- Firebase config files (`lib/firebase_options.dart`, `google-services.json`, `GoogleService-Info.plist`) are git-ignored; regenerate with flutterfire.
- Windows dev machine: SDKs live in space-free paths (`C:\src\flutter`, `C:\Android\Sdk`, `PUB_CACHE=C:\src\pub-cache`) because the user's home path contains a space. `GRADLE_USER_HOME=C:\src\gradle`; its `gradle.properties` points Java at `C:\src\gradle\truststore.p12` (default cacerts + Avast's root, because Avast HTTPS scanning re-signs TLS and Android Studio's JBR has no Windows-ROOT keystore). Git uses `http.sslBackend=schannel` for the same reason. The Firebase CLI (Node) needs `$env:NODE_OPTIONS = '--use-system-ca'` in the terminal before `firebase deploy`.

## Build order (do one step at a time; after each step explain how to run and test it)
Reordered by the owner on 2026-11-07: **features first, login later.** Until step 8 the app signs in silently with Firebase **anonymous auth**, and every document is still scoped by `agentId` (= the auth uid) and protected by security rules, so real login later only replaces how the uid is obtained.
1. ✅ Project setup, folder structure, theme, navigation
2. ✅ Agency codes ("My Codes" — the codes a person sells under). Team & Payoffs is a separate later step (see below).
3. ✅ Clients and families
4. Policies (all types), each linked to the code it was sold under — 4A ✅; 4B part 1 health ✅, part 2 motor ✅, part 3 renew/claims built (phone check pending); 4C totals pending
5. ✅ Due dates, renewals, overdue lists, WhatsApp reminder link
6. Commission tracking
7. Agent dashboard with charts
8. Phone-OTP login ✅ (moved up 2026-11-11); still to do: roles, app lock (PIN / biometric, auto-logout)
9. Customer invite + limited customer dashboard
10. Excel import ✅ (moved up 2026-11-11); policy PDF upload, push notifications (some need the Firebase Blaze plan), security review, polish
11. Phase 2 add-ons (see brief §6) — do not start these before the MVP works

## Non-negotiable rules
### Data isolation & roles
- An agent sees **only their own** clients/policies/commissions. A customer sees **only their own and linked family members'** policies.
- Enforce access in the **backend** (Firestore security rules / Postgres RLS), never only in the app UI.
- Customers must **never** see commissions, commission rates, client value, or any agent-only data.
- Design roles so **Staff/Sub-agent** and **Admin** can be added later without restructuring.
- Write tests for access rules (agent A cannot read agent B's data; customer cannot read commissions).

### Configurable, not hard-coded
- Customer-visible features live in **one config** (feature-flag map), so limits can change later.
- Commission rates (first-year, renewal, bonus) are **editable per plan and per policy** — never constants in code.
- Insurance companies, plans, policy types, payment modes and statuses come from data/config lists, not scattered literals.

### Privacy & security (DPDP Act 2023)
- **Never store agents' passwords for insurer portals.** Provide "quick links" to official portals instead.
- PAN/Aadhaar are optional, **masked in the UI** (e.g. `XXXX-XXXX-1234`), and never logged.
- Record customer consent when the agent adds them and on the customer's first login.
- Support user data export and deletion.
- No real personal data in sample data, tests, logs or commits.

## Real-world user & distribution structure (from the owner, 2026-11-07)
The main real user is the owner's father, an agent who:
1. **Sells directly** under his own codes with many insurers → earns **commission** (brief's model).
2. Is an **HDFC "Partner"** who builds a network: he recruits **L1 partners** (agents they recruit are also L1), who recruit **L2 partners** (their agents also L2). He earns **payoffs** on business done anywhere down to L2.
3. Has **direct agents** under him, which benefit him in a different way.

**BInOne is a product sold to every agent** (not a single-family app). The father's partners will buy BInOne themselves and keep their own data in their own accounts — no data flows between accounts. So "Team & Payoffs" is the agent's *own records* about their team (name, phone, level L1/L2/direct, their code, company) plus **payoff totals entered from insurer statements** (HDFC sends statements with totals, not per-policy data). The father's partner network is HDFC-only, but other buyers may have networks with other insurers, so nothing payoff-related is hard-coded to HDFC. Father's own codes: LIC, HDFC Life / HDFC Ergo, health insurers (exact list to confirm).

Design decision: keep these apart. **Part A "My Codes"** (step 2) = codes he sells under (company, code number, type, whose code). **Part B "Team & Payoffs"** = the L1/L2 tree, direct agents, payoff rules and expected-vs-received payoffs — a separate later step after commission tracking, designed with the owner. Keep the everyday UI simple; payoffs live on their own screen.

## Domain model (key points)
- **Agent** → has many **AgencyCodes** (LIC code, HDFC Life code, POSP ID, family members' codes…).
- **Client** belongs to one agent; clients are grouped into a **Family** (head + members).
  - **Adding a client asks no code** (changed 2026-11-08 at the owner's request). A client's sources (agent's codes / Online / Another agent) are **derived from their policies**, so the client list's source filter and the "sold under" chips come from policies. A code can't be deleted while **policies** use it.
  - Decided with the owner 2026-11-07: required fields are **name + mobile + date of birth** (a child without a phone gets a parent's number); address = free text + city + 6-digit PIN; a client belongs to **at most one family** (can be moved); PAN and full Aadhaar number are optional, masked in the UI, saved only with the consent tick.
  - Added 2026-11-07: **gender required** (male/female/other; the form enforces it, rules allow it missing on older test docs); optional father's, mother's and husband/wife name; optional **client class** Super/A/B/C (one config list `lib/core/config/client_classes.dart`, mirrored in `firestore.rules`) with a list filter; optional **remarks** = the agent's private briefing, shown at the top of the client page — agent-only, never shown to customers.
  - Client documents (Aadhaar/PAN PDFs, with consent, optional) are uploaded in step 10 with policy PDFs — Cloud Storage needs the Blaze plan. Suggest agents upload UIDAI's *masked* Aadhaar.
- **Policy** belongs to a client and is linked to the **AgencyCode** it was sold under.
  - Decided with the owner 2026-11-07 (step 4 split: **4A** core + life details, **4B** health/motor details, **4C** totals/benefit timeline):
    - Proposer = the client the policy is added under; the **insured** may differ — pick a client (family first) or type name + DOB + relation.
    - **Multiple nominees**: name, relation, DOB, share % (must total 100%), appointee if a nominee is a minor.
    - **Riders**: name + optional cover + optional premium.
    - Life details: policy term (years), **premium pay type regular / limited / single** (+ premium-paying term for limited), maturity date (start + term), expected maturity amount, **survival benefit schedule** (date/year → amount).
    - Health members can be people who are not clients.
    - **Policy source** ("who sold it", asked in a pop-up when a new policy is saved): one of the agent's codes, **Online** (platform name, e.g. PolicyBazaar), or **Another agent** (name, optional phone/code). Online/other-agent policies are servicing-only — no commission in step 6.
    - Next due date is computed from the schedule (start date + payment mode, within the premium-paying term) until step 5 records actual payments.
    - Owner feedback 2026-11-08: types are **Life, Health, Motor, Other** (travel/home removed). Life and Health open a searchable **plan kind** picker (config `lib/features/policies/domain/plan_kinds.dart`, plus custom typed kinds): Life = savings/term/pension/ULIP/child/whole life; Health = individual/family floater/personal accident/critical illness/super top-up/senior citizen. Fields follow type + kind (term: no maturity; pension: pension amount, frequency, start date). Maturity is **either guaranteed** (one amount) **or non-guaranteed** (amounts at 4% and 8% a year, copied from the IRDAI benefit illustration; ULIPs default to non-guaranteed). **Policy number is required and unique per company.** Proposer can be changed and proposer/insured can be **created as a new client inline** (top-level route `/client/new` returns the new id). Current values (bonus/loan/surrender) are **not typed** — they'll be filled by document scanning in step 10. Automatic status (in grace / lapsed / matured) + reminders = step 5, from recorded payments.
    - **Form fields depend on the policy type** (one map in `lib/features/policies/domain/policy_type_fields.dart`): e.g. riders/maturity/payouts only for life-type policies, no riders on health. Hidden fields are not saved.
    - **Payouts**: pattern quick-fill (first payout after N years, then every M years, X% of sum assured). Next: a **plan list** (agent's common plans with their payout rules, verified against brochures) to auto-fill by plan. **AI (Claude API) is for reading uploaded policy documents in step 10** — only via a server function (API key never in the app; needs Blaze), with the agent reviewing before save. Don't use AI to "look up" payout figures.
    - Life extras: bonus accrued, loan taken, surrender value, with a "values as on" date (agent enters from statements).
    - Policy screens are top-level routes (`/policy/...`) pushed over the tab shell, so they open the same way from Clients and Policies.
  - Common fields + type-specific fields for **life/endowment/ULIP**, **health**, **motor** (see brief §5.2). Model type-specific fields so new types can be added cleanly.
  - Status: in force / lapsed / paid-up / matured / surrendered / claimed.
  - Payment mode: yearly / half-yearly / quarterly / monthly → drives next due date and grace period.
- **Step 4B decisions (2026-11-09, researched from IRDAI circulars; owner asked for research-based choices and less typing):**
  - Split: **part 1 health** (done, verified 2026-11-09), **part 2 motor** (IRDAI four-part structure from 15 Dec 2026: third-party mandatory, owner-driver PA mandatory unless own PA ≥ ₹15 lakh, occupant/pillion liability optional, own damage optional — each with its own premium and expiry; IDV; NCB 0/20/25/35/45/50%, lost 90 days after expiry; add-ons list in config; registration number normalised incl. BH series), **part 3 renew + claims** (Renew updates the same policy and keeps a yearly history — motor gets a new number every year; simple claims list).
  - Health is stored as the policy's `health` map (`HealthDetails`): members (client or typed person, optional own sum insured, optional pre-existing illnesses — health data, agent-only, never logged), period 1–3 years (yearly dues every period), no-claim bonus, covered-since + previous insurer (porting), waiting periods (pre-filled 30 days / 36 / 24 months, IRDAI cap 36), co-pay %, room rent, deductible (super top-up only). Empty members = only the proposer. The policy page shows total cover and a waiting-period timeline incl. the 5-year moratorium.
  - Motor (part 2, verified 2026-11-11) is stored as the policy's `motor` map (`MotorDetails`): plate (normalised, lenient check incl. BH series), vehicle type, make/model, year, fuel; `parts` map of the four parts each with optional premium + expiry (new policies start with third-party + owner-driver + own damage on; expiry one-tap 1/3/5 years); owner-PA exemption tick; IDV, NCB and add-ons only with own damage. **Motor dues = earliest part expiry, then yearly** (0 grace). Search finds policies by plate; lists show "Motor · PB 10 AB 1234".
  - Typing is kept low: few required fields, defaults pre-filled, "Add whole family" in one tap. **Document scanning (photo/PDF → Claude via a server function → agent reviews) moves up to right after 4B**; needs Blaze + the owner's Claude API key.
- **Step 5 decisions (owner, 2026-11-08):**
  - Grace days: **30** for yearly / half-yearly / quarterly and health renewals, **15** for monthly, **0** for motor (keep in config, not literals).
  - Status is **computed**: in force → in grace (due date passed, within grace) → lapsed (grace over, unpaid) → matured (maturity date reached). **Paid-up / surrendered / claimed** stay manual overrides; the form's status becomes Auto / Paid-up / Surrendered / Claimed.
  - New/old policies ask **"Premiums paid up to"** (pre-filled with the latest due date ≤ today); later dues are tracked from there.
  - "Mark paid" records **paid date, amount, how paid** (cash / cheque / online / auto-debit) and an optional receipt number; payments are kept as history (step 6 commissions build on them).
  - Dues tab: overdue/in grace, today, this week, this month, lapsed; each row has **WhatsApp** and **Mark paid**.
  - WhatsApp reminder: pre-filled `wa.me` message in **English or Hindi, the agent picks** each time.
- **PremiumPayment** records each premium; **Commission** stores expected vs received per payment and flags mismatches.
- **Customer user** is linked to a Client record via invite (SMS/WhatsApp link) + phone OTP.

## Calculations (keep in pure, unit-tested functions)
- Next due date & grace-period end from start date + payment mode.
- Premiums paid till date / remaining; benefits received / upcoming; maturity.
- Total life / health / motor cover per client and per family.
- Expected commission (first-year vs renewal), mismatch detection, monthly/yearly totals by insurer and agency code.
- Client value = commission earned + expected future renewal commission.
- Persistency = renewed vs lapsed policies.
- Money: use integer paise or a decimal type — **never floating point** for amounts. Display in ₹ with Indian grouping (₹1,00,000).
- Dates: store in UTC/ISO, display in IST, format DD-MM-YYYY.

## Conventions
- India-first: phone numbers in +91 format, ₹ currency, Indian date format.
- UI text kept in a strings/localization file from day one (Hindi & Punjabi planned for later).
- Reminders to customers start as a **pre-filled WhatsApp share link** (`wa.me`); WhatsApp Business API is Phase 2.
- Sample data: realistic fake clients and policies from LIC, HDFC Life, Niva Bupa, HDFC Ergo (life, term, health, motor), seeded by a script.
- Keep a **README** with setup and run steps up to date.
