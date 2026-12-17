# BInOne

> All your clients. All their policies. All companies. In one app.

Indian insurance agents sell for many companies — LIC, HDFC Life, HDFC Ergo, Niva Bupa — and track
due dates in diaries, Excel and a separate portal for each insurer. **BInOne** is an Android app
that keeps every client and policy in one place, shows **what needs doing today**, reminds clients
on **WhatsApp**, and **reads a policy document with AI** so the agent doesn't have to type it.
Built with and for a working agent in Ludhiana, who uses it on his own phone.

| | |
|---|---|
| **The problem** | [problem.md](problem.md) |
| **The solution and main flow** | [solution.md](solution.md) |
| **Owner feedback and what changed** | [feedback.md](feedback.md) |
| **Testing** | [testing.md](testing.md) |
| **Download the app (Android)** | See this repo's **Releases** (app-release.apk) |

**Main features:** Today checklist and due lists · AI policy scanning · WhatsApp reminders in
English / Hindi · life, health and motor details (grace, lapse, paid-up, revival, NCB) · families
and nominees · PDF reports · Excel import / export · invite-only access, app lock, masked PAN/Aadhaar.

**Stack:** Flutter (Dart) · Firebase Auth + Firestore with per-agent security rules · Cloudflare
Worker + Claude Haiku 5.5 for document scanning.

**Repo layout:** `lib/` app code · `test/` 315 app tests · `firestore-tests/` security-rule tests ·
`scan-server/` AI scanning service · `docs/` design, privacy policy, advisor checklist.

---

*Everything below is for developers: how to set up, run and change the app.*

## 1. One-time machine setup (Windows)

| Tool | Where / how | Check |
|---|---|---|
| Flutter SDK (stable) | Unzip to `C:\src\flutter`, add `C:\src\flutter\bin` to PATH | `flutter --version` |
| Android Studio | https://developer.android.com/studio — install Android SDK 36, Command-line Tools, Emulator | `flutter doctor` |
| Android SDK location | `C:\Android\Sdk` (**no spaces** — the NDK breaks on paths like `C:\Users\First Last\...`). Set `ANDROID_HOME=C:\Android\Sdk` and run `flutter config --android-sdk C:\Android\Sdk` | `flutter doctor` |
| Dart package cache | Set `PUB_CACHE=C:\src\pub-cache` and add `C:\src\pub-cache\bin` to PATH (same "no spaces" reason) | `echo $env:PUB_CACHE` |
| Node.js 20+ | https://nodejs.org | `node --version` |
| Firebase CLI | `npm install -g firebase-tools`, then `firebase login` | `firebase --version` |
| FlutterFire CLI | `dart pub global activate flutterfire_cli` | `flutterfire --version` |
| VS Code (optional) | Install the **Flutter** extension by Dart Code | — |

`flutter doctor` should show ✅ for Flutter and Android toolchain. A ❌ for **Visual Studio** is fine — that's only for Windows desktop apps.

**Antivirus with HTTPS scanning (e.g. Avast Web Shield):** it re-signs secure connections with its own root certificate, which Git and Java/Gradle don't trust by default ("unable to get local issuer certificate" / "PKIX path building failed").

Git — use the Windows certificate store:

```bash
git config --global http.sslBackend schannel
```

Gradle — Android Studio's Java can't read the Windows store, so give it a truststore with the antivirus root added (PowerShell):

```powershell
[Environment]::SetEnvironmentVariable('GRADLE_USER_HOME','C:\src\gradle','User')
$jbr = 'C:\Program Files\Android\Android Studio\jbr'
$root = Get-ChildItem Cert:\LocalMachine\Root, Cert:\CurrentUser\Root | Where-Object Subject -like '*Avast Web/Mail Shield Root*' | Select-Object -First 1
Export-Certificate -Cert $root -FilePath C:\src\gradle\avast-web-shield-root.cer -Type CERT
Copy-Item "$jbr\lib\security\cacerts" C:\src\gradle\truststore.p12
& "$jbr\bin\keytool.exe" -importcert -noprompt -alias avast-web-shield-root -file C:\src\gradle\avast-web-shield-root.cer -keystore C:\src\gradle\truststore.p12 -storepass changeit
```

