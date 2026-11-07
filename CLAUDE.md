# BInOne — project instructions

BInOne is a mobile app (Android first, iOS later) for Indian insurance agents/distributors and their customers:
one place for every client, every policy, across all insurers (LIC, HDFC Life, Niva Bupa, HDFC Ergo, …).
Full requirements: [BInOne_Project_Brief.md](BInOne_Project_Brief.md) — read it before starting any build step.

## Status
- Stage: **step 1 (project setup, theme, navigation) done** — agent shell with 5 placeholder tabs; verified running on the owner's Samsung Galaxy A34 (Android 16) over USB. Next: step 2 (login & roles).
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
- Windows dev machine: SDKs live in space-free paths (`C:\src\flutter`, `C:\Android\Sdk`, `PUB_CACHE=C:\src\pub-cache`) because the user's home path contains a space. `GRADLE_USER_HOME=C:\src\gradle`; its `gradle.properties` points Java at `C:\src\gradle\truststore.p12` (default cacerts + Avast's root, because Avast HTTPS scanning re-signs TLS and Android Studio's JBR has no Windows-ROOT keystore). Git uses `http.sslBackend=schannel` for the same reason.

## Build order (do one step at a time; after each step explain how to run and test it)
1. Project setup, folder structure, theme, navigation
2. Phone-OTP login, roles (agent / customer), app lock (PIN / biometric, auto-logout)
3. Agent profile with multiple agency codes
4. Clients and families
5. Policies (all types) + PDF upload
6. Due dates, renewals, reminders, push notifications
7. Commission tracking
8. Agent dashboard with charts
9. Customer invite + limited customer dashboard
10. Excel/CSV import (with downloadable template)
11. Security rules, sample-data testing, polish
12. Phase 2 add-ons (see brief §6) — do not start these before the MVP works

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

## Domain model (key points)
- **Agent** → has many **AgencyCodes** (LIC code, HDFC Life code, POSP ID, family members' codes…).
- **Client** belongs to one agent; clients are grouped into a **Family** (head + members).
- **Policy** belongs to a client and is linked to the **AgencyCode** it was sold under.
  - Common fields + type-specific fields for **life/endowment/ULIP**, **health**, **motor** (see brief §5.2). Model type-specific fields so new types can be added cleanly.
  - Status: in force / lapsed / paid-up / matured / surrendered / claimed.
  - Payment mode: yearly / half-yearly / quarterly / monthly → drives next due date and grace period.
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
