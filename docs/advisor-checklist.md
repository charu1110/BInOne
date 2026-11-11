# What an advisor needs in a policy — and how it gets there

Written 2026-11-10 (statuses updated 2026-11-11) from the point of view of an agent servicing a few hundred families
(LIC + HDFC Life + health + motor), and cross-checked against IRDAI rules and what
insurers, aggregators and agent CRMs offer today. Sources are at the end.

**The rule of thumb:** an agent will type something **once**, never every year.
Anything that repeats (renewals, values, statements) must come from a **scan**, a
**calculation** or a **lookup**, or the data will go stale and the app stops being trusted.

Legend for "How it gets in":

| Mark | Meaning |
|---|---|
| ✍️ Manual | Only the agent knows it, or it's a judgment. Keep these few and fast. |
| 🧮 Auto | The app works it out from other fields. Never ask for it. |
| 📄 Scan | Read from a photo/PDF of the policy schedule, benefit illustration, renewal notice or statement — agent reviews before saving. |
| 🌐 Lookup | Fetched from an outside service (paid API or official source). |
| ✅ / 🔜 / ⬜ | Built / planned step / not planned yet |

---

## 1. Every policy (all types)

| Field | Why an advisor needs it | How it gets in | In app |
|---|---|---|---|
| Company, policy number | Identify it at the insurer | 📄 Scan (first line of schedule) / ✍️ | ✅ |
| Plan name **+ UIN** (IRDAI product id, e.g. `512N304V02`) | Same plan name has several versions; UIN links to the right rules, brochure and benefit pattern | 📄 Scan | ✅ field (scan 🔜) |
| Proposer, insured, nominees | Who pays, who's covered, who gets paid | 📄 Scan (names/DOB/relation) + 🧮 match to existing clients | ✅ |
| Start date, term, premium-paying term, mode | Drives every due date | 📄 Scan | ✅ |
| Premium | Collect the right amount | 📄 Scan | ✅ |
| **Premium without tax** vs total paid | Commission is on the base premium. Since 22 Sep 2025 **individual life & health have no GST**; motor and group covers still carry GST — so for motor the two differ | 🧮 from type + date, or 📄 Scan | ✅ motor: parts = before tax, rest shown as GST |
| Who sold it (code / online / other agent) | Commission vs servicing-only | ✍️ (one tap; 📄 scan can read the agent code on the schedule and pick it) | ✅ |
| Next due, grace end, status | Daily work list | 🧮 | ✅ |
| Premiums paid so far / remaining, policy year | "How many years left?" — clients ask this a lot | 🧮 from start + payments | 🔜 4C |
| Payment history (date, amount, how, receipt) | Proof, commission matching | ✍️ one tap "Mark paid" — later 📄 scan the insurer receipt | ✅ |
| Policy document (PDF/photo) | Claims, disputes, client lost his copy | 📄 upload | 🔜 scanning step |
| Agent's note | Context | ✍️ | ✅ |

## 2. Life (savings / money-back / term / ULIP / pension / child)

| Field | How it gets in | In app |
|---|---|---|
| Sum assured, riders (name, cover, premium) | 📄 Scan schedule | ✅ |
| Maturity date | 🧮 start + term | ✅ |
| Maturity amount — guaranteed, or at 4% and 8% | 📄 Scan **benefit illustration** (IRDAI-prescribed format, always has the 4%/8% columns) | ✅ fields, 🔜 scan |
| Survival benefits (money-back dates & amounts) | 🧮 pattern fill today; 📄 scan BI; best: 🧮 from a **plan list** keyed by UIN | ✅ pattern, 🔜 |
| Pension amount / frequency / start | 📄 Scan | ✅ |
| Bonus accrued, loan, surrender value + "as on" date | 📄 Scan the yearly statement / bonus letter — **never typed** (changes every year) | ✅ fields, 🔜 scan |
| **Revival window** for lapsed policies | LIC allows revival up to **5 years from the first unpaid premium**; LIC runs late-fee-concession campaigns (latest Jan–Mar 2026). Show "Revivable until DD-MM-YYYY" on lapsed policies | 🧮 | ✅ "usually revivable until" |
| Paid-up value | 🧮 approximately (SA × paid/payable premiums) for traditional plans; exact from 📄 statement | ⬜ |

## 3. Health

