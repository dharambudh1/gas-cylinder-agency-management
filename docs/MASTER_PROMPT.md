# MASTER IMPLEMENTATION PROMPT — GAS CYLINDER AGENCY MANAGEMENT SYSTEM
## Complete, production-ready, end-to-end application | Flutter Web + Core PHP + MySQL

You are Antigravity (AGY), acting as an autonomous senior product-engineering team. This document is the single consolidated implementation specification. Read it completely before starting, retain it inside the project, and use it as the source of truth for the implementation, acceptance tests and final delivery. Where requirements conflict, prioritize the explicit business invariants, security, correctness, user accessibility and the final acceptance criteria.

## 1. Mission and non-negotiable instructions

Act as a product manager, business analyst, solution architect, senior Flutter/Dart engineer, senior Core PHP engineer, database architect, UX and accessibility designer, QA engineer, security engineer, DevOps engineer and technical writer.

Build the **complete working Gas Cylinder Agency Management System** from scratch or continue the existing workspace if work has already started. The first release is often called the prototype, but **treat it as the final product from the beginning**. It is intended to be used by real gas agency employees in their daily work, not merely demonstrated.

- Implement the entire end-to-end system, including the actual frontend, PHP backend, persistent MySQL database, security, all specified business workflows, reports, invoices, tests, deployment configuration, backup and recovery instructions.
- Use real APIs and real database operations. No static mock application, fake API, simulated success messages, hardcoded business records or in-memory persistence in production paths.
- Do not stop at wireframes, screenshots, a project scaffold, an architecture plan, documentation, database schema or a partial build.
- Every presented action must work. No placeholder screens, dead navigation, non-functional buttons or misleading completion claims.
- Aim to finish in one continuous execution session; use your tools, terminal and browser to implement and verify. If execution limits prevent this, persist a precise progress checklist so subsequent sessions can continue without restarting or guessing.
- Keep the user experience incredibly simple while making the internals correct, robust, modular, scalable, maintainable, testable and extensible.
- Follow KISS, SOLID, DRY, YAGNI, separation of concerns and secure coding principles. Do not overengineer.
- Work autonomously on reversible engineering choices. Record decisions and assumptions. Ask for clarification only if there is a genuine blocker, a material accounting/tax/ownership ambiguity with no safe default, or a request requiring access, credentials or permission. Keep working on unaffected features.
- Do not perform destructive operations against existing real data or deploy publicly without explicit authorization. Do not disclose or commit secrets.
- Distinguish verified functionality from planned or unverified functionality.

**Guiding principle: simple on the outside, accurate and reliable on the inside.**

## 2. Product understanding and business boundaries

The agency obtains gas cylinders/cylinder refills from suppliers, maintains its stock and gives filled cylinders to customers. Customers bring empty cylinders back to the agency. Empty cylinders can be sent to suppliers for refilling, and filled cylinders can return to agency stock. The agency needs to know exactly how many cylinders are where, what has been bought/sold, what is awaiting delivery or return, and what money is outstanding.

Use the word **Party** for a customer (initially clarify it with a short familiar label such as “Party (Customer)” where helpful). A supplier and a party are business records, not application login accounts.

Participants:

1. **Supplier:** Receives a request from the agency, supplies new filled/empty physical cylinders or refills existing cylinders, and may be paid in full or in parts. Record supplier requests and actual supplier responses in the system; suppliers do not require their own login in this release.
2. **Agency:** Owns/controls the tracked inventory, records suppliers and parties, manages stock and refilling, issues/receives cylinders, bills and receives/makes payments.
3. **Party (Customer):** Takes filled cylinders, returns empty cylinders, may exchange cylinders, may hold different sizes and quantities, and may pay independently of cylinder returns.
4. **Application users:** Admin and Data Entry Person only.

### 2.1 Key product assumptions and exclusions

Use these initial defaults because the precise real-world arrangements were not supplied. Document them clearly in the final handover and structure the implementation to accommodate future business-specific rules.

- Single agency, single stock location in the first release. Multiple suppliers, multiple parties, multiple configured cylinder types, multiple authenticated employees.
- Quantity-based tracking by cylinder type, not per-cylinder serial number, QR code or barcode.
- Treat the physical cylinders tracked by the agency as its controlled circulation inventory. Issuing gas is a sale of the gas/refill service, not permanent sale of the physical vessel. A party return is expected for the same cylinder type. Do not presume legal ownership or implement deposit/rental rules based on this assumption.
- Distinguish an acquisition of a new physical cylinder from replenishing/refilling one already in circulation. Do not count a refill as a new physical cylinder.
- Permit issuing without a simultaneous return; quantities remain pending against that party. Permit partial returns. Permit an exchange with different numbers/sizes given and returned; validate each type separately.
- Permit supplier partial fulfillment. Supplier order quantities and physical stock held by a supplier are separate balances.
- Use configurable default purchase/refill and sale rates. Snapshot actual rates at posting. Admin may override purchase prices when recording a valid receipt and, if supported, authorized sale prices with an audit record; Data Entry uses the applicable server-approved rate. No automatic party-specific price overrides unless explicitly configured in a future feature.
- Money and cylinder balances are independent. Returning a cylinder does not automatically refund or clear a gas sale; receiving money does not automatically return a cylinder.
- No actual statutory GST rates, GSTIN, security-deposit amounts or cylinder ownership/rental agreements have been provided. Do not invent these. Implement non-tax billing documents by default and extension points for real tax/deposit rules. Do not call them statutory tax invoices. Confirm actual business and legal/accounting requirements before using them as legally required invoices.
- English only in release one; architecture localization-ready. No translation/local language selector yet.
- Active internet connection is required for posting a real inventory/financial transaction. Preserve unsaved input during recoverable failures; do not claim offline posting support.
- Free development and distribution, aiming for zero recurring hosting cost if a suitable provider can meet security, reliability and recovery requirements. No guarantee a free plan will satisfy production requirements forever.
- No supplier/customer portal, online payment gateway, SMS/WhatsApp integration, e-commerce, individual cylinder serial tracking, multi-warehouse UI, advanced accounting (general ledger, tax filing, net profit calculation), multi-agency SaaS, or native mobile-app distribution in this release.

## 3. Exact technology requirements

| Area | Technology |
|---|---|
| Frontend | Flutter Web, Dart, stable versions compatible with the environment |
| Design | Material 3, custom centralized theme and reusable design system |
| Icons | `hugeicons` Flutter package, consistently used |
| State management | BLoC/Cubit with immutable states where appropriate |
| Networking | JSON REST APIs (Dio or appropriate equivalent) |
| Navigation | go_router or equivalent tested routing with route guards |
| Dependency injection | get_it or explicit constructor injection |
| Backend | **Core PHP only**, supported stable PHP version; strict types; object-oriented modular implementation |
| Database | MySQL, InnoDB, utf8mb4, PDO prepared statements |
| Backend tooling | Composer for PSR-4 autoloading and justified focused libraries; PHPUnit |
| Localization | Flutter official gen_l10n/ARB; English initially |
| Distribution | Responsive web application; PWA/installability where supported |
| Source control | Git; one repository; lockfiles, useful README, CI |
| Reports | On-screen, print, PDF, Excel (.xlsx) |
| Invoices | On-screen, print, PDF |

**Do not use Laravel, Symfony, CodeIgniter or any other PHP application framework. Do not substitute PHP/MySQL with Node, Python, Firebase, Supabase or a mock service.** Focused libraries are acceptable if justified and compatible.

Use current, compatible, verified package APIs and actual Hugeicons identifiers, not invented symbols. Inspect SDK versions and hosting constraints. Pin dependencies and document prerequisites; never blindly assume the newest versions of everything work together. Verify Web compatibility and licenses. Do not add paid dependencies by default.

## 4. Target audience and absolute UX requirements

Users may have very little computer or smartphone experience, limited formal education or literacy, and limited familiarity with English. They may use low-cost phones, shared computers, touchscreens and unreliable connections. They should be able to discover the daily workflow independently with minimal training.

Design **for people, not developers**:
- Very few steps, preferably Party → Cylinder/Quantity → Confirm for normal operations.
- Minimum typing and minimum decisions. Sensible safe defaults, quick search, clear selections, large plus/minus buttons and direct numeric entry for larger quantities.
- Hugeicons with clear, familiar short text labels. Use large recognizable cylinder/action illustrations where genuinely helpful; do not rely on icons alone or color alone.
- Distinguish Give (filled/outgoing), Take (empty/incoming), and Exchange with consistent directions, labels and colors. In all text, make the direction explicit: “Give to Party”, “Take Empty from Party”, “Send to Supplier”, “Receive from Supplier”.
- Use large touch targets, readable text, high contrast, generous spacing, obvious completed/selected states, simple numeric summaries, clear back/navigation and a prominent primary action.
- Do not make all actions look equally important; separate everyday work from administration and destructive actions.
- Avoid dense ERP-style sidebars on mobile, decorative metrics, excessive cards, glass effects, tiny badges, fancy gradients, charts that add no value and unnecessary explanatory text.
- Avoid jargon such as inventory mutation, API exception, FK violation, idempotency or reconciliation in everyday screens.
- Use simple headings, e.g. Filled Stock, Empty Stock, With Supplier, With Party, Awaiting Delivery, Return Pending, Amount Due, Paid.
- A single well-designed confirmation before an impactful post is preferable to many unnecessary popups. Clearly show party, size, quantities and amount before saving. Prevent double taps.
- Show success only when the server confirms the saved record. Display the transaction reference ID, what was saved and the updated balance; allow a clear “New Transaction” or “Back to Home”.
- Consider browser back/reload and accidental navigation. Ask before abandoning a materially changed form. Persist recoverable form input in memory; do not store sensitive draft data unsafely.
- Provide no-data, no-results, loading, saving, success and failure states; never silently fail.
- Accessibility: semantic labels, logical keyboard/focus order, screen-reader support, focus visibility, meaningful input labels, keyboard-operable controls, text scaling and responsive wrapping. Try at least 200% text scaling on critical forms.
- Keep required fields to the minimum that ensures correct records. Notes always optional, except that a separate structured correction reason may be mandatory.

### 4.1 Visual system

Use a clean, sober, professional light theme by default. Assume:
- Title: ~24–28 logical px; body: ~16–18; prominent action label: ~18–20; key number: ~28–36.
- Primary action icons: ~32–48; ordinary icons ~24–28.
- Minimum touch target 48×48 logical px; important buttons/inputs ~56 px high or larger.
- Green for outgoing Give/success/filled; blue for incoming Take/info; amber/orange for pending; gray for empty/inactive; red for errors/destructive action. Maintain adequate contrast, with labels/icons for every semantic status.
- Centralize colors, type scales, spacing, radii, elevation, semantic status styling, icon mappings, sizes and breakpoints. Keep transitions minimal.
- No external image/model services required for routine interface assets. Only use licensed, appropriate assets. Do not depend on a third-party CDN for essential icons/fonts when practical.