Firebase CLI (Node.js) — if `firebase deploy` fails with "unable to verify the first certificate", tell Node to use the Windows certificate store (current terminal only):

```powershell
$env:NODE_OPTIONS = '--use-system-ca'
```

Then `C:\src\gradle\gradle.properties`:

```properties
systemProp.javax.net.ssl.trustStore=C:/src/gradle/truststore.p12
systemProp.javax.net.ssl.trustStorePassword=changeit
systemProp.javax.net.ssl.trustStoreType=PKCS12
```

## 2. Project setup

```bash
flutter pub get
```

The Firebase config files are **not committed** (they're in `.gitignore`). Generate them for the dev project:

```bash
flutterfire configure --project=binone-dev --platforms=android,ios --android-package-name=in.binone.app --ios-bundle-id=in.binone.app
```

This creates `lib/firebase_options.dart` and `android/app/google-services.json`.

One-time, in the [Firebase console](https://console.firebase.google.com) for `binone-dev`:

- **Security → Authentication → Sign-in method:** enable **Phone**. For testing without SMS, add a **test phone number** with a fixed 6-digit code there (no SMS is sent, no cost). Keep **Anonymous** enabled for now: older installs used it, and signing in links that account to the phone number so its data stays.
- **Project settings → Your apps → Android:** the debug-key SHA-1 and SHA-256 must be listed (needed for phone login on a real phone). `firebase apps:android:sha:create <app-id> <sha>` adds them.
- **Databases & Storage → Firestore:** create the `(default)` database in **asia-south1 (Mumbai)**.

Then put the security rules live (run again whenever `firestore.rules` changes):

```bash
firebase deploy --only firestore:rules
```

## 3. Run the app

1. Connect a device. A real Android phone over USB is faster than the emulator:
   on the phone turn on **Developer options → USB debugging**, plug it in and tap **Allow**.
   Check it shows up with `flutter devices`.
   (Emulator instead: Android Studio → **Virtual Device Manager** → ▶.)
2. Run (use the ID from `flutter devices` if more than one device is connected):
   ```bash
   flutter run -d <device-id>
   ```
   While it's running: press `r` for **hot reload** (keeps app state), `R` for hot restart, `q` to quit.

In VS Code: open the folder, pick the device in the bottom-right status bar, press `F5`.

## 4. Check your work

```bash
flutter analyze
```
```bash
flutter test
```
```bash
dart format lib test
```

## 5. Project structure

```
lib/
  main.dart                 Starts Firebase, then the app
  app.dart                  MaterialApp: theme, router, translations
  firebase_options.dart     Generated by flutterfire (not committed)
  core/
    auth/                   Who is signed in (anonymous for now) → agentId
    config/                 Lists: insurers, client classes, online platforms
    router/app_router.dart  All routes + bottom-navigation tabs (go_router)
    theme/                  Colours, sizes and Material 3 theme (light + dark)
    utils/formatters.dart   ₹ amounts (Indian grouping) and DD-MM-YYYY dates in IST
  features/<feature>/       One folder per feature: screens, widgets, data, logic
  shared/widgets/           Widgets reused across features
  l10n/app_en.arb           All UI text (Hindi/Punjabi files will sit beside it)
test/                       Mirrors lib/
firestore.rules             Who may read/write what in the database (deployed with firebase deploy)
scan-server/                Small Cloudflare Worker that reads policy documents with Claude (own README)
```

### Security-rule tests
`firestore.rules` is tested on Firebase's local emulator (no real data, no cost) — 17 tests: agents can't see each other's data, bad data is refused, invite-only works. Needs Java 21+ (Android Studio's own works):
```powershell
cd firestore-tests
```
```powershell
$env:JAVA_HOME = 'C:\Program Files\Android\Android Studio\jbr'; npm install; npm test
```
Run them after every change to `firestore.rules`, before `firebase deploy`.

## 6. Where to change things

Most of the app's look, lists and rules live in **one file each**, so a change there shows up on every screen.

| To change… | Edit | Notes |
|---|---|---|
| Text size (whole app) | `lib/core/theme/app_sizes.dart` → `textScale` | `0.9` = 10% smaller than Flutter's default; the phone's own font setting still applies on top |
| Corner rounding, button height | `lib/core/theme/app_sizes.dart` | |
| Colours (status, policy types, sections) | `lib/core/theme/app_colors.dart` | Screens use names like `AppColors.danger`, never hex codes |
| Theme (cards, inputs, buttons) | `lib/core/theme/app_theme.dart` | |
| Any word or sentence on screen, WhatsApp reminder texts | `lib/l10n/app_en.arb` | Then `flutter gen-l10n` |
| Insurance companies | `lib/core/config/insurers.dart` | |
| Client classes (Super/A/B/C) and their colours | `lib/core/config/client_classes.dart` | Also update the list in `firestore.rules` |
| Online platforms (PolicyBazaar, …) | `lib/core/config/online_platforms.dart` | |
| Plan kinds (savings, term, pension, family floater…) | `lib/features/policies/domain/plan_kinds.dart` | |
| Which form fields each policy type/kind shows | `lib/features/policies/domain/policy_type_fields.dart` | |
| Grace days (30 / 15 / 0) | `lib/features/policies/domain/grace_periods.dart` | |
| Health waiting-period defaults (30 days / 36 / 24 months), IRDAI caps, policy-period choices | `lib/features/policies/domain/health_rules.dart` | Tested in `test/features/policies/health_rules_test.dart` |
| Motor add-ons list (zero dep, roadside…) | `lib/features/policies/domain/motor_add_ons.dart` | Saved policies keep the ids of removed add-ons |
| Motor rules: NCB slabs, 90-day NCB window, ₹15 lakh owner-PA exemption, number-plate formats, 1/3/5-year expiry choices | `lib/features/policies/domain/motor_rules.dart` | Tested in `test/features/policies/motor_rules_test.dart` |
| Renewal rules (which policies renew, new expiries, NCB at renewal) | `lib/features/policies/domain/renewal_rules.dart` | Tested in `test/features/policies/renewal_rules_test.dart` |
| Excel import template columns and how rows are read | `lib/features/backup/import_rules.dart` (`ImportColumn`) | Tested in `test/features/backup/import_rules_test.dart` |
| App lock: how long in the background before it locks again (2 min) | `lib/core/config/app_lock_config.dart` | Uses the phone's own fingerprint / screen lock |
| Privacy policy contact email and date | `lib/core/config/app_info.dart` | Text in `app_en.arb` (`privacy…`) and `docs/privacy-policy.md` |
| App icon | `tool/make_icon.py` | Then `python tool/make_icon.py` |
| Who may use BInOne (invite-only) | More → **Approve agents** (admins only). Admins: a document named by their Firebase UID in the `admins` collection, created by hand in the Firebase console | Rules: `isApproved()` in `firestore.rules` |
| What "Delete my account" removes | `lib/features/more/account_deletion.dart` (`agentCollections`) | Add every new collection here |
| Morning reminder time (9:00 IST) and days planned ahead | `lib/features/reminders/reminder_scheduler.dart`, `reminder_sync.dart` | Re-planned whenever the app's data changes |
| Birthday / anniversary greeting texts, reminder texts | `lib/l10n/app_en.arb` (`greet…`, `morning…`) | English + Hindi |
| Premiums paid / still to pay, money-backs and maturity (received / next / upcoming), Home's 30-day payouts window | `lib/features/policies/domain/money_rules.dart` | Tested in `test/features/policies/money_rules_test.dart` |
| What a scanned document may change on an existing policy | `lib/features/scan/scan_update_rules.dart` | Tested in `test/features/scan/scan_update_test.dart` |
| PDF reports: what each report contains / how the pages look | `lib/features/reports/report_builders.dart` / `report_pdf.dart` | Tested in `test/features/reports/reports_test.dart` |
| Paid-up: minimum full years before a paid-up value (2), estimate formula | `lib/features/policies/domain/paid_up_rules.dart` | Tested in `test/features/policies/paid_up_test.dart` |
| Revival window for lapsed life policies (5 years; ULIP 3) | `lib/features/policies/domain/revival_rules.dart` | Shown as "usually" — policy wording decides |
| What Home's "Today" checklist shows (last day, due today, maturity, money-back, follow-ups, birthdays, weddings) and in what order | `lib/features/dashboard/today_checklist.dart` | Tested in `test/features/dashboard/today_checklist_test.dart` |
| The lists (In grace, Due in 30 days, Lapsed, Expired): which policy goes where, and the 30 days | `lib/features/policies/domain/policy_status.dart` (`DueBucket`, `dueSoonDays`) | Each list opens on its own page (`lib/features/dues/dues_screen.dart`) |
| Birthdays (clients + family members on policies) and wedding anniversaries | `lib/features/occasions/occasions.dart` | Greeting texts: `greet…` in `app_en.arb` |
| Document scanning: server address, photo size, page limit, timeout | `lib/core/config/scan_config.dart` | Server setup: [scan-server/README.md](scan-server/README.md) |
| Which fields a scan reads, and how they fill the policy form | `scan-server/src/schema.ts` + `lib/features/scan/scan_rules.dart` | Tested in `test/features/scan/scan_rules_test.dart` (also checks the two id lists match) |
| Scan model, effort, daily limit per agent | `scan-server/wrangler.toml` → `[vars]` | Then `npx wrangler deploy` |
| What the + button offers | `lib/features/shell/quick_add.dart` | Hidden on the More tab (`agent_shell.dart`) |
| Status rules (in force → in grace → lapsed) | `lib/features/policies/domain/policy_status.dart` | Covered by `test/features/policies/policy_status_test.dart` |
| Who may read/write what | `firestore.rules` | Then `firebase deploy --only firestore:rules` |

**Demo data:** in a debug build (`flutter run`), **More → Demo data** loads made-up clients and policies (ids start with `demo-`) and removes them again; edit them in `lib/features/demo/demo_data.dart`. Release builds don't show this.

**What each policy field is for, and which ones should be scanned or calculated instead of typed:** see [docs/advisor-checklist.md](docs/advisor-checklist.md).

**Adding a new screen:** create it in `lib/features/<feature>/`, add its path to `AppRoutes` and a `GoRoute` in `lib/core/router/app_router.dart`, and build it from the shared pieces in `lib/shared/widgets/` (`SectionCard`, `SettingsGroup`, `ToneBadge`, `NameAvatar`, `EmptyState`, `showSuccess`) so it matches the rest of the app.

**Adding a field to clients or policies:** add it to the model (`fromMap`/`toMap`) in `lib/features/<feature>/domain/`, to the form, to the details page, and to the allowed keys in `firestore.rules`. Old documents without it keep working if the field is optional.

**Adding UI text:** add a key to `lib/l10n/app_en.arb`, then use `AppLocalizations.of(context).yourKey`. The Dart code is regenerated automatically on `flutter run` / `flutter pub get` (or run `flutter gen-l10n`).

## 7. Key packages

| Package | Why |
|---|---|
| `firebase_core` | Connects the app to Firebase |
| `firebase_auth` | Sign-in (anonymous for now, phone OTP later) |
| `cloud_firestore` | The database (agents' codes, later clients and policies) |
| `flutter_riverpod` | State management — shares data between screens (like React Context/Redux) |
| `go_router` | URL-style navigation (like React Router) |
| `intl` + `flutter_localizations` | Translations, ₹ and date formatting |
| `http` | Sends a document to the scan server |
| `image_picker` | Photos of policy pages (camera or gallery) |
| `pdf` | Joins several page photos into one PDF so they are read together |