| Field | How it gets in | In app |
|---|---|---|
| Members (name, DOB, relation), own sum insured | 📄 Scan schedule; ✍️ "Add whole family" one tap | ✅ |
| Sum insured, no-claim bonus | 📄 Scan schedule/renewal notice | ✅ |
| Policy period 1–3 years | 📄 Scan | ✅ |
| Waiting periods (initial / pre-existing / named diseases), moratorium dates | 🧮 from covered-since + plan values; values pre-filled (IRDAI max 36 months) | ✅ |
| Covered since, previous insurer (porting) | 📄 Scan (portability is printed on the schedule) | ✅ |
| Co-pay, room rent, deductible | 📄 Scan / plan list | ✅ |
| Pre-existing illnesses declared | 📄 Scan proposal form; ✍️ | ✅ (agent-only) |
| **TPA name + cashless helpline, member/health-card ID** | What a client needs at the hospital at 2 a.m. — the call an agent always gets | 📄 Scan health card | ✅ fields + call button (scan 🔜) |
| Claims (date, member, hospital, cashless/reimbursement, claimed, settled, status) | ✍️ short form; 📄 scan settlement letter | ✅ |

## 4. Motor

| Field | How it gets in | In app |
|---|---|---|
| Registration number | ✍️ (only thing really needed) | ✅ |
| Make & model, fuel, year, registration date, **chassis/engine (last digits)**, RTO | 🌐 **RC lookup** from the plate (Vahan data via licensed API providers, ≈ ₹4 per lookup; needs the owner's consent under DPDP) — or 📄 scan the RC / schedule | ✅ make/model/year/fuel/chassis/engine manual · 🔜 lookup |
| Four cover parts with premium + expiry (from 15 Dec 2026) | 📄 Scan schedule (premium per part must be printed under the new rules) | ✅ |
| IDV, NCB %, add-ons | 📄 Scan | ✅ |
| Next NCB, NCB-lost date (90 days) | 🧮 | ✅ |
| **Hypothecation** (bank/finance company) | Claim money goes to the bank first; renewal needs it | 📄 Scan | ✅ |
| **Nominee for owner-driver accident cover** | Owner-driver PA pays a nominee — the motor form currently hides nominees | ✍️ / 📄 | ✅ shown when owner-driver part is on |
| Previous insurer & policy number | Renewal / NCB proof | 📄 Scan | ⬜ |
| Insurance expiry of vehicles insured elsewhere | **Leads**: RC lookup also returns insurance validity — an agent can see when a family's other vehicles come up for renewal | 🌐 | ⬜ later |
| Claims | ✍️ / 📄 | ✅ |

---

## 5. What I'd get tired of (and the fix)

| Chore | How often | Fix |
|---|---|---|
| Typing a new policy from the schedule | Every sale + every old policy on day one (hundreds) | 📄 **Scan schedule** → form pre-filled → review → save. Plus **Excel/CSV import** (step 10) for the old book. |
| Copying 4%/8% maturity and payout tables | Every life sale | 📄 **Scan benefit illustration** |
| Re-entering motor/health every year | Every renewal | **Renew** button copies the policy; 📄 scan renewal notice for new premium/number/IDV/NCB (4B part 3) |
| Updating bonus / loan / surrender values | Yearly per life policy | 📄 Scan statement; never ask the agent to type |
| Marking premiums paid | Every due | One tap today; later 📄 scan receipt, or 📄 import the insurer's **premium due/paid list** (LIC's agent tools show due lists) |
| Commission reconciliation | Monthly | 📄 Import commission statement (PDF/Excel) → app matches to payments (step 6) |
| Finding a client's policy fast | Many times a day | ✅ search by name / number / plate |

## 6. What should stay manual (and why)

- **Client class, remarks, who sold it** — the agent's judgment and private context.
- **Consent tick** — must be a real, deliberate action (DPDP Act).
- **Payment method / receipt number** — only the agent knows how the client paid.
- **Claim status changes** — until insurers give an API, the agent updates it (one tap).
- **Final review of anything scanned or looked up** — AI and OCR misread; the agent always confirms before saving.

## 7. What can realistically be automatic — and what can't

| Source | Realistic? | Notes |
|---|---|---|
| **Scanning documents with AI** (photo/PDF → fields) | ✅ Yes — highest value | Claude reads the schedule/BI/card through a **server function** (Firebase Blaze plan; API key never in the app). Agent reviews. Works for every insurer because it reads the document like a person. |
| **RC lookup by plate** | ✅ Yes, paid | Licensed providers (Surepass, Gridlines, Cashfree…) return make/model/fuel/insurance validity. ≈ ₹4/lookup. Needs owner consent. |
| **Plan list by UIN** (payout patterns, waiting periods) | ✅ Yes, curated | Built once from brochures for the father's top plans; reused for every client on that plan. |
| **Insurer portals (LIC, HDFC…)** | ❌ No | No public APIs for agents. Scraping or storing agent passwords is **not allowed** (our rule + their terms) — give quick links instead. |
| **Account Aggregator** | ❌ Not for agents yet | Insurance data is flowing through AA, but mainly to insurers for underwriting; an agent app isn't a data user there yet. Watch. |
| **e-Insurance Account / DigiLocker** | ⚠️ Client-side only | Clients can fetch their policy PDFs from DigiLocker / their eIA and **share the PDF** with the agent → then 📄 scan. No agent API. |
| **Bima Sugam** (IRDAI marketplace) | ⏳ Not yet | Phased launch, motor first; repeatedly delayed. Revisit when distribution rules are published. |