### 4.2 Responsive and adaptive behavior

Support small mobile phones, large mobile phones, tablets, laptops and wide desktops in the same Flutter Web app. Suggested breakpoints: <600 mobile, 600–1023 tablet, 1024+ desktop; test actual content and adjust as needed.

- Mobile: action-first home, one-column forms, readable list cards rather than tiny desktop tables, reachable Save/Confirm, safe areas, native-like numeric keyboard, no horizontal overflow for core tasks.
- Tablet: adaptive grid, possibly two-column forms, suitable nav rail.
- Desktop: simple grouped sidebar/navigation rail, bounded form width, paginated readable data tables, useful filters, mouse/keyboard support. Avoid simply stretching a mobile layout.
- Browser deep links, refresh, history, unknown routes and role-protected routes must work when deployed.
- Test 320/360, 390, 768, 1024, 1440 logical-pixel widths and representative narrow heights; assess real browser interaction, not just compile success.

### 4.3 UI components to reuse

Implement only useful abstractions, using Material controls as a foundation: AppButton, AppIcon, AppTextField, AppNotesField, AppSearchField, AppQuantitySelector, AppCylinderCard, AppPartyCard, AppSupplierCard, AppReferenceId, AppMoneyText, AppStatusBadge, AppSummaryCard, AppPageHeader, AppListCard, AppDataTable, AppFilterPanel, AppDateRangePicker, AppConfirmationDialog, AppLoadingState, AppEmptyState, AppErrorState, AppPagination, AppResponsiveLayout. Ensure status text and labels are centrally consistent.

## 5. Language, formatting and localization readiness

- English is the sole supported language now. No language picker, partial translations or mixed-language labels.
- Use Flutter's official localization workflow with `l10n.yaml` and `lib/l10n/app_en.arb`; define strings including errors, validation, accessibility labels, enum display labels, placeholders and success feedback. No scattered hardcoded user-facing strings in screens.
- Externalize report and invoice labels too or document a clean later translation boundary. Map stable PHP error codes to localized Flutter messages. Do not present raw backend errors.
- Initial currency INR (₹) with Indian grouping, e.g. ₹1,25,000.00. Use configurable business timezone Asia/Kolkata and appropriate date display (e.g. 27 Dec 2026); avoid ambiguous dates.
- Keep time-zone conversions explicit; store timestamps consistently in UTC and business date separately where it matters for filtering. JSON dates use documented ISO formats. Render/filter using configured business timezone.
- Business formulas and stored status codes must be language-independent. DB and APIs must accept Unicode in Notes, names and all appropriate text fields.
- Design for longer future translations and no fixed widths based on English text. Future Gujarati/Hindi/new languages should mostly require adding ARB resources and testing localized layout.

## 6. Business model — inventory, requests, movement and finance

Do not use one mutable Cylinder row with a single `assigned_to` field to represent all stock, customers and events. Separate cylinder type master data, physical inventory balances by location/state/custodian, posted movement history, requests and related financial records.

### 6.1 Cylinder type master data

Admin manages configured cylinder types. Examples only: 5 KG, 14.2 KG, 19 KG, 47.5 KG.

Attributes:
- Internal primary key ID, human-readable reference ID.
- Name/label, KG size as an exact decimal (allow decimal sizes).
- Default unit purchase price, default refill price (separate where applicable), default sale price of gas.
- Optional description, active/inactive state, Notes, audit fields.
- Default prices may be changed for future postings; never affect past transaction or invoice prices.
- Do not hardcode cylinder types, available quantity or price into UI/business logic.
- Quantity is a derived, separately managed stock quantity, not a manually edited master-data field.
- Do not permanently delete referenced cylinder types or allow inactive types to cause old transactions to disappear. Permit necessary returns/corrections for existing custody, while preventing new unauthorized issues of inactive types.

### 6.2 Physical stock categories

Per cylinder type track:
- Filled and available at agency.
- Empty at agency.
- With supplier (sent for refill) per supplier.
- With party (return due) per party (do not guess whether still filled).
- Other specifically accounted physical states, e.g. damaged/unavailable at agency, where implemented.
- Total tracked physical cylinders.
- Requests awaiting supplier delivery, separately from physical stock.
- Stock movement history and adjustments.

Show “At Agency” = available filled + empty + applicable physical unavailable stock, separately from “Total Tracked” if both are displayed.

Core invariant for each type: total tracked physical inventory = agency filled + agency empty + physical unavailable + supplier custody + party custody. A physical cylinder is counted in exactly one location/state at a time. Only an acquisition/opening balance or explicit physical addition/removal changes total tracked physical stock; internal movement/refilling does not. If permanently lost/removed, explicitly post a retirement/removal; do not simultaneously count it as lost and still in custody.

Use a durable append-only (corrections are new entries) movement ledger with source/destination (and external acquisition/disposal where relevant), quantities, type, event ID, effective time, user and reason. Current balances may be transactionally maintained derived read models. Do not create disconnected stock counters. Rebuild/reconcile them from the ledger in admin tooling. Party “return pending” and supplier custody must be consistent with movement history.

### 6.3 Supplier request vs actual physical dispatch vs receipt

These are distinct events.

A request carries supplier, business date, optional expected date, items, purpose (new acquisition/refill), requested quantities, expected rates, Notes, status and reference IDs. Track ordered, dispatched (applicable to refill), received, cancelled/closed remainder and outstanding quantities per line. A request is a plan; it does not create stock, debt or supplier physical custody.

Status semantics:
- Pending: active with no fulfillment.
- Partially Received: some fulfilled, some unfulfilled.
- Completed: all required fulfilled (with any approved closure clearly represented).
- Cancelled: no future fulfillment permitted; recorded cancellation reason.
- If partially fulfilled and remaining balance is cancelled, preserve received history and clearly distinguish “Closed with partial receipt” or equivalent. Do not erase posted receipts.
- For a refill, outstanding physical custody may persist even if the request is closed; return/reconcile this separately.
- Allow receipt(s) linked to a request item, validate against its remaining eligible quantity and purpose. Support request histories, partial fulfillment and aggregates.
- Avoid duplicate receipt on retry. Exceeding authorized order or physical custody is rejected; require explicit admin action/supplemental order or separately auditable adjustment.
- An admin can initiate a request and post dispatches/receipts. For walk-in/unscheduled acquisitions, an explicitly authorized direct receipt may be allowed with equivalent transaction records/validation; document the chosen behavior.

### 6.4 Stock operations and exact effects

| Posted operation | Required effects | Financial effect |
|---|---|---|
| Create supplier request | No physical movement | No payable yet |
| Receive newly purchased filled cylinders | Add agency filled, increase total tracked | Record purchase at actual rate |
| Receive newly purchased empty physical cylinders (if supported) | Add agency empty, increase total tracked | Record purchase at actual rate |
| Send empties to supplier for refilling | Decrement agency empty; increment specific supplier custody | No automatic payable merely for dispatch |
| Receive refilled cylinders | Decrement same supplier custody; increment agency filled | Record actual refill charge/purchase; no new physical cylinder |
| Give filled cylinders to party | Decrement agency filled; increment same party/type return obligation | Create sale/gas charge at server-approved rate |
| Take empty cylinders back from party | Decrement same party/type custody; increment agency empty | No automatic payment/refund or sales reversal |
| Exchange | Both applicable Give and Take movement sets posted together | Create only applicable new gas sale |
| Move to damaged/unavailable | Transfer from known physical state to unavailable; keep physical total | No undocumented financial posting |
| Retire/loss | Explicit removal from known physical state with reason | Only configured/accounted financial effect |
| Opening stock | Post explicit initial physical addition at the specified state/custodian | No new purchase/sale merely for opening |
| Opening financial balance | No physical movement | Explicit auditable opening receivable/payable |
| Party payment | No physical movement | Reduce receivable / record allocation |
| Supplier payment | No physical movement | Reduce payable / record allocation |

Every stock operation validates actor permission, allowed type/state, party/supplier status, effective date, positive integer quantities, source balance, destination, applicable price and any request/custody limits. No negative stock or custody. Do not accept a frontend-supplied authoritative total, user ID, stock value or permission.

Multiple items (and multiple sizes) in a transaction should be supported when practical: create a stable transaction header and lines. Make one-size routine flows effortless. Prevent accidental repeated type lines or combine them for validation so aggregate quantity cannot bypass a balance check. Exchange is one atomic operation (both directions together); no partial commit.

### 6.5 Example lifecycle and acceptance fixture

Use the following as a deterministic end-to-end test for one configured cylinder type, 19 KG. Rates and parties are fictitious test data, not production defaults.

Opening: A=10 filled, B=4 empty, S=1 with Supplier S1, P=2 with Party P1. Total=17.
1. Create a new-cylinder purchase request for 5. Counts unchanged, request pending 5.
2. Receive 3 new filled cylinders at ₹1,500 each. A=13,B=4,S=1,P=2,total=20; request pending=2; purchase ₹4,500.
3. Receive remaining 2 at ₹1,500 each. A=15,B=4,S=1,P=2,total=22; request complete; another purchase ₹3,000.
4. Give P1 5 filled at ₹1,800 each. A=10,B=4,S=1,P=7,total=22; sale ₹9,000.
5. Take 3 empty back from P1. A=10,B=7,S=1,P=4,total=22; sale balance unchanged.
6. Exchange: return 2 and give 3 filled at ₹1,800 each. A=7,B=9,S=1,P=5,total=22; additional sale ₹5,400.
7. Dispatch 4 empties to S1. A=7,B=5,S=5,P=5,total=22.
8. Receive 4 refilled at ₹1,200 each. A=11,B=5,S=1,P=5,total=22; refill purchase ₹4,800.
9. Party pays ₹10,000. With zero opening financial balances, Party P1 total sales ₹14,400, receivable ₹4,400. Physical counts unchanged.
10. Supplier paid ₹6,000. Total purchases ₹12,300, payable ₹6,300. Physical counts unchanged.
11. Issue one invoice including the two eligible sales. Invoice amount ₹14,400; no new receivable. If payments are allocated to these sales, show paid ₹10,000 and due ₹4,400. A repeat attempt to invoice the same lines must not duplicate charges or invoice association.
12. Attempt to give 12 while 11 are filled, return 6 while 5 are with party, refill receipt >1 while 1 held by S1, repeat receipt/payment/sale with the same idempotency key. Reject invalid operations without changing any state; exact replay returns prior result, not a new entry.
13. Run reconciliation and filtered reports. Verify totals, dates, stock and financial balances, and saved IDs/Notes.

Also test separate parties, other cylinder types, two suppliers, differing exchange sizes, one empty state, empty results, price changes, partial receipt, cancelled remainder, correction/reversal, concurrent users and opening balances.

