# Business and design baseline

Goal: acquire profitable villas, hotels and boutique resorts for Tierra Stay using a consistent sourcing, evaluation, negotiation, due diligence and onboarding process. No scope expansion without owner approval.

## Scope
Dashboard plus nine forms: Lead Register, Owner Meeting, Villa Inspection, Hotel Inspection, Market Comps, Commercial Model, Property Score, Due Diligence, Activity Log. Each lead has an immutable TS-prefixed UUID; subsequent records link to that property. Exact field schema, options, layout and behavior are in `index.html` (SCHEMA, requiredExtra and render functions). Preserve them. The Excel toolkit and local GUI are reference materials; do not replace the cloud implementation with them.

Pipeline stages (as implemented): New lead, Contacted, Qualified, Visit scheduled, Inspected, Commercial review, Due diligence, Negotiation, Signed, Live, On hold, Rejected. Dashboard, saved record search/edit, CSV/JSON export and follow-up tracking remain. Activity can update linked lead. Shared database tracks creator, last updater and audit events. Current refresh behavior: login, save and manual refresh. Current access: active members read/edit/export all; only admins delete. Supabase project administrator manages user access.

## Scoring
Six criteria rated 0–5. Weights: market/location 20, quality 20, revenue 20, owner/terms 15, operations 15, brand fit 10. Weighted sum / 5. 80+ Priority A; 65–79.99 Priority B / improve; below 65 Reject / rework. Blocked legal/safety gate = STOP; not Clear or incomplete score = Hold / verify. Do not alter thresholds or gate.

## Commercial logic (baseline, annual INR excluding GST)
Accommodation revenue = sellable units × days available × occupancy / 100 × ADR. Villa/homestay normally one sellable unit; hotel uses keys. Total property revenue = accommodation revenue + other revenue. RevPAR = occupancy / 100 × ADR. Company revenue: commission/management fee = accommodation revenue × percentage; revenue share = total property revenue × (1 − owner share / 100); fixed lease = total property revenue − annual lease. Contribution = company revenue − three annual company cost inputs. Payback months = setup investment / positive annual contribution × 12. Blank is unknown, zero is known zero. Preserve existing calculations and rounding; flag discrepancies for approval. No return guarantees.

## Visual baseline
Existing CSS palette: #203c31 sidebar, #255e49 brand, #f4f6f2 paper, #c8aa79 accent, #23352e text, #dce4dc borders. Georgia headings and system sans-serif body, responsive sidebar and grouped forms. Preserve approved layout, text labels and responsive behavior. Use reference screenshot and rendered cloud index as visual benchmarks; screenshot is earlier local edition, not a login-screen reference.

## Acceptance checks (dummy data only)
1. Every form retains exact fields, order, grouping, options, validation and defaults; all nine forms save/reload/edit and link to correct property ID. Hotel operational keys cannot exceed total keys. No orphan records.
2. Two executives can access shared records after refresh; a stale edit is rejected; inactive/nonmember/anonymous users cannot access business data. Executive delete blocked server-side; admin allowed, with linked records protected. Verify audit actor and revision.
3. Commercial calculation example: 1 unit, 365 days, 50% occupancy, ADR ₹20,000, other revenue zero, 20% commission = ₹3,650,000 accommodation revenue; ₹10,000 RevPAR; ₹730,000 company revenue. With annual costs ₹100,000/₹50,000/₹50,000 and setup ₹265,000, contribution ₹530,000, payback 6 months. Test all deal models, blanks, zero and nonpositive contribution.
4. Score all 4/5 = 80; clear gate Priority A; blocked gate STOP; unverified gate Hold / verify. Test 65 boundary, incomplete rating and lower scores.
5. Dashboard counts, stage changes, overdue follow-ups and exports match saved data. Test on desktop and mobile. No sensitive credentials in code, commits, logs or exported test files. RLS and server-side constraints tested with separate test users. Document limits, backup/recovery and release rollback before launch.

## Deferred, not part of migration baseline
Direct private file uploads, automatic push sync, offline mode, granular team/region permissions, manager approval workflow, reservations and owner payouts are future features requiring approval. The current prototype has client-side field validation/calculations; server-side hardening should be proposed and reviewed, without altering business outcomes.
