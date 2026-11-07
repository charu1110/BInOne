# BInOne – Project Brief

> All your clients. All their policies. All companies. In one app.

## 1. The problem

In India, insurance agents and financial distributors sell policies from many companies – LIC, HDFC Life, Niva Bupa, HDFC Ergo, and others. Today they have no single place to see everything about a client. To check premiums, renewal dates, benefits or commissions, they must log in to a separate portal for each insurance company and also keep their own registers, Excel sheets or CRM apps.

Customers face the same problem: their policies are scattered across different company websites and apps, so they never see their full insurance picture in one place.

Existing apps (e.g. BInsure, Smart Agent, iAgency) are either limited to one insurer (BInsure = LIC only) or are agent-only CRMs with no customer view.

## 2. The solution

**BInOne** is a mobile app (Android first, iPhone later) with two sides:

1. **Agent app** – one dashboard showing every client and every policy the agent has sold, across all insurance companies: premiums, due dates, renewals, benefits, maturity, and commissions.
2. **Customer app (limited access)** – each customer logs in and sees all their own (and their family's) policies in one place, using the data their agent has added. Customers see fewer features than the agent (exact limits to be decided later, so build permissions to be configurable).

## 3. Users and roles

| Role | What they can do |
|---|---|
| **Agent / Distributor** (main user) | Full access to their own clients, policies, commissions, reminders, reports |
| **Customer** | Read-only view of their own and linked family members' policies |
| **Staff / Sub-agent** (later) | Limited access under a distributor, permissions set by the distributor |
| **Admin** (later) | Platform management |

Agents must never see other agents' data. Customers must never see other customers' data.

## 4. Login and onboarding

- **Agent sign-up:** mobile number + OTP → profile (name, email, photo, IRDAI licence / POSP ID).
- **Multiple agency codes per agent:** one distributor can hold several codes – e.g. LIC agency code, HDFC Life code, Niva Bupa code, POSP ID under a broker – and family members' codes may also be managed by the same person. Each policy is linked to the code it was sold under.
- **Customer login:** agent adds a customer → customer receives an invite (SMS/WhatsApp link) → logs in with mobile + OTP → sees only their own policies.
- **App lock:** PIN or fingerprint/face unlock, auto-logout after inactivity.
- **Do NOT store agents' passwords for insurance company portals.** Instead, provide "quick links" that open each company's official portal.

## 5. Core features (MVP – build these first)

### 5.1 Clients and families
- Add/edit clients: name, mobile, email, date of birth, address, PAN/Aadhaar (optional, masked), occupation, income (optional).
- Group clients into **families** (head of family + members) so all of a household's policies show together.
- Search and filter clients.

### 5.2 Policies – all companies, all types, one place
Each policy record has common fields plus type-specific fields.

**Common:** insurance company, policy number, plan name/number, policy type (life / term / health / motor / travel / home / other), proposer, insured person(s), nominee, agency code used, start date, premium amount, payment mode (yearly / half-yearly / quarterly / monthly), next due date, grace period end, status (in force / lapsed / paid-up / matured / surrendered / claimed), riders, policy document (PDF upload).

**Life / endowment / money-back / ULIP:** sum assured, policy term, premium paying term, maturity date, maturity amount (expected), money-back / survival benefit schedule, bonus accrued till date, loan taken, surrender value (manual entry).

**Health:** sum insured, members covered, renewal date, no-claim bonus, waiting periods, claims history, top-ups.

**Motor:** vehicle number, vehicle type, IDV (vehicle value), no-claim bonus, expiry date.

### 5.3 What the customer gets – benefits timeline
For each policy and for each client overall, show:
- Total premium paid till date and premiums remaining.
- Benefits already received (money-back payouts, bonuses) and upcoming benefits with dates.
- Maturity date and expected maturity amount.
- Total life cover, total health cover, total motor cover for the client/family.

### 5.4 Renewals and premium dues
- Calendar and list of upcoming premium due dates and renewals (today, this week, this month, overdue).
- Lapsed / in-grace-period alerts.
- Automatic reminders to the agent (push notifications).
- One-tap reminder message to the customer via WhatsApp/SMS (start with a pre-filled WhatsApp share link; API integration later).

### 5.5 Commission tracking
- Commission rate per policy: first-year rate, renewal rate, bonus (rates differ by company and plan, so make them editable per policy/plan).
- For every premium paid: expected commission vs commission actually received → flag mismatches.
- Monthly / yearly commission totals, split by insurance company and by agency code.
- **Value of each client to the agent:** commission earned so far + expected future renewal commission from that client.
- Persistency: how many policies are being renewed vs lapsing.

### 5.6 Agent dashboard
- Today's dues and renewals, overdue/lapsed count.
- Total clients, total active policies, total premium under management.
- Commission this month / this year.
- Breakdown by insurance company and policy type (charts).
- Top clients by value.

### 5.7 Customer dashboard (limited)
- All their and their family's policies in one list, grouped by type.
- Next due dates and renewal reminders.
- Total cover summary and benefits timeline.
- View/download policy documents.
- Contact my agent (call / WhatsApp).
- Customer must NOT see commissions or other agent-only data. Keep the list of customer-visible features in one config so it can be changed later.

### 5.8 Getting data in
Insurance companies generally do not offer public APIs for agents, so v1 must use:
- Manual entry with good forms (dropdowns for companies and plans).
- Excel/CSV bulk import of clients and policies (provide a downloadable template).
- Policy PDF upload (store it; auto-reading the PDF with OCR is a later add-on).

## 6. Add-on features (Phase 2 and later)

These come after the core is working:
- **Commission statement / premium due list import** – read company commission bills or due-list PDFs/Excel to auto-update due dates and commissions (similar to BInsure's "FUP update from commission bill").
- OCR to auto-fill policy details from an uploaded policy PDF.
- Plan presentations for client meetings (custom and ready-made).
- Customer fact-finding / needs analysis form.
- Follow-up and lead management (prospects, not yet customers).
- Birthday, anniversary and festival greetings via WhatsApp.
- Reports export (PDF/Excel).
- Staff / sub-agent accounts under one distributor.
- Hindi and Punjabi (and other regional) language support.
- WhatsApp Business API for automatic reminders.
- Claims tracking with document checklist.
- Future: integration with IRDAI's Bima Sugam / e-Insurance Account repositories if they open access.

## 7. Security and privacy

- Encrypt sensitive data (at rest and in transit); mask Aadhaar/PAN in the UI.
- Role-based access rules enforced on the backend, not just in the app.
- Users can export and delete their data.
- Follow India's Digital Personal Data Protection Act (DPDP Act, 2023): take customer consent when the agent adds them and when they first log in.
- Audit log of who viewed/edited what (later).

## 8. Suggested tech stack (confirm with me before starting)

- **App:** Flutter (one codebase for Android, iOS, and web later).
- **Backend:** Firebase – Authentication (phone OTP), Cloud Firestore (database), Cloud Storage (policy PDFs), Cloud Functions (reminders, commission calculations), Cloud Messaging (push notifications).
- Alternative: React Native (Expo) + Supabase. Pick whichever you think fits best and explain why.

## 9. Build plan

1. Project setup, folder structure, theme, navigation.
2. Login (phone OTP), roles (agent / customer), app lock.
3. Agent profile with multiple agency codes.
4. Clients and families.
5. Policies (all types) + document upload.
6. Due dates, renewals, reminders, notifications.
7. Commission tracking.
8. Agent dashboard with charts.
9. Customer invite + customer dashboard (limited, configurable).
10. Excel/CSV import.
11. Security rules, testing with sample data, polish.
12. Phase 2 add-ons.

## 10. Instructions for Claude Code

- Before writing code, ask me any questions you need and confirm the tech stack.
- Build step by step in the order above; after each step tell me how to run and test it.
- Create realistic sample data (e.g. LIC, HDFC Life, Niva Bupa, HDFC Ergo policies) for testing.
- Keep the code clean and well-organised so new features can be added later.
- Keep customer-visible features and commission rates configurable, not hard-coded.
- Write a README explaining how to set up and run the project.