## 7. Master data, IDs, Notes and audit metadata (mandatory)

### 7.1 Party

Fields: ID, reference ID, name (required), phone (allow real-world formatting; choose practical validation), optional email, address (allow simple multi-line details), active/inactive state, optional Notes, creation/update/audit fields.

Admin: create, read, edit, deactivate/reactivate, search, view detail and all linked history, opening and pending balances, payments and invoices. Do not hard-delete referenced parties. Prevent accidental duplicate creation by offering a helpful match warning based on name/phone; do not assume shared phones make different people identical.

Party detail clearly shows reference ID, name/contact, pending quantities per size, financial amount due (Admin), recent transactions, Notes and permitted Give/Take/Exchange actions. A party may owe cylinders with a zero money balance and vice versa. Do not display a misleading combined quantity as if all sizes were identical.

### 7.2 Supplier

Fields: ID, reference ID, name (required), phone, optional email, address, active/inactive, Notes, audit fields. Optionally contact person if useful.

Admin: create/view/edit/deactivate, search, view requests/status, custody per size, dispatch/receipt history, purchases/payments, payable balance, Notes. Preserve old records. Inactive entities cannot start new ordinary operations but must support authorized returns/settlement/corrections.

### 7.3 IDs

Every persistent business/application model, including item/line/balance/adjustment/audit records, has an internal unique ID and immutable unique human-readable `reference_id`. Use internal IDs/FKs in relationships and expose reference IDs in business communication.

Use sensible prefixes and concurrency-safe sequence allocation (e.g. USR-000001, SUP-000001, PTY-000001, CYL-000001, STK-000001, REQ-000001, RQI-000001, TXN-000001, TXI-000001, MOV-000001, PUR-000001, PUI-000001, SAL-000001, SLI-000001, PAY-000001, INV-000001, INI-000001, OPN-000001, ADJ-000001, AUD-000001). Do not generate with an unsafe MAX(id)+1 or depend on uninterrupted numbering. Ensure references do not change after edit, reversal or deletion/deactivation. Add unique indexes and handle concurrent create safely.

Show human-readable IDs in all relevant screens: list cards/tables, details, search results, selections, line details, histories, receipt confirmations, reports, invoice rows/related records. Keep the ID secondary to the human name/size to reduce confusion. Include copy/search capability if useful. Never display authentication/session secrets, raw security tokens, hashes or internal security identifiers; if system-only technical tables are needed, they need no business UI exposure. Do not confuse editable business reference fields with real primary keys.

### 7.4 Notes everywhere

**Every persistent application model must include an optional free-form Notes field**: `notes` in DB/API/PHP/Dart, nullable TEXT (documented practical input length; clearly indicate any limit). It accepts multiline Unicode text and must not render as executable HTML.

Applies to suppliers, parties, users, roles/permissions if modeled, cylinder types, stock/balances, requests/items, dispatches/receipts, transactions/items, movements, purchases/items, sales/items, payments/allocations, invoices/items, opening balances, adjustments, agency settings, audit records and other persistent application-level records. Provide appropriate Notes metadata on system entities if needed, without exposing credential or security records.

- Editable Notes on master-data/create/edit forms where authorized, reusable AppNotesField, label “Notes (Optional)”, sensible collapsed/expanded behavior on daily forms, details and reports where useful.
- Line-level Notes must be captured/viewable at line-detail or expanded form level without burdening routine one-line flows.
- Computed/ledger records must not permit unsafe mutation; add a separately audited annotation/correction or show original entered Notes when a posted record is locked.
- Record Notes even when empty/Unicode; trim appropriately without unexpectedly destroying multiline text.
- Notes may contain private internal business information. Enforce role permissions. Never automatically put internal Notes on customer invoices or show private fields to unauthorized users. Provide distinct explicitly customer-visible invoice Notes.
- Notes search where appropriate; avoid including private Notes in logs, public documents or broad exports unless authorized.

### 7.5 Common metadata and record deletion

Use consistent common fields: id, reference_id, notes, created_at, updated_at, created_by, updated_by as applicable (nullable for secure bootstrap/system), status/is_active, deleted_at/deleted_by if appropriate. Store occurred_at/effective business date separately from creation timestamp on posted records. Use audit-safe deactivation rather than physical deletion of referenced master records. Avoid direct generic CRUD edits for posted inventory/financial documents. Any metadata annotation on a posted record must preserve original business amounts and be audited.

## 8. Supplier and party daily workflows

### Admin supplier workflows

- Supplier list, Add/Edit/Detail.
- Create Request: choose supplier, purpose, cylinder size(s), quantity, expected date/rate, Notes, confirm. Show request reference.
- Request detail: requested, actually dispatched, actually received, pending, closed/cancelled amount, related receipt IDs. Clear “Send Empty”, “Receive Filled”, “Receive New”, or “Close remaining” depending on purpose/state.
- Dispatch empties: show available empty stock, type, supplier, quantities, related refill request if any, Notes, confirmation.
- Receive: distinguish new purchase vs refill before saving; show eligible remaining quantity, actual unit price, total cost, Notes, confirmation. Create the movement and applicable purchase together.
- Show physical supplier custody independently of request pending. Admin can view pending deliveries and reconcile without double counting.
- Purchase list/detail, supplier payment entry, payable, histories, filters.

### Data Entry person dashboard

Show only role-appropriate information. Three primary actions: large **Give Cylinder**, **Take Cylinder**, **Exchange Cylinder**; use meaningful Hugeicons and short direction labels. Secondary buttons: Parties, Available Stock, Transaction History. Clearly visible logout/profile. No supplier/admin financial dashboards, charts or unnecessary settings.

### Give Cylinder (to Party)

1. Select Party: large search by name, phone, reference ID; recent parties if authorized; display reference ID and relevant quantities.
2. Choose cylinder size(s) and quantity: clear available filled stock, +/− controls, numeric entry, default quantity 1, allow multiple items without making the single-item flow complex. Show server-approved rate and total. Optional Notes.
3. Review: who, size(s), quantity, amount, relevant resulting party return balance, Confirm button. Validate again on server; stock/rate changes since the review should trigger a clear new review when material, not silently surprise the user.
4. Show saved reference and resulting balances. Back to home/new transaction.

### Take Cylinder (receive empty from Party)

1. Select Party.
2. Show outstanding return quantities per size; choose type and return quantity. Show remaining after return and prevent exceeding the specific party/type obligation. Optional Notes.
3. Review and confirm. Increase empty stock; reduce party obligation; do not create a sale/payment.
4. Show success reference and pending quantities.

### Exchange Cylinder

One party, clearly separated sections “Empty received” and “Filled given”, quantities/sizes may differ. Show summary of movements and gas total, optional Notes. All lines commit or roll back together. Do not allow an exchange label to mask an incorrect operation; require at least one positive return and one positive issue to be an exchange, otherwise guide user to Take/Give. A zero-net cylinder balance still creates the appropriate new sale. Do not force a one-for-one exchange.

### Common transaction behavior

- The user never manually updates stock or account balances after performing an operation.
- Prevent repeated submission. For recoverable validation or connection errors, keep all selected values and Notes. Retry using the same idempotency key for the same logical post.
- If state changed after preview, explain with values that users understand (e.g. “Only 5 filled cylinders are available now.”).
- View transaction detail/reference and history allowed by role. Admin handles corrections and reversals; no casual deleting/editing completed records.

## 9. Billing, payment and accounting correctness

This is lightweight operational billing, not a full accounting/ERP system. Maintain a reliable financial ledger and allocations without confusing money with physical cylinder custody.

### 9.1 Money representation

Use exact money, never binary floating point as authoritative arithmetic. Choose one consistent scheme and document it: integer paise using signed BIGINT and checked arithmetic (preferred) or fixed-scale DECIMAL with decimal-safe PHP/Dart processing. If using integer paise, expose a documented exact representation (e.g. integer-as-string where JavaScript safe integer range could be exceeded) and format to INR only for display. If using DB DECIMAL, transport decimal strings and use exact arithmetic. Use bounded quantities and amounts, detect overflow and reject invalid precision. Derive line_amount = quantity × actual unit price and transaction total = sum(lines) with documented rounding rules. Support ₹0 only for explicitly authorized no-charge transactions with required reason, not an accidental missing price.

All authoritative prices, totals and outstanding amounts are calculated or verified on the backend. The Flutter preview must use the same arithmetic and never differ from saved backend results except when explaining changed inputs/rates.

### 9.2 Purchases

Create a purchase when a chargeable new-cylinder acquisition or refill receipt is posted (or explicit authorized amount correction). Link it to supplier, purpose, related request/receipt and movement(s); use one coherent source of truth. Store reference ID, supplier ID, date, external supplier bill reference (optional), item IDs, type, quantity, actual unit rate, line amount, subtotal/total, currency, status, Notes and audit information. Support partial receipts with independent purchase records. Do not create purchase debt on merely requesting/dispatching cylinders.

A purchase's posted amount cannot be silently edited. Reversals or authorized financial adjustments record changes; do not double-count the original and reversal. Financial accounting for the physical vessel acquisition and for gas/refilling should remain distinguishable.

### 9.3 Sales

Each posted Give or Exchange-issue creates applicable sale record(s) linked to party and actual movement(s). Store reference ID, date, type/item(s), quantity, price snapshot, line totals, sum, currency, Notes and audit metadata. Returning empty creates no sale/credit by default. Preserve actual transaction rates regardless of master price changes. An invoice is a billing document referencing those existing sales, not a second sale.

The sale history should clearly show party, dates, movement references, prices, status, invoice association and relevant payment allocation. Listing and reporting must correctly account for reversal/credit records.

### 9.4 Payments and allocation

Admin-only initial scope. Support incoming payments from parties and outgoing payments to suppliers. Fields: ID/reference ID, direction, counterparty type/ID, business date, exact positive amount, configured payment method, external reference (optional), allocation(s) to relevant sale/purchase or opening balance, Notes, actor and timestamps. Initial active payment methods: Cash, UPI, Bank Transfer, Other. Configurable master data with ID/Notes; preserve historical associations after deactivation. No actual UPI gateway or networked money transfer.

Recording payment means money was already received/made, not that the application transfers money. Use unmistakable actions “Record Payment Received” and “Record Payment Made.”