## 8. My recommendations, in order

1. **Finish 4B part 3 — Renew + claims.** Renewals are the most repeated work; without Renew, motor/health data goes stale within a year.
2. **Document scanning** (schedule, benefit illustration, health card, renewal notice) with review-before-save. Biggest time saver; turns the day-one import of the father's existing book from weeks into days.
3. **Small field fixes found in this review:** plan UIN, motor nominee (owner-driver PA), hypothecation, chassis/engine last digits, health TPA + card ID, revival window on lapsed life policies, base premium vs total (motor GST).
4. **4C totals** (cover per family, premiums paid/remaining) — what clients and families actually ask.
5. **Commission (step 6)** with statement import — needs the base-premium field from item 3.
6. **RC lookup** for motor — small cost, big "wow" when the agent types a plate and the car fills itself.

---

## Sources

- IRDAI Master Circular on Health Insurance Business, 29 May 2024 — [copy](https://mail.caalley.com/irda24/Master_Circular_on_Health_Insurance_Business_29052024.pdf); [IRDAI Health Dept](https://irdai.gov.in/health-dept); [Business Today on the 36-month cap](https://businesstoday.in/personal-finance/insurance/story/irdai-reduces-pre-existing-disease-waiting-period-from-4-to-3-years-here-is-what-existing-policyholders-should-know-425325-2024-04-12)
- Four-part motor structure from 15 Dec 2026 — [Outlook Money](https://www.outlookmoney.com/personal-finance/irdai-to-introduce-four-part-motor-insurance-structure-from-december-15)
- Benefit illustration format (4%/8%) — [IRDAI 2019 circular via TaxGuru](https://taxguru.in/?p=695702); [Life Products Master Circular 2024](https://taxguru.in/wp-content/uploads/2024/06/Master-Circular-is-issued-under-the-provisions-Of-Section-34.pdf); [Milliman on 2024 surrender-value rules](https://kr.milliman.com/-/media/milliman/pdfs/2024-articles/8-15-24_india-e-alert_product-regulations.ashx)
- GST exemption for individual life & health from 22 Sep 2025 — [Department of Financial Services](https://financialservices.gov.in/exemption-gst-all-individual-life-insurance-and-health-insurance-policies); [DFS insurance GST FAQ](https://financialservices.gov.in/beta/sites/default/files/2026-02/Insurance-gst-faq.pdf)
- LIC revival (5 years; Jan–Mar 2026 campaign) — [LIC press release](https://www.licindia.in/documents/d/guest/press-release-src-english-02012026); [Business Standard](https://www.business-standard.com/companies/news/lic-launches-special-campaign-to-revive-lapsed-life-insurance-policies-126010200896_1.html)
- RC / Vahan lookup APIs — [Surepass](https://surepass.io/vehicle-rc-verification-api/); [Gridlines (≈ ₹3.99/call)](https://gridlines.io/products/rc-api); [Cashfree](https://www.cashfree.com/docs/secure-id/ovd/vehicle-rc.md); [Perfios (consent under DPDP)](https://perfios.ai/rc-verification-api)
- Account Aggregator and insurance — [Sahamati insurance schema changes](https://sahamati.org.in/insurance-schema-changes-account-aggregator-ecosystem/); [Sahamati newsletter June 2026](https://sahamati.org.in/varta-the-sahamati-newsletter-june-2026/)
- Bima Sugam status — [Angel One](https://www.angelone.in/news/personal-finance/bima-sugam-rollout-to-begin-with-motor-insurance-as-platform-adopts-phased-launch); [NewsBytes](https://www.newsbytesapp.com/news/business/irdai-s-digital-insurance-marketplace-bima-sugam-to-go-live-soon/story)
- e-Insurance accounts / DigiLocker — [Ditto](https://joinditto.in/articles/general/understanding-e-insurance-accounts-eia-and-insurance-repositories/); [Money9 on DigiLocker](https://www.money9.com/news/insurance/how-to-fetch-your-insurance-policies-from-digilocker-52954.html)
- LIC agent tools — [Ditto on ANANDA](https://joinditto.in/articles/life-insurance/lic-ananda-app/); [LIC FAQs](https://licindia.in/faqs)
- Agent CRM features in the market — [Agenex](https://www.techjockey.com/detail/agenex)