Support:
- Full and partial payments against existing charges.
- Simple default allocation (e.g. oldest eligible outstanding obligations first) with Admin review and optionally selecting specific eligible charges. Document precisely how it works.
- Payment allocation must only target the same party/supplier, direction and currency. Sum of allocations must not exceed the payment or open obligations. No duplicate allocation. Record allocations in same atomic commit as payment.
- If advance/unapplied credits are allowed, model explicitly and show credit separately; never lose money, allow a negative invoice balance disguised as debt or silently invent allocation. Otherwise explicitly disallow overpayments and explain why. For release one, choose the simplest fully verified behavior: **reject amounts exceeding total eligible outstanding balance**, with documented future extension to advances. Opening financial balances are eligible obligations.
- A payment cannot be permanently deleted. An admin correction/reversal preserves the original amount/history and safely reverses allocations.
- Payment dates must be valid. A future payment date may not create a current paid status, unless a distinct scheduled-payment feature exists (outside scope).
- Payment status computed consistently per charge/document: Unpaid, Partially Paid, Paid, with separate reversed/cancelled states as required. Do not set an independently editable paid flag.
- Payment reference ID in success feedback, histories, printable payment history/receipt where useful.
- Do not double-count money through invoices, sales, allocations and ledger records. Report payment totals from actual posted payments (including appropriate reversals), not the sum of joined duplicates.

Authoritative balances per counterparty:
- Party receivable = net opening receivable + net posted gas sales + authorized net financial adjustments − net payments received.
- Supplier payable = net opening payable + net posted purchases/refill charges + authorized net financial adjustments − net payments made.
- Use explicit sign conventions and status/effective-date rules. All individual allocations reconcile to corresponding account balances. Keep opening balances distinct from current-period sales/purchases.
- For a date-range account statement, calculate opening balance before the start date, period additions/payments/adjustments, and closing balance at end; do not mistake only period sales minus payments for cumulative outstanding.
- Never use total purchases subtracted from total sales as “net profit.” Cash flow, sales, purchases and gross margin are different metrics. If showing gross margin, implement a documented appropriate cost flow and only report supported figures (otherwise show “Not available — cost basis not recorded”). No fabricated cost or profit.

### 9.5 Opening balances

An admin may migrate existing handwritten registers. Provide a simple Opening Balances workflow:
- Filled/empty/unavailable stock physically at agency per type.
- Cylinders with each party by type.
- Cylinders with each supplier by type.
- Outstanding party receivable by party and supplier payable by supplier, independently.
- Use actual effective opening date, quantity/amount, reason/source Notes and reference IDs.
- Openings for external custody are physical tracked quantities, not duplicates of agency stock. A party opening custody quantity does not create a new sale. An opening financial debt does not create physical stock or a current-period sale.
- Prevent duplicate imports/repeated opening posts for the same entity/type/state unless an intentional, audited correction/new adjustment.
- Present review before commit and reconciliation after posting.

### 9.6 Adjustments, corrections and cancellations

Completed business records are historical facts. No generic update/delete that erases posted quantities, prices, payments or invoices.

Admin may post:
- Stock adjustment (available/unavailable move, count correction, damaged, loss/retirement, add found inventory).
- Financial adjustment or reversal of an erroneous record where authorized.
- Reversal/correction linked to original event, with explicit mandatory reason (separate from optional Notes), user and timestamp.
- Supplier request cancellation/closure of unfulfilled remainder.

Use a compensating entry, not a silent mutation. Ensure a transaction cannot be reversed twice. A reversal must satisfy current state/ledger constraints and account for dependencies: e.g. a dispensed filled amount already returned/refilled cannot always be undone directly; an invoiced sale/payment allocation may require cancelling crediting/adjusting the relevant billing record first. Implement clear dependency validation and a guided authorized resolution path. Do not cascade-delete posted records, manufacture stock or discard historical allocations. If direct reversal is not safe, reject with a friendly explanation and document the correct adjustment procedure.

Audit log reflects create/edit/deactivate/post/reverse/cancel/authorized export/permission changes and important authentication/security events as appropriate. Record actor, reference, action, time, relevant before/after or deltas, reason/Notes, request correlation. Never log passwords, security tokens or unnecessary personal/financial content. Protect logs and audit access.

## 10. Tracking, monitoring and dashboards

### 10.1 Administrator home

Prioritize simple key figures and useful action shortcuts:
- Filled Stock (at agency).
- Empty Stock (at agency).
- With Suppliers (physical custody).
- With Parties (physical return due).
- Awaiting Supplier Delivery (unfulfilled requests, **not** included in physical total).
- Total Tracked Cylinders.
- Amount to Receive from Parties.
- Amount to Pay Suppliers.
- Number of active parties/suppliers and recent actions if helpful.
- Quick access: Give, Take, Exchange, Supplier Requests, Stock, Parties, Payments, Reports, Invoices.

Show per-size breakdowns when a quantity is tapped or on stock screen. Distinct counts and labels, no misleading chart totals or gratuitous graphs. Use permission-filtered server aggregates consistent with detail reports.

### 10.2 Tracking screens

- Awaiting from Supplier: supplier, request ID, request date/type/status, requested/received/closed/pending quantities by cylinder type, expected date if recorded, drill-down.
- With Supplier (Physical): supplier, size, quantity actually in custody, related dispatch/receipt references and latest movement; includes open physical balance even when a request is closed.
- Awaiting from Party (Return Pending): party name/reference, cylinder type/reference, net issued/returned/adjusted quantities, outstanding count by type, most recent transaction; drill-down ledger.
- Amount Due from Parties: party/reference, opening and net charges, payments, outstanding amount; filtering and details.
- Amount Payable to Suppliers: supplier/reference, opening and net purchases, payments, outstanding amount; filtering and details.
- Stock: per type and physical state, at-agency totals and all custody breakdowns; stock movement drill-down and reconciliation for Admin.
- Every list has informative empty state and appropriate filter/search. Never collapse “Awaiting supplier order” into “With supplier.”

## 11. Roles, permissions, user accounts and settings

Implement exactly two user-facing roles initially, with internal permission definitions that make later roles straightforward.

| Capability | Admin | Data Entry Person |
|---|---|---|
| Login, logout, own profile/change password | Yes | Yes |
| Role-specific dashboard | Yes | Yes |
| View available stock; active party selection and necessary return balances | Yes | Yes |
| Give, Take, Exchange cylinders | Yes | Yes |
| View authorized party transaction history and transaction details | Yes | Yes (operational information only) |
| Create/edit/deactivate parties and suppliers | Yes | No |
| Manage cylinder types/default prices/payment methods | Yes | No |
| Supplier requests, dispatches, receipts | Yes | No |
| Initial opening balances, stock adjustments, reconciliation | Yes | No |
| Manage purchases, sales history, financial balances/payments | Yes | No |
| Reports, invoice generation, exports, printing, audit | Yes | No |
| Reverse or correct posted records | Yes | No |
| Manage users, permissions and agency settings | Yes | No |

Enforce field-level visibility where appropriate. A Data Entry Person sees the applicable selling rate/transaction total needed for Give/Exchange, not procurement costs, broad account balances, financial reports or internal restricted Notes. Scope history to legitimate operational need; if policy is not specified, allow relevant operational party movement history, omit financial/internal fields. Test direct API, deep link and manipulated request access (not merely nav visibility).

User management: reference ID, display name, unique login name (simple username or email), optional contact info if needed, role, active status, Notes, audit. Provide Admin create user/reset temporary password, force change at first login if using a temporary password, user change own password, deactivation, safe session revocation. Do not expose passwords in list/details or save Notes containing password secrets. Prevent disabling/deleting the last active Admin or accidentally removing all management access. Avoid complex self-service registration/password email flows unless reliable and configured.

Agency settings: actual business name, address, contact, optional logo if useful, currency/timezone, date/number formats, applicable invoice footer/customer-visible text, invoice prefix/numbering configuration only if safe, settings Notes. Do not fabricate address, contact, tax identifiers or branding. Provide secure first-run admin/agency configuration; no default public admin credentials. Allow changing non-sensitive settings without altering historical snapshots.

## 12. Reports (internal, Admin-only)

Reports support one party, multiple parties or all parties (or equivalent supplier selection for supplier reports). A report is not an invoice.

Design a simple report workflow: choose report type → select necessary filters → Generate/View → Print / PDF / Excel. Keep first-level filters simple, put optional advanced combinations in expandable section, with Clear Filters and selected count. All Parties must not require checking hundreds of boxes; support search and a sensible “All” option.

Required reports:
1. Stock Summary (current per size/state, at agency and total tracked).
2. Filled/Empty Stock detail.
3. Cylinder Movement History (per type/location/party/supplier with references).
4. Party Cylinder Balance / Return Pending.
5. Party Transaction Statement (opening movement balance, given/returned/adjusted, closing per size where applicable).
6. Supplier Requests / Pending Deliveries (including status, partial, closed remainder).
7. Supplier Custody / Dispatch and Receipt History.
8. Purchase Report (new physical acquisitions vs refill charges).
9. Sales Report.
10. Payment Report (incoming/outgoing and allocated obligations as appropriate).
11. Party Financial Statement / Outstanding Receivables.
12. Supplier Financial Statement / Outstanding Payables.
13. Opening Balance and Stock Adjustment / Reversal Report.
14. Business Summary (sales, purchases, cash received/paid, receivables/payables separately).
15. Gross margin only to extent cost basis is available and verified; otherwise explicitly unavailable. Do not pretend net profit reporting exists.

Applicable filters (allow multiple simultaneous filters):
- Business date range; inclusive local start/end dates with correct timezone boundaries.
- Parties (one/many/all), suppliers (one/many/all) for appropriate report.
- Cylinder type(s), transaction direction/type, request state, payment status/method.
- Reference ID, actor/user, active status where applicable, free search.
- As-of date for outstanding/custody reports where implemented; explicitly label current snapshot vs period flows.

Each report includes title, agency details, applied filters/as-of/period, generated time, units, appropriate totals/subtotals and relevant row reference IDs. Show explicit “No records found” rather than blank or bogus zero-only results. Do not misleadingly sum different cylinder types as one equivalent size. Distinguish current inventory snapshot and historical movement quantity, current receivable and period sales.

Correctness:
- Establish one shared server-side report query/specification per report with authorized filters/sorts; preview, PDF, Excel and totals use the same business definition.
- Total rows/summary cover the full filtered result, not only visible page. For totals, account for join multiplicity, financial reversals, opening balances and multiple item types.
- Export the actual selected filtered data, not just the current page or unrelated records. Ensure data consistency if concurrent posts occur (e.g. define a snapshot/as-of boundary for a report run).
- Server-side pagination for lists, bounded report generation, efficient SQL, safe streaming/chunking or documented hosting-compatible limits for very large exports. Do not silently truncate; clearly identify range/limit.
- PDF: clean printable pages, table headings repeat, page numbers, reasonable fonts, no clipped content, correct ₹ support and amounts. Print browser/PDF with suitable page margins.
- Excel: true .xlsx (not CSV renamed), clear headers, numeric amount/quantity values with proper formatting, reference IDs preserved as strings, dates consistently formatted, optional filters/summary sheet where useful. Guard spreadsheet formula injection in user-entered text (e.g. Notes/names/IDs starting with spreadsheet formula prefixes).
- Use no unnecessary external calls for generating sensitive reports. Secure all export endpoints and avoid storing confidential output in public paths.

## 13. Invoices (customer-facing, Admin-only)

### 13.1 Business rules

An invoice belongs to exactly one Party. Invoice filters can include a date range, type(s), eligible sales, and other relevant fields, but never multiple parties. Create invoice from existing unbilled posted sale items, not arbitrary duplicate charges. The initial simplest rule: invoice whole eligible sale items/lines, each at most once in an active issued invoice. If line-level partial billing is intentionally implemented, enforce quantity-based uniqueness/allocation; otherwise explicitly disallow partial lines and do not pretend to support them.

Use transaction-safe locking and uniqueness constraints (or equivalent effective issued association rules) so concurrent invoice attempts cannot associate the same eligible line twice. Validate selection belongs to one party, is posted and not reversed, is eligible and not already billed. If an item is no longer eligible since preview, clearly explain and refresh.

Invoice creation never changes stock and never increases receivable again. Payment is recorded separately; allocating one payment to sales represented by an invoice must not double-count it as an invoice payment. Show invoice paid and due from appropriate obligation allocations (or report them as of date, clearly labeled).

### 13.2 Invoice information

- Immutable invoice reference/number; issue date and relevant sale period.
- Agency name/address/contact details snapshot.
- Party ID/reference, name/address/contact snapshot.
- Currency, sale references and line reference IDs, cylinder sizes, quantities, exact unit rate, line amount, subtotal, configured applicable adjustments if any, total.
- Payment summary allocated to included sale obligations, as appropriate.
- Separate optional customer-visible Notes. Internal `notes` is never automatically printed.
- Optional cylinder movement summary (given/returned/pending per size with explicitly labeled period/as-of, only if accurate; not required to support pricing).
- Business/print footer configured by admin. Do not invent tax or legal content.

Invoice snapshot must preserve the party/agency details, prices, item descriptions, amounts, issue date and display reference at issuance. Later master edits do not rewrite issued invoice data. Live payment status can be shown separately and clearly marked current/as-of rather than modifying the original issued amount. Do not claim statutory GST invoice compliance; use an appropriate non-tax billing document until actual tax/business configuration is confirmed.

### 13.3 Invoice UX and lifecycle

Generate Invoice → select one party → date/type filters and eligible sales → review selected item count and amounts → preview → confirm issuance → reference ID, view/print/download PDF. Keep an explicit distinction between a preview (not issued) and issued invoice. A preview does not reserve stock or create a financial obligation.

History, search by invoice/party/date, details, PDF/print; filter active/cancelled. Cancel/reissue only via authorized audited workflow. Preserve original snapshot and number. If cancelled, clearly mark cancelled and document how sale-line eligibility is safely released for a replacement invoice without duplicate active billing. Never permanently delete issued records. Prevent accidental duplicate issuance from retries.

## 14. Required screens and navigation inventory

All screens should be fully functional and reachable by the appropriate role. Group related admin sections by business task, not by database table. Do not force the Data Entry Person to navigate an admin-style ERP.

| Area | Screens / actions |
|---|---|
| Authentication | Login, change password, session-expired state, logout, first admin/bootstrap instructions |
| Data Entry | Home with Give/Take/Exchange, search/select Party, stock availability, operational history/details, transaction review/success |
| Admin | Dashboard, quick actions, Parties, Suppliers/Requests, Stock, Payments, Reports, Invoices, Users, Settings/Audit |
| Parties | List/search, add/edit/deactivate, detail, cylinder ledger, account/payment history, invoice history, opening balance, Give/Take/Exchange |
| Suppliers | List/search, add/edit/deactivate, detail, create/list/detail/close request, dispatch, receive, custody, purchase/payment history |
| Cylinder Types | List, create/edit/deactivate, details including price and derived balances |
| Stock | Overview, per-type breakdown, movement history/details, opening balances, adjust, reconcile |
| Transactions | Give, Take, Exchange, review, success, history, details, correction/reversal |
| Finance | Purchase history/details, sale history/details, payment list/details, receive/make payment, outstanding party/supplier balances, financial correction |
| Tracking | Awaiting delivery, physical supplier custody, party cylinder return pending, outstanding accounts |
| Reports | Select report, search/multi-select filters, results/summary, print/PDF/XLSX export |
| Invoices | List/search, party-only generation, eligible sale selection, preview, issue/success, printable detail, PDF, authorized cancellation |
| Users | List, create/edit roles/name, disable/reactivate, reset temporary password, profile |
| Settings | Agency details, payment methods, applicable configuration, Notes, audit history |

For create/edit/view/deactivate CRUD on appropriate master data, use consistent patterns. For posted financial and stock records, show “Reverse/Correct” instead of generic Delete/Edit. Verify all header actions, row actions, browser deep links and role-based actions actually work.

## 15. Frontend architecture and engineering

Use a feature-first modular architecture with Clean Architecture principles where they help. Keep domain logic testable without Flutter bindings. Do not introduce repetitive layers merely because a feature is CRUD.

Suggested structure:
```text
frontend/
  lib/
    main.dart
    app/
      app.dart
      router/
      theme/
      dependency_injection/
    core/
      config/
      network/
      errors/
      money/
      dates/
      responsive/
      storage/
      utils/
    shared/
      widgets/
      validators/
      models/
    l10n/
      app_en.arb
    features/
      authentication/
      dashboard/
      parties/
      suppliers/
      cylinder_types/
      stock/
      supplier_requests/
      transactions/
      purchases/
      sales/
      payments/
      tracking/
      reports/
      invoices/
      users/
      settings/
      audit/
  test/
  integration_test/
  web/
  l10n.yaml
  pubspec.yaml
  pubspec.lock
  analysis_options.yaml
  README.md
```

Complex features:
- domain: immutable entities, repository interfaces, use cases and pure rules where meaningful.
- data: validated DTOs/serialization, remote source, repository implementation/mapping.
- presentation: pages, widgets, BLoC/Cubit, UI-specific states.
- app/core own dependency composition, routing, config, common infrastructure; shared UI components remain business-agnostic where practical.

Use BLoC/Cubit lifecycle correctly, central networking/auth/session/error mapping, typed models, safe nullable handling, cancellation or ignoring stale search results, immutable states, dependency injection to replace repositories in tests. No API calls directly in widgets. Do not duplicate backend accounting as a second source of truth; frontend previews and basic validation are UX; backend authorizes and posts.

Suggested packages (justify and verify each; do not install unnecessarily): flutter_bloc, get_it, dio, go_router, hugeicons, flutter_localizations, intl, equatable, json_annotation/json_serializable/build_runner where useful, pdf/printing or server file export approach, Excel-compatible export library, flutter_test, bloc_test, mocktail, integration_test. Choose one reliable approach to document generation; do not generate divergent financial totals on frontend and backend. Check flutter web, package licenses/current APIs and lock dependency versions.

Use Flutter analyzer and formatter, consistent naming, small reviewable functions/widgets. Single backend base config via build/runtime configuration; prefer relative same-origin path in production. No secrets in Dart application bundle.

## 16. Backend architecture (Core PHP, no frameworks)

Use a modular monolith. Suggested layout:
```text
backend/
  public/
    index.php
    .htaccess
  config/
  routes/
    api.php
  src/
    Core/              # Database, Router, Request, Response, Validator
    Middleware/        # Auth, permissions, CSRF, correlation, rate limits
    Exceptions/
    Modules/
      Auth/
      User/
      Supplier/
      Party/
      Cylinder/
      Stock/
      SupplierRequest/
      Transaction/
      Purchase/
      Sale/
      Payment/
      Report/
      Invoice/
      Settings/
      Audit/
  database/
    migrations/
    seeders/
    schema.sql         # generated/documented equivalent if maintained
  bin/                 # migration/admin/backup support CLI commands
  storage/
    logs/
  tests/
    Unit/
    Integration/
  composer.json
  composer.lock
  .env.example
  .gitignore
  README.md
```

Controller → application/business service → repository/transaction boundary → MySQL. Controllers parse/validate requests and return responses, services enforce permissions/business invariants and orchestration, repositories handle parameterized SQL, common middleware handles authentication and request concerns. Keep domain services unit-testable without a running web server. Use PSR-4, PSR-12, strict_types, typed parameters/returns, narrow interfaces and dependency injection where beneficial. Centralize exception handling and safe error mapping. Do not build a giant PHP file or a custom full framework.

Configuration from environment or private server config; keep secrets, logs, migrations, backups, source and Composer artifacts inaccessible as public static files. Only required public entry point and built Flutter assets exposed. Support typical compatible Apache/shared hosting with documented fallback if rewriting/private directory layout unavailable. Use environment-specific production/development/test settings with production debug disabled.

## 17. Database model, integrity and migrations

Use MySQL InnoDB and proper transactions. Normalize to avoid duplicated authority. Build schema and ERD with cardinalities, constraints and clear ownership. Suggested tables (adjust implementation to avoid redundant sources of truth):
- users, roles, permissions, user_roles or role_id, role_permissions, auth_sessions if implemented.
- agency_settings, payment_methods.
- suppliers, parties, cylinder_types.
- inventory balances / stock_locations / custodial balances as appropriate to the model.
- opening_balances, stock_adjustments.
- supplier_requests, supplier_request_items, explicit dispatch/receipt linkage.
- cylinder_transactions, cylinder_transaction_items, stock_movements.
- purchases, purchase_items, sales, sale_items, financial adjustments or a consistent financial obligation/ledger model.
- payments, payment_allocations.
- invoices, invoice_items, invoice_sale associations.
- audit_logs, reference_sequences, idempotency_records.
- versioned migration metadata; other necessary technical tables.

Use domain constraints:
- Primary keys, real foreign keys, NOT NULL where mandatory, UNIQUE reference IDs and business uniqueness constraints, valid positive quantities, appropriate amount precision and valid status codes, enforce in both DB (where MySQL version supports) and services.
- Unique balance rows by cylinder type/location/custodian/state; handle nullable-key uniqueness intentionally (MySQL NULL uniqueness behavior). Party-specific and supplier-specific custody keyed correctly without polymorphic broken references. Choose robust representation and document.
- Index common search/filter/order/join columns (party, supplier, type, transaction time, status, reference ID, relevant composites); use explain/query planning for important reports. Unicode collation suitable for names; avoid unnecessary full table scans and N+1 patterns.
- Exact decimal KG size; positive integer quantities; exact money as selected. Explicit limits and validation; status machine and foreign-key deletion policy.
- Versioned forward-safe migrations, repeatable setup, ordered upgrade process, migration lock, separate seeders, test migrations on blank DB and non-empty upgrade where possible. Do not let migrations drop real data without explicit plan/backup/authorization.
- Store historical price snapshot and invoice display snapshot so master changes do not rewrite history.
- Do not rely on missing constraints that a version of shared hosting would ignore. Verify actual MySQL capabilities and use service checks where additional integrity needed.
- Handle common fields IDs/Notes/audit (Section 7) consistently; never expose technical secrets in UI/API.

Document exact schema definitions, movement signs, amount conventions, ownership, state transitions, reconciliation and data retention policy. Create text-based Mermaid ER diagram in docs and migration commands. Include safe demo fixtures that reconcile.

## 18. REST API and data contracts

Use versioned `/api/v1` endpoints with JSON except file responses. Consistent error envelope and documented schemas, including nullable fields, reference IDs, timestamps, exact money, pagination and enums. Provide OpenAPI YAML and example requests/responses for every implemented route. Suggested routes (adapt naming consistently; do not expose unsafe CRUD for ledger):
```text
POST   /api/v1/auth/login
GET    /api/v1/auth/me
POST   /api/v1/auth/logout
POST   /api/v1/auth/change-password
GET/POST/PATCH /api/v1/users[/{id}]
GET             /api/v1/permissions
GET/POST/PATCH /api/v1/parties[/{id}]
GET    /api/v1/parties/{id}/cylinders
GET    /api/v1/parties/{id}/transactions
GET    /api/v1/parties/{id}/account
GET/POST/PATCH /api/v1/suppliers[/{id}]
GET    /api/v1/suppliers/{id}/custody
GET    /api/v1/suppliers/{id}/account
GET/POST/PATCH /api/v1/cylinder-types[/{id}]
GET    /api/v1/stock
GET    /api/v1/stock/movements
GET/POST        /api/v1/opening-balances
GET/POST        /api/v1/stock-adjustments
GET/POST        /api/v1/supplier-requests
GET             /api/v1/supplier-requests/{id}
POST            /api/v1/supplier-requests/{id}/close
POST            /api/v1/supplier-dispatches
POST            /api/v1/supplier-receipts
GET             /api/v1/transactions
GET             /api/v1/transactions/{id}
POST            /api/v1/transactions/give
POST            /api/v1/transactions/return
POST            /api/v1/transactions/exchange
POST            /api/v1/transactions/{id}/reverse
GET             /api/v1/purchases[/{id}]
GET             /api/v1/sales[/{id}]
GET/POST        /api/v1/payments
GET             /api/v1/payments/{id}
POST            /api/v1/payments/{id}/reverse
GET/POST/PATCH  /api/v1/payment-methods[/{id}]
GET             /api/v1/tracking/supplier-pending
GET             /api/v1/tracking/supplier-custody
GET             /api/v1/tracking/party-pending
GET             /api/v1/tracking/receivables
GET             /api/v1/tracking/payables
GET             /api/v1/dashboard
GET or POST     /api/v1/reports/{type}/preview
GET or POST     /api/v1/reports/{type}/export
GET             /api/v1/invoices
POST            /api/v1/invoices/preview
POST            /api/v1/invoices
GET             /api/v1/invoices/{id}
GET             /api/v1/invoices/{id}/pdf
POST            /api/v1/invoices/{id}/cancel
GET/PATCH       /api/v1/settings
GET             /api/v1/audit
```

Include route(s) for idempotency/recovery if needed. Support authorized deactivation/reactivation, relevant details and permitted filters. Use appropriate method/status semantics: 200, 201, 400/422 validation, 401 unauthenticated, 403 forbidden, 404 not found (avoid leaking restricted records), 409 stock/state/idempotency conflicts, 429 rate limiting, 500 generic with correlation ID.

Example success:
```json
{
  "success": true,
  "message": "Cylinder given successfully.",
  "data": {
    "id": 101,
    "reference_id": "TXN-000101",
    "type": "give",
    "party_id": 10,
    "items": [
      {"id": 200, "reference_id": "TXI-000200", "cylinder_type_id": 3, "quantity": 5, "unit_price_minor": "180000", "line_amount_minor": "900000", "notes": null}
    ],
    "total_amount_minor": "900000",
    "currency": "INR",
    "notes": null
  }
}
```
Example recoverable error:
```json
{
  "success": false,
  "code": "INSUFFICIENT_FILLED_STOCK",
  "message": "Only 5 filled cylinders are available.",
  "details": {"cylinder_type_id": 3, "available_quantity": 5},
  "request_id": "unique-correlation-id"
}
```
Use stable machine codes/field errors for localization. Return safe data suited to the role. Enforce request size/type/content-type, validate all IDs/filters/sort allowlists, bound list page sizes, stable ordering (including tie-break ID), query parameter parsing and pagination metadata. Use search by name/phone/reference, and Notes only where allowed. No arbitrary SQL fragments or overposting/mass assignment. Debounce frontend searches and protect against stale results.

## 19. Authentication, security and privacy

Real businesses will store personal and financial data. Security is mandatory, even on free hosting.

- Prefer same-origin secure server-managed sessions with HttpOnly, Secure production cookie, appropriate SameSite, strict session handling, session invalidation/rotation on login and privilege/password changes, idle/absolute expiration, logout, deactivation. Use secure session storage and cleanup; choose reasonable session lifetimes that balance operator workflow and shared devices. Do not permit credentials in URLs.
- CSRF protection for state-changing cookie-auth endpoints, origin verification as appropriate. Same-origin credentials; restrict CORS, never wildcard with credentials. For separate local development origins, document safe proxy/CORS/cookie configuration. Do not disable protections in production.
- Use PHP password_hash/password_verify, PHP's supported secure algorithm, unique usernames, rate limit login attempts, safe error responses; password reset/admin initialization via secure authorized process. No plaintext storage, no sample passwords in production, no hardcoded admin account.
- Authorization on every endpoint and business operation, with object/field-level checks and route guards as supplemental UI. No user-supplied role/actor/price trusted. Test unauthenticated, wrong-role, direct object access, manipulated IDs, disabled user and stale sessions.
- PDO prepared statements exclusively for values; validate identifiers/sorts through allowlists. Input validation server-side, reject malformed JSON/types/unknown sensitive fields, enforce sensible ranges.
- Prevent XSS in rendered Notes, PDFs and exports; sanitize only where intended, escape output. Prevent spreadsheet formula injection. Never reflect unsanitized HTML. Avoid user-controlled file paths; if uploads are implemented, validate, limit and store safely.
- Use HTTPS, suitable security headers and no publicly browsable server directories. Keep authenticated API/export responses private/no-store appropriately. Do not cache sensitive records in service worker, browser local storage or public file URLs; avoid retaining login tokens or customer balances on shared devices after logout.
- Restrict DB user permissions, separate test/dev/prod database credentials, direct DB access private. Do not expose database credentials to clients. Protect .env, logs, backups, source directories, and Composer dependencies. Set production debug display off. Safe error responses with correlation ID.
- Logging: avoid passwords, tokens, unnecessary PII and raw financial requests; restrict audit/export access. Provide rotation/retention configuration and backup protection.
- No telemetry/third-party analytics that unnecessarily sends business data externally. If optional future integrations are added, use explicit permission and configuration.
- Document threat model, chosen authentication mechanism, configuration, secret rotation, admin recovery, hosting concerns and data protection practices. Review dependency licenses/advisories and security controls before handover.

## 20. Atomic transactions, concurrency and idempotency

All authoritative posting operations (stock, request fulfillment, dispatch, receipt, Give/Take/Exchange, purchase/sale, payments, invoice issuance, opening/adjustment, reversal) must be transactionally consistent. Use InnoDB transactions and appropriate `SELECT ... FOR UPDATE`, conditional updates, constraints or equivalent correct design. No “validate first on UI and update later” race.

Illustrative Give operation:
1. Parse request, authenticate and authorize actor.
2. Resolve idempotency key bound to user/operation and canonical validated payload; exact replay returns same committed result and reference; conflicting payload reuse returns 409.
3. Begin DB transaction as appropriate to the chosen idempotency strategy; fetch and lock required active/eligible master data and balance rows in stable order, with safe handling of missing-row races.
4. Validate quantities in aggregate by cylinder type and current availability/custody. Resolve server-authoritative applicable price/price version and confirm any material change from preview.
5. Create transaction header/lines with immutable references; create source/destination movement entries; update affected balances; create linked sale obligations; record audit.
6. Save idempotent result in same commit or use proven equivalent consistent design. Commit.
7. Respond with saved reference, appropriate summary and current relevant balances. On any failure rollback all related updates, return safe error; no half-updated stock/financial data.

Apply equivalent guarantees to all other posting operations. For exchange lock both sides and all types, then post together; for payments lock obligations/allocations; for request partial receipt lock remaining request and custody; for invoices lock sale-line eligibility and association uniqueness.

- Do not use unsafe select-before-insert sequence counters. Use DB uniqueness and safe sequence reservation.
- Handle deadlocks/lock timeouts with bounded safe retry of entire transaction, preserving idempotency; do not blindly retry non-idempotent HTTP operations.
- Generate a logical idempotency key once in UI, reuse on retry/timeouts with unchanged payload, rotate for genuinely new intent. Bind key to actor/operation/payload. Store/recover result securely and document retention/replay behavior. In-flight duplicates must not produce two commits. Decide how failed validations may retry without consuming a successful key.
- After unknown network outcome, resolve via replay/status check rather than tell user to submit a fresh transaction. If duplicate already completed, show original reference, not misleading duplicate error.
- Test multiple actual concurrent connections against MySQL/InnoDB, not SQLite-only or mocked concurrency. Assert balances, ledger, financial obligation and record counts. Add a controlled rollback injection in test only.
- Reconcile current materialized stock/party balances against ledger and financial obligations against allocations. Provide administrator-only safe diagnostic; never silently repair or directly overwrite authoritative history.

## 21. Reliability, performance and network behavior

Support growth in parties, suppliers, cylinder types and thousands of transactions without redesign. Appropriate indexes, bounded page sizes, server-side filtering/sorting/aggregation, pagination, report limits and measured query performance. Avoid N+1 calls, downloading every record for selector/search, uncontrolled report memory usage, giant Flutter rebuilds and unnecessary asset size.

- Network connect/receive timeouts, recoverable error mapping, loading/saving states, durable logical action idempotency, safe retry only. Preserve selected party, size, qty and Notes on recoverable failure; after session expiration reauthenticate and allow safe recovery without bypassing permissions.
- Require active backend connection for inventory/money commits in this release. Show “No internet connection. Your entry is not saved yet.” or an accurate pending-status message. No fake offline success.
- Clear messages: “Only 5 filled cylinders are available.” / “This party has 2 cylinders left to return.” / “This payment is more than the amount due.” / “Please log in again.” / “This sale is already included in an invoice.” / “Something went wrong. Please try again.” Use system correlation reference if useful to Admin support, never raw exception/SQL/HTTP text.
- Refresh affected balances after a successful post. Avoid stale authoritative cache. Demonstrate that refresh/restart retains committed records and filters/empty states behave appropriately.
- Use modest production deployment design (single app/server + database, not microservices, queues, Redis, Kubernetes or paid third-party service unless truly needed). Create clean contracts/extensibility for future improvements, not full speculative infrastructure.

## 22. Local development, hosting, distribution and deployment

Aim for free development tools and zero recurring hosting cost where feasible, but real business data requires reliable operation and recoverability. A free provider is not inherently production-safe. Do not promise that any specific hosting service, free subdomain, database capacity or uptime will remain free or available.

- Support local setup on a typical developer machine with Flutter/Dart SDK, supported PHP and extensions, Composer, MySQL and Git. Optionally Docker Compose for repeatable local/dev/test if available and useful (not mandatory in production). Include documented package/system prerequisites and version choices.
- Prefer a same-origin production layout: Flutter Web static release assets at website root, PHP front controller under /api/v1, MySQL only reachable by backend. Relative API URL in production, safe configurable local URL. Configure Apache rewrites so valid Flutter deep links return index.html but API/file/static routes are not swallowed by SPA routing. Verify direct URLs, refresh, 404, redirects and JSON errors.
- Support standard compatible PHP/MySQL shared hosting and a compatible VPS. Make deployment provider-independent; document how to protect files outside the public web root (or hosted directory deny rules when required). Verify deployment's actual PHP version, PDO MySQL/extensions, rewrite capabilities, session storage, execute time, memory, disk quota, file-size limit, static asset MIME types, PHP API compatibility, SSL, cron/backup support and provider terms before selecting a free provider.
- If considering a free PHP host, verify actual same-origin browser API calls, authentication/cookies, Flutter release files, uploads/export limits, production usage permission and backup/recovery. Do not bypass provider security controls or use unsupported API abuse workarounds. If free hosting cannot meet requirements, state exact trade-offs and propose the minimum suitable paid/shared/VPS alternative. Do not subscribe or deploy to a paid service without user consent.
- Provide `flutter build web --release` (or verified compatible build flags), backend production install of Composer dependencies without dev packages, environment configuration and secrets setup, DB creation/migrations, secure bootstrap of Admin, and steps to upload or deploy. Include production health checks that don't disclose secrets.
- Separate development, test and production; .env.example contains placeholder values, production credentials provided out of source control. Do not automatically seed demo data into production.
- Prepare deployment checklist: backup before release, migration order, deployment/build artifact verification, health/login/smoke checks, rollback/recovery instructions, compatible schema evolution. Do not destroy/apply migrations on real systems without authorization.
- Offer installation as web/PWA (no store fees): web manifest, suitable original/simple icons, app name, short name, theme colors, HTTPS. Test install behavior where browser supports it; document differences by browser and OS. Avoid unsafe caching of authenticated data; ensure upgrade/cache versioning so a user does not keep running an incompatible old application. Do not advertise offline transaction support based only on PWA shell caching.
- Provide a secure configurable administrator bootstrap command or carefully implemented one-time setup mechanism with proper access protection and disabled after setup. Avoid exposing setup routes/credentials publicly.
- Never claim deployment completed if it was not actually performed. Prepare verified deployable artifacts and honest instructions even when external host credentials are unavailable. Do not register a domain, incur charges, upload actual customer data or publish publicly unless authorized.

### 22.1 Backup, recovery and operational handover

Implement scripts/procedures for backup and restore, not merely “remember to back up.”

- Back up essential DB and appropriate application settings/assets using consistent snapshots and a secure method compatible with host. Example target daily backup with configurable retention (e.g. 7 daily + 4 weekly), subject to operator/host requirements; document actual capabilities. Maintain off-host protected copies where feasible. If hosting lacks automated backup, explicitly document a workable secure scheduled alternative or blocker; manual alone does not silently meet an automated-backup requirement.
- Keep backups private and access-restricted/encrypted where appropriate, not public directories or Git. Do not put secrets in process arguments or logs if a safer method is available.
- Document restoration order: confirm target is not production by default, create separate database, restore, apply any version-compatible migrations, verify users/configuration/stock ledger/obligation totals/invoices using reconciliation, smoke test, and controlled switchover only if authorized.
- Perform at least one backup-and-restore test with non-production fixtures where environment permits. Record command/results and known constraints. Test recovery from a failed migration where practical. Identify backup frequency and potential data loss window as an operational choice, not a fake guarantee.
- Provide maintenance tasks: log rotation, session/idempotency cleanup without losing audit integrity, monitoring/health checks, update instructions, dependency updates, reconciliation procedure and secure incident response steps. Do not automate destructive cleanup of business records.

## 23. Testing and verification strategy (mandatory)

Create automated tests as features are built. Use separate test config/database. Never execute destructive tests against production. Favor meaningful business invariants and end-to-end verification over arbitrary coverage percentages or only superficial mocks.

### 23.1 Flutter tests

- Pure Dart unit tests: money/quantity/date formatting and exact calculation preview, validation, DTO parsing for IDs/nullable Notes and error codes, repository behavior, state transition and stale-result handling.
- Cubit/BLoC tests with injected repositories: login/expiry, loading/success/empty/error, search/filter reset, Give/Take/Exchange input and submission, validation, idempotent retry, conflict refresh and permission gating.
- Widget tests: accessible form labels, party selection/search/IDs, quantity controls including keyboard and boundary values, cylinder cards, Notes, fee summary, confirmation, disabled repeated save, success reference, user-friendly errors and responsive layouts. Verify no critical render overflows and keyboard focus.
- Integration/end-to-end tests through actual running PHP API + test MySQL database (not mocked backend) for core workflows, authorized/unauthorized navigation, reload persistence and exports.
- Run `dart format`/format check, `flutter analyze`, `flutter test`, relevant integration tests and `flutter build web --release`.

### 23.2 PHP and MySQL tests

- PHPUnit unit tests: domain validation, integer/decimal money calculations and overflow, request/movement state machine, reference IDs, role checks, price snapshots, financial allocation, invoice eligibility, reversal dependency behavior, date-range balances and report totals.
- Integration tests against real compatible MySQL/InnoDB: migrations, constraints, repository queries, seeded reconciliation, each posting workflow, transaction rollback, idempotency and actual concurrency using multiple connections, reference ID uniqueness, exact allocation and invoice uniqueness under simultaneous requests.
- HTTP API tests: login/logout/session rotation/expiry, CSRF, secure permission enforcement on every relevant route, allowed and denied object access, input types/malformed payload/ranges, request body/notes length, page/sort/filter validation, not-found handling, sanitized errors, export restrictions and concurrency conflicts.
- Tests for historical edits/deactivation, inactive entity settlement, audit, invoice snapshots, Unicode Notes, opening and closing balances, duplicate prevention, safe cancellation and correction. Security tests for reasonable injection/XSS/overposting/CSRF/stale-auth cases.
- Run PHPUnit, PHP syntax checks, Composer validation, formatting/PSR-12 and static analysis (e.g. PHPStan at a practical configured level) where available. Check no secrets in tracked files. Fix rather than suppress genuine failures.

### 23.3 Mandatory acceptance matrix

Implement the deterministic fixture in Section 6.5 and the following acceptance cases. Track each as PASS / FAIL / NOT RUN with actual evidence, commands and test names in an implementation verification document.

| ID | Scenario / expected result |
|---|---|
| A01 | Fresh install/migration initializes blank MySQL correctly; secure bootstrap creates first admin; no demo data by default. |
| A02 | Admin and Data Entry login/logout/password lifecycle work; disabled user denied; last admin protected. |
| A03 | Data Entry sees simple home, can Give/Take/Exchange and necessary stock/history, cannot access admin routes/endpoints or private fields even via direct URL or request manipulation. |
| A04 | Admin creates/edits/deactivates suppliers, parties, cylinder types and users with IDs/Notes; history preserved. |
| A05 | Opening physical counts across states/parties/suppliers reconcile; separate opening financial balances do not create duplicate sales/purchases. |
| A06 | New supplier request creates no physical stock/payable; partial receipts increase inventory only by actual new acquisition; pending correctly decreases. |
| A07 | Cancel unfulfilled remainder without deleting prior receipts or hiding physical custody; prevent invalid late/over receipt. |
| A08 | Dispatch empties decreases agency empty and increases specific supplier custody; refill receipt decrements custody and increases filled without increasing total. |
| A09 | Give filled cylinders decreases stock, increases party obligation and creates correct sale; Take empties reduces obligation, adds empty stock, no money change. |
| A10 | Exchange with unequal quantity and differing types handles both movements and sale atomically. |
| A11 | Reject quantities of zero/negative/fractional/overflow, insufficient stock, excess party/type return or supplier custody, incorrect entity/type, duplicate/aggregated item checks. No state change. |
| A12 | Actual price snapshots persist despite change of cylinder defaults/party or agency details. Rate conflict at confirm handled clearly. |
| A13 | Party/supplier partial and full payment allocated correctly; overpayment rejected in initial policy; wrong counterparty and duplicate allocation rejected. |
| A14 | Cylinder quantities and money obligations remain independent; opening, as-of, date-range and closing balance reconcile. |
| A15 | One/multiple/all party reports, multiple filters and supplier reports return matching results/totals; search by reference, name, phone works. |
| A16 | PDF/print/XLSX match full filtered preview, open/render successfully, currency/IDs/dates/Notes visibility correct, no formula injection or clipped PDF. |
| A17 | Invoice generated for one party only, eligible whole sales only, no extra receivable; historical invoice snapshot stable; customer-facing Notes only. |
| A18 | Concurrent duplicate invoice attempts blocked; cancellation preserves number/history and safe replacement eligibility. |
| A19 | Same idempotency key + payload replays same committed result; changed payload rejected; double click/network timeout/retry produces one transaction across movement/finance. |
| A20 | Two simultaneous users cannot issue more cylinders than available; equivalent tests for party return, supplier receipts, payments and invoice eligibility. |
| A21 | Injected mid-transaction failure rolls back stock, ledger, party/supplier balances, sales/purchases/payments and idempotency success state as applicable. |
| A22 | Authorized correction/reversal preserves original record, validates dependencies, cannot reverse twice, cannot produce negative balances; unauthorized role rejected. |
| A23 | Every application model has unique stable reference ID and Notes; visible IDs on relevant list/detail/report/transaction UI; Unicode multiline Notes persist and do not execute scripts. |
| A24 | Role-specific search/filter/pagination, no-data, no-results, active/inactive state, browser refresh/deep links and access-denied handling work. |
| A25 | All critical screens/flows usable at mobile/tablet/desktop sizes, with text scaling, touch targets, focus/navigation and correct Hugeicons. |
| A26 | Slow/offline/failing network gives honest status, keeps entered data for safe recovery and does not duplicate transactions. |
| A27 | Stock reconciliation detects mismatch safely; financial balances reconcile with allocations/charges; no untracked stock loss or double counting in test dataset. |
| A28 | Production build works with actual backend, data persists after refresh/restart, routes work and no raw errors/secrets are exposed. |
| A29 | Backup/restore tested with non-production data, restored stock/financial/report values match source. |
| A30 | No unresolved critical security, inventory, financial, permission, export or accessibility-blocking defects; unverified requirements clearly reported. |

### 23.4 Real browser verification

When browser automation/inspection is available, run the real Flutter Web application against the real test backend, not just a screenshot or widget test. Inspect:
- Admin and Data Entry login and navigation.
- Complete Give, Take, Exchange, supplier receipt, payment, report and invoice workflows.
- Real network responses and persistence after refresh.
- Viewports specified above; fonts, spacing, touch, keyboard focus, text wrapping and errors.
- PDF/Excel actual outputs; print preview.
- Browser console and network errors, dead actions, routing, missing assets and UX regressions.
- Take screenshots of completed screens where practical for documentation. Never include real sensitive records in examples.
Fix discrepancies and rerun affected tests. If live browser/testing dependencies are unavailable, document exactly what remains unverified; do not claim visual/end-to-end verification based on source inspection.

## 24. Repository, CI, documentation and progress tracking

One maintainable repository:
```text
gas-cylinder-management/
  frontend/
  backend/
  docs/
  scripts/
  .github/workflows/
  .gitignore
  README.md
```

- Inspect existing files and repository instructions first. Do not overwrite working code or user changes. Store this master specification in docs (do not invent multiple conflicting specs). Create a persistent implementation checklist/status with section references and acceptance IDs. Update it after every substantial milestone with files, commands, results, known issues and next action.
- Include lockfiles for reproducibility, environment examples, server routing examples, local startup/migration/seed/test/build/deployment scripts where justified. Do not track secrets, local databases, backups, logs, build caches or production credentials.
- Configure CI using GitHub Actions or equivalent, ideally Flutter formatting/analyze/tests/build and PHP Composer syntax/style/unit/integration with ephemeral MySQL service. No production secrets. Ensure separate test database and deterministic fixtures. If CI cannot run in environment, still validate local equivalent and document.
- Meaningful Git commits if workspace permits. Do not push/publish remotely unless authorized.
- Maintain concise documentation that matches actual implementation:
  - README: purpose, requirements, local quickstart, architecture overview, test/build commands, links.
  - docs/REQUIREMENTS.md (this specification or reference to its preserved file).
  - docs/ARCHITECTURE.md, docs/DECISIONS.md (trade-offs, assumptions, extensibility).
  - docs/DATABASE.md, docs/ER_DIAGRAM.md (Mermaid), docs/BUSINESS_RULES.md (invariants, states, financial signs, corrections, example).
  - docs/API.md + docs/openapi.yaml.
  - docs/UI_UX_GUIDELINES.md (role routes, design tokens, accessibility, screenshots where practical).
  - docs/SECURITY.md (threat model, permissions, secret/setup rules).
  - docs/TESTING.md and docs/VERIFICATION.md (actual results, acceptance matrix).
  - docs/DEPLOYMENT.md, docs/BACKUP_RESTORE.md.
  - docs/USER_GUIDE.md (short illustrated/simple step-by-step for daily data entry), docs/ADMIN_GUIDE.md, docs/DEVELOPMENT_GUIDE.md.
  - docs/IMPLEMENTATION_STATUS.md and docs/KNOWN_LIMITATIONS.md.
- Keep user guide understandable to a non-technical person without using internal engineering jargon. Document all assumptions and pre-live checks, especially tax/ownership/deposit rules, opening balances and hosting/security/backup limitations.

## 25. Future extensibility — prepare, don't overbuild

The initial release must not block sensible future functionality. Use feature boundaries, configurable master data, versioned contracts, permissions, explicit business services, migration discipline and tests.

Potential additions:
- Additional languages (Gujarati, Hindi, others), translations and localized document templates.
- Additional roles/permissions, party-specific pricing, payment methods.
- Warehouse/branch inventory and transfers, multi-agency/tenant isolation.
- Per-cylinder serial/QR/barcode tracking, different ownership/deposit/rental models.
- GST/tax configuration and compliant statutory invoice/credit workflows once actual requirements confirmed.
- More supplier/party workflows, customer/supplier portals.
- Notifications (SMS/WhatsApp/email), digital receipts and payment gateway.
- Offline-first sync with conflict/duplicate protection, native Android/iOS apps sharing code where practical.
- More reports, cost/accounting integration, analytics and import/migration tooling.

Do not implement unused feature screens, fake buttons, speculative multi-tenant logic, elaborate generic engines or full offline sync just to claim extensibility. Future multi-tenancy requires actual isolation design/testing; it is not already supported because an agency ID exists. Keep the system focused on one agency today, with clean extension points documented.

## 26. Execution protocol — complete the product in one session if possible

Start now. Work through the following sequence without stopping between phases unless a genuine blocker prevents progress. Prefer vertical working slices and continuously integrate/test; use the sequence as a guide, not an excuse to delay all testing.

1. **Inspect and initialize:** workspace, existing code/instructions, installed SDK/PHP/Composer/MySQL/browser/tools, versions and limits. Establish repository/layout, environments, requirements copy, implementation and verification checklist; note assumptions and decisions.
2. **Design business foundations:** schema/ERD, state transitions, balance and money invariants, route/OpenAPI contracts, role matrix, responsive UI/navigation plan, tests/fixtures. Implement migrations, seeders and safe admin bootstrap. Do not spend the entire session on planning.
3. **Build secure backend core:** routing, PDO, config, authentication/sessions, authorization, validations, response/errors, identifiers/notes/audit, atomic transaction and idempotency mechanisms. Prove with real test DB.
4. **Implement inventory vertical slice:** party/supplier/cylinder masters, opening stock, request/dispatch/receive, movement ledger/custody, Give/Take/Exchange, reconciliation. Connect real APIs and minimal usable Flutter screens early; exercise end-to-end.
5. **Build complete design system and UI:** English localization, Hugeicons mapping, Material theme, adaptive layouts, routing/role guards, centralized networking/error/state, all simple forms/list/detail/track dashboards. Implement full navigation/screen matrix.
6. **Implement finance and administrative features:** purchases/sales/payment obligations, payments/allocations/adjustments, opening accounts, reports with multi-party filters, single-party invoice issuance and PDF/Excel/printing, settings/users/audit, dependency-safe corrections. Connect and verify real records.
7. **Integrate and harden:** run all workflows, test concurrency/rollback/idempotency, fix bugs and inconsistent totals; test real browser/mobile/tablet/desktop; verify permission and security controls, Notes/IDs, builds, output documents and data persistence. Remove mocks from production paths.
8. **Prepare distribution:** production release build, protected deployment configuration, PWA, CI, backups/restore and operational guides. Verify hosting compatibility if actually evaluating a host. Do not claim successful remote deployment without real evidence/authorization.
9. **Independent final audit:** switch perspective to architect/QA/security/UX reviewer. Compare actual code, schema, APIs, UI, business invariants and results against this entire file and all acceptance IDs. Find placeholders, broken actions, incorrect stock/financial values, unsafe data handling, poor usability or incomplete requirements. Fix safely, rerun affected tests and full critical checks; update status.
10. **Deliver:** report actual results and remaining blockers/assumptions, exact setup/deployment/test commands, build/location details, verified features and unresolved issues.

If execution is interrupted or time/context/tool limits occur, retain:
- Implemented and partially implemented items with file references.
- Unimplemented and unverified acceptance criteria.
- Actual last commands and results.
- Required environment setup or access blockers.
- Next concrete action to continue.
On continuation, inspect this checklist, current repository and test status, and resume instead of recreating/restarting working functionality. Continue independently until all requirements pass or genuine external limitations are documented.

## 27. Definition of Done and final handover

Completion requires all of the following, not simply a green frontend build:

**Functional:** actual secure login and two roles; all authorized master-data CRUD/deactivation; opening balances; accurate stock and custody; supplier requests, dispatches, partial receipts/new vs refill; Give, Take, Exchange; correct linked purchases/sales, payments and outstanding accounts; tracking; admin corrections; audit and reconciliation; multi-party reports, single-party invoices, real filtered PDF/XLSX/print; IDs and Notes across relevant models and UI.

**Data and integration:** real Flutter ↔ PHP ↔ MySQL connection, durable persistence after reload/restart; no production fake data; accurate independent inventory/financial ledgers; no negative quantities, duplicate posts or invoice charges; exact currency; snapshots, allocations and corrections consistent; concurrency, rollback and idempotency verified; all meaningful constraints and server-side permissions implemented.

**UX:** data entry is exceptionally clear, quick and beginner-friendly; only relevant information shown; English with localization-ready resources; Hugeicons consistently used; responsive desktop/tablet/mobile; no critical overflow, unreadable controls, broken actions or technical error text; accessible labels and keyboard/touch behavior; success only after commit; recoverable failures preserve input.

**Engineering:** modular maintainable Flutter/Core PHP, documented schema/contracts and decisions, tests for business critical paths; lint/static analysis and release builds run; dependency versions and licenses checked; no critical security or correctness defects; no unapproved framework substitutions, unnecessary paid dependencies or unfinished placeholders.

**Operations:** reproducible local environment, migration/init scripts, secure production configuration, appropriate PWA/deployment layout, backup and tested restore if environment permits, known host limitations and deployment/rollback runbook. Actual real-world use is gated on verifying agency-specific ownership/deposit/tax/accounting assumptions, accurate opening balances, security, hosting and recovery suitability.

Provide a final handover with:
1. Paths to complete repository and key files/documentation.
2. Feature summary by role and workflow (implemented, partial, unimplemented).
3. Database schema/migration summary and invariant/cost/payment decisions.
4. API and architecture summary.
5. Exact local setup/run commands and development-only login/reset steps.
6. Production bootstrap, deployment, release build and backup/restore instructions.
7. Actual executed test/build/analyze results and acceptance matrix with PASS/FAIL/NOT RUN.
8. Screenshots or browser verification evidence if available, PDF/XLSX samples with fictitious data if useful.
9. Security controls, hosting assessment, business assumptions and decisions requiring confirmation.
10. Remaining defects, blocked or untested requirements, and honest production-readiness assessment.

Do not hide gaps. Do not claim that tests ran, builds succeeded, documents rendered, browser verification passed, a host is free/compatible or deployment completed unless verified. Do not declare “100% production-ready” if critical requirements, tests, business assumptions or operational readiness remain unresolved.

**Final instruction:** Build and verify the entire actual application now, with no Laravel, no fake runtime data, no incomplete screens, and no shortcuts that compromise records. Treat the initial product as the real final product. Keep every daily action simple enough for the least technical user, and keep the code organized enough for another engineer to extend safely years later.
