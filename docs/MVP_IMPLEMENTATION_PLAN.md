# MVP Implementation Plan — Gas Cylinder Agency Management System

## 1. Understanding of the Original Project & Business Requirements

The master specification ([GAS_CYLINDER_AGENCY_MASTER_PROMPT 6.11.07 PM.md](file:///Users/dharam/Documents/project/GAS_CYLINDER_AGENCY_MASTER_PROMPT%206.11.07%E2%80%AFPM.md)) defines a full production **Gas Cylinder Agency Management System** (Flutter Web + Core PHP + MySQL) for daily operations of a single-location LPG/gas cylinder agency.

### Core Business Concept
The agency circulates physical gas cylinders by **type/size** (quantity-based, not per-cylinder serial/QR tracking):
- Acquires **new physical cylinders** or sends empty cylinders to **Suppliers** for **refilling** (tracked separately so refills never inflate total physical inventory).
- Issues filled cylinders (**Give**) to **Parties (Customers)** as a gas/refill sale while retaining an expected return obligation for the physical vessel.
- Receives empty cylinders back (**Take**) from Parties without altering money balances.
- Supports atomic **Exchange** (receiving empties and giving filled in one operation, even with different sizes or quantities).
- Tracks **physical custody**, **pending supplier orders**, and **financial balances** as three separate, non-overlapping concepts.

### Key Domain Invariants (Preserved in the MVP)
1. **Physical Stock Conservation**:
   $$\text{Total Tracked} = \text{Agency Filled} + \text{Agency Empty} + \text{With Suppliers} + \text{With Parties}$$
   Only acquisitions or initial opening stock change `Total Tracked`; refills, gives, takes, and exchanges only move cylinders between locations/custodians.
2. **Money ≠ Cylinder Custody**: Returning an empty cylinder does not reverse a sale or refund money; recording a payment does not return a cylinder.
3. **Request ≠ Custody ≠ Payable**: Creating a supplier request is a plan only. Physical stock and payables change only on actual **dispatch** (for refills) and **receipt** (new or refilled).
4. **No Negative Stock or Custody**: Cannot give more filled cylinders than available, take back more than a party holds, or receive more refilled cylinders than a supplier holds.
5. **Immutable Historical Facts & Price Snapshots**: Changing a cylinder type's default price never alters past sales/purchases. Posted transactions are reversed via compensating entries with a reason rather than silently edited or deleted.
6. **Human-Readable Reference IDs & Optional Notes**: Every entity carries a stable, prefixed `reference_id` (e.g., `PTY-000001`, `TXN-000001`, `REQ-000001`) and an optional `notes` field.
7. **Two Roles**: **Admin** (full operational + supplier + finance + master data access) and **Data Entry Person** (simple action-first home for Give, Take, Exchange, Stock, and operational history only).
8. **Exact Money**: Integer **paise** (`int`, e.g., `₹1,800.00` = `180000`) — no binary floating-point arithmetic.
9. **UX Philosophy**: *"Simple on the outside, accurate and reliable on the inside"* — built for users with minimal computer/English experience (clear directions like *"Give to Party"*, *"Take Empty from Party"*, large touch targets, minimal typing, Material 3, English with `l10n`/ARB readiness, INR formatting).

### Environment Verified
- Workspace: `/Users/dharam/Documents/project` (currently contains only the master specification file).
- SDK: **Flutter 3.50.0 (stable)** / **Dart 3.14.0** installed and ready.

---

## 2. Reduced MVP Scope

> [!IMPORTANT]
> **Strategic Goal**: Deliver a **small, standalone, fully working Flutter MVP** (no real backend) that convincingly demonstrates the **entire end-to-end business lifecycle** with real local persistence, clean architecture, and realistic sample data—while keeping the codebase concise and ready to plug into the future Core PHP + MySQL backend.

### Guiding Scope Decisions
- **Demo/Distribution Target**: Standalone **Flutter Web (PWA-ready)** as the primary target (matches the master spec and is easiest to share and demonstrate via a link or local build), with code kept platform-agnostic so Android/macOS builds also work cleanly.
- **Persistence Trade-off**: Normalized JSON collections in **`shared_preferences`** behind repository interfaces (with an in-memory write-through cache and schema version). No SQLite/WASM/native-FFI friction on Flutter 3.50 Web, zero build-runner bloat, instant startup, and automatic "Reset Demo Data" support.
- **No Fake Backend Complexity**: Authentication is a clean **role-based demo switcher/login** (Admin & Data Entry Person accounts with seeded profiles) rather than fake JWT/CSRF/session cryptography—clearly labeled as demo mode.

---

## 3. Essential Features to Include

| Category | Included MVP Features |
|---|---|
| **Auth & Roles** | Simple demo login with 2 pre-seeded accounts (**Admin** & **Data Entry Person**), logout, route guards, role-filtered UI and data visibility. |
| **Dashboards** | **Admin Dashboard** (Filled, Empty, With Suppliers, With Parties, Awaiting Delivery *[separate]*, Total Tracked, Receivable, Payable + quick actions). **Data Entry Home** (3 large primary buttons: Give, Take, Exchange + Parties, Stock, History). |
| **Master Data** | **Parties (Customers)**, **Suppliers**, **Cylinder Types** (e.g., 5 KG, 14.2 KG, 19 KG, 47.5 KG) — list, search, add, edit, deactivate/reactivate, detail view, `reference_id`, optional `notes`. Duplicate warning on Party name/phone. |
| **Stock & Ledger** | Per-type stock overview (At Agency, With Suppliers, With Parties, Total Tracked), append-only movement ledger, per-party return pending, per-supplier custody, read-only invariant reconciliation check. |
| **Party Transactions** | **Give Cylinder**, **Take Empty**, **Exchange** (multi-line & mixed-size supported, atomic in-memory commit, review/confirm step, double-tap prevention, price snapshot, success screen with `reference_id` & updated balances). |
| **Supplier Workflow** | **Create Request** (New Acquisition or Refill), **Dispatch Empties** (to supplier for refill), **Receive Cylinders** (partial or full; New vs Refill clearly separated), **Close Remaining** with reason. |
| **Finance (Lightweight)** | Auto-generated **Sales** & **Purchases** histories (read-only). **Record Payment Received** (Party) & **Record Payment Made** (Supplier) with Cash/UPI/Bank Transfer/Other, oldest-first auto-allocation, and overpayment rejection. |
| **Tracking** | Dedicated tabs/views for **Awaiting Delivery**, **With Supplier (Physical)**, **Return Pending (Party)**, **Receivables**, **Payables**. |
| **History & Reversal** | Filterable transaction history & detail view. Admin-only **safe reversal** of eligible posted transactions (mandatory reason, compensating entry, dependency guard against double reversal or negative balance). |
| **Simple Summary & Bill** | On-screen **Summary Report** (Stock Summary, Party Balances, Period Sales/Purchases/Payments with date & party filter). Simple single-party **Non-Tax Bill/Receipt Preview & Issuance** from unbilled posted sales (immutable snapshot, separate customer-visible notes). |
| **Demo Controls** | Seeded realistic agency data loaded on first run (matching the master spec's 19 KG lifecycle feel + extra types/parties/suppliers), plus an Admin **Reset Demo Data** option. |

---

## 4. Features to Exclude or Postpone

| Excluded / Postponed Feature | Reason |
|---|---|
| Core PHP backend, MySQL, REST API, Docker, CI deployment pipelines | Explicitly out of scope for standalone local MVP. |
| Real security (password hashing, HttpOnly sessions, CSRF, rate limiting, secret rotation) | Meaningful only with a real backend server; fake client-side security gives false confidence. |
| Full 15-report suite & `.xlsx` / server-side PDF generation engines | High complexity, font/bundle overhead (`₹` rendering across platforms), low marginal demo value. Replaced with clean on-screen summary reports + printable bill preview. |
| Full invoice cancellation/reissue audit chains & statutory GST tax logic | Master spec itself defers GST/statutory invoices until real business tax rules are confirmed. |
| User CRUD, temporary password resets, first-run bootstrap wizard | Overkill for a 2-role standalone demo. |
| Opening Balance bulk migration wizard & damaged/unavailable/retirement sub-states | Adds UI branching and edge cases unnecessary to prove the core business lifecycle. Seeded opening balances cover the demo. |
| Concurrent multi-user locking, DB idempotency tables, dead-letter retries | Server-side concerns for Phase 2 (PHP + MySQL). In MVP, UI disables double-taps and commits atomically in memory. |
| Offline sync queue, multi-warehouse, serial/QR tracking, customer/supplier portals, SMS/WhatsApp, payment gateways | Explicitly excluded even from v1 of the master spec. |
| Multiple languages (Gujarati/Hindi) | English only in MVP; `app_en.arb` keeps the app localization-ready. |
| Automated backup/restore shell scripts | Replaced with a simple JSON demo reset (optional JSON export/import noted as a minor future enhancement). |

---

## 5. Core Business Workflows

```mermaid
flowchart LR
    subgraph SupplierFlow["Supplier Workflow (Admin)"]
        REQ["Create Request\n(No stock/money effect)"]
        DISP["Dispatch Empties\n(Agency Empty ↓, Supplier Custody ↑)"]
        RECV_NEW["Receive New\n(Filled ↑, Total ↑, Purchase ↑)"]
        RECV_REF["Receive Refilled\n(Supplier Custody ↓, Filled ↑, Purchase ↑)"]
        REQ -->|"New"| RECV_NEW
        REQ -->|"Refill"| DISP --> RECV_REF
    end

    subgraph PartyFlow["Party Workflow (Admin & Data Entry)"]
        GIVE["Give Filled\n(Filled ↓, Party Custody ↑, Sale ↑)"]
        TAKE["Take Empty\n(Party Custody ↓, Empty ↑)"]
        EXCH["Exchange\n(Atomic Give + Take + Sale)"]
    end

    subgraph FinanceFlow["Finance Workflow (Admin)"]
        PAY_IN["Payment Received\n(Receivable ↓, Auto-Allocate)"]
        PAY_OUT["Payment Made\n(Payable ↓, Auto-Allocate)"]
        BILL["Issue Non-Tax Bill\n(Single Party, Unbilled Sales)"]
    end

    RECV_NEW --> GIVE
    RECV_REF --> GIVE
    TAKE --> DISP
    GIVE --> PAY_IN
    GIVE --> BILL
    RECV_NEW --> PAY_OUT
    RECV_REF --> PAY_OUT
```

### Key Workflow Details
1. **Give Cylinder (3 steps)**: Select Party → Pick Cylinder Type(s) & Qty (`+`/`−` or numeric) + optional Notes → Review (party, sizes, live stock, snapshot rate, total, new pending balance) → Confirm → Success with `TXN-xxxxxx`.
2. **Take Empty (3 steps)**: Select Party → Shows only sizes currently held by that party (hard-capped at pending qty) + optional Notes → Review → Confirm → Success (no money change).
3. **Exchange (3 steps)**: Select Party → Separate **"Empty Received"** and **"Filled Given"** sections (requires ≥1 of each; different sizes/qtys allowed) → Review net cylinder change + gas total → Confirm atomically.
4. **Supplier Request → Dispatch → Receipt**:
   - Create Request (Pending, e.g., 5 × 19 KG New or Refill).
   - Partial receipts update `receivedQty` and transition status: `pending` → `partiallyReceived` → `completed` (or `closedPartial` / `cancelled` with reason).
   - Refill receipts validate against **actual physical supplier custody** for that supplier & cylinder type.
5. **Payments & Allocation**:
   - Enter amount (validated `> 0` and `<= total outstanding`), method (`Cash`, `UPI`, `Bank Transfer`, `Other`), optional external ref & Notes.
   - Automatically allocates **oldest eligible charge first** (Sales for Party; Purchases for Supplier). Displays allocation preview before confirming.
6. **Non-Tax Bill Issuance**:
   - Select one Party → pick unbilled posted sales → preview immutable snapshot (agency header, party info, sale lines, allocated paid/due summary, separate customer-visible Notes) → Issue `INV-xxxxxx`. Does **not** create a new receivable.

---

## 6. Required Screens & Navigation Flow

Responsive layout using `go_router` + `ShellRoute`:
- **Mobile (`< 600px`)**: Simple bottom navigation / action-first home + stack screens.
- **Tablet (`600–1023px`)**: Adaptive `NavigationRail` + bounded content width.
- **Desktop (`1024px+`)**: Grouped sidebar navigation + wide table/card workspace.

| Route | Screen | Role | Purpose |
|---|---|---|---|
| `/login` | Demo Login | Public | Pick Admin or Data Entry Person demo profile (one tap to enter). |
| `/home` | Data Entry Home | Data Entry | Large Give / Take / Exchange actions + Parties, Stock, History shortcuts. |
| `/dashboard` | Admin Dashboard | Admin | Stock KPIs (physical vs awaiting separate), money KPIs, quick actions, recent activity. |
| `/transactions/give` | Give Cylinder | Both | 3-step flow with review & success state. |
| `/transactions/take` | Take Empty | Both | 3-step flow showing party pending balances. |
| `/transactions/exchange` | Exchange Cylinder | Both | Atomic dual-section flow. |
| `/transactions` | Transaction History | Both | Filter by type/party/date/search; Data Entry sees operational fields only. |
| `/transactions/:id` | Transaction Detail | Both | Line items, refs, Notes, movement summary; Admin gets **Reverse**. |
| `/parties` | Parties List | Both | Search by name/phone/ID; Admin can Add. |
| `/parties/:id` | Party Detail | Both | Custody per size, recent history, Notes; Admin also sees receivable, payments, bills, Edit/Deactivate. |
| `/stock` | Stock Overview | Both | Per-type breakdown (Filled, Empty, With Supplier, With Party, Total). Admin gets Reconciliation check & Movement Ledger. |
| `/suppliers` | Suppliers List & Detail | Admin | CRUD, custody per size, requests, purchases, payable balance. |
| `/supplier-requests` | Requests List & Create | Admin | Filter by status; Create New/Refill request. |
| `/supplier-requests/:id` | Request Detail | Admin | Progress bars, Dispatch Empties, Receive New/Refill, Close Remaining. |
| `/finance` | Finance & Payments | Admin | Tabs: Receivables, Payables, Sales, Purchases, Payments + Record Payment sheet/screen. |
| `/tracking` | Tracking Overview | Admin | Tabs: Awaiting Delivery, With Suppliers, Return Pending. |
| `/reports` | Summary Reports | Admin | On-screen Stock Summary, Party Balances, Period Summary (date/party filters). |
| `/bills` | Non-Tax Bills | Admin | List, Generate (single party, unbilled sales), immutable Preview/Print view. |
| `/cylinder-types` | Cylinder Types | Admin | List, Add/Edit prices & KG size, Deactivate/Reactivate. |
| `/settings` | Demo Settings | Admin | Agency profile (used on bills), Demo Role info, **Reset Demo Data**. |

> **Route Guarding**: Data Entry attempting to open an Admin-only route (e.g. `/finance`, `/suppliers`, `/reports`) is cleanly redirected to `/home` with an access message.

---

## 7. Data Models & Relationships

All models are immutable Dart classes with `fromJson` / `toJson`, `id` (internal), `referenceId` (immutable prefixed code), `notes` (nullable `String`), `createdAt`, and `updatedAt`.

```mermaid
erDiagram
    AGENCY_SETTINGS ||--o{ APP_USER : configures
    PARTY ||--o{ CYLINDER_TRANSACTION : participates_in
    PARTY ||--o{ SALE : billed_to
    PARTY ||--o{ PAYMENT : pays
    PARTY ||--o{ INVOICE : receives
    SUPPLIER ||--o{ SUPPLIER_REQUEST : receives
    SUPPLIER ||--o{ CYLINDER_TRANSACTION : dispatches_or_receives
    SUPPLIER ||--o{ PURCHASE : charges
    SUPPLIER ||--o{ PAYMENT : paid_to
    CYLINDER_TYPE ||--o{ STOCK_MOVEMENT : tracks
    CYLINDER_TYPE ||--o{ CYLINDER_TRANSACTION_ITEM : specifies
    SUPPLIER_REQUEST ||--o{ SUPPLIER_REQUEST_ITEM : contains
    CYLINDER_TRANSACTION ||--o{ CYLINDER_TRANSACTION_ITEM : contains
    CYLINDER_TRANSACTION ||--o{ STOCK_MOVEMENT : emits
    CYLINDER_TRANSACTION ||--o| SALE : creates
    CYLINDER_TRANSACTION ||--o| PURCHASE : creates
    SALE ||--o{ PAYMENT_ALLOCATION : settled_by
    PURCHASE ||--o{ PAYMENT_ALLOCATION : settled_by
    PAYMENT ||--o{ PAYMENT_ALLOCATION : splits_into
    INVOICE ||--o{ INVOICE_SALE_LINK : references
    SALE ||--o| INVOICE_SALE_LINK : billed_once
```

### Key Entity Summary
- **`AppUser`**: `id`, `referenceId` (`USR-`), `displayName`, `username`, `role` (`admin` | `dataEntry`), `isActive`, `notes`.
- **`AgencySettings`**: `agencyName`, `address`, `phone`, `billFooter`, `currency` (`INR`), `notes`.
- **`CylinderType`**: `id`, `referenceId` (`CYL-`), `name` (e.g. `19 KG Commercial`), `sizeKg` (`double`, display only), `defaultPurchasePaise`, `defaultRefillPaise`, `defaultSalePaise`, `isActive`, `notes`.
- **`Party`**: `id`, `referenceId` (`PTY-`), `name`, `phone`, `address`, `isActive`, `notes`.
- **`Supplier`**: `id`, `referenceId` (`SUP-`), `name`, `phone`, `contactPerson`, `address`, `isActive`, `notes`.
- **`SupplierRequest` & `SupplierRequestItem`**: `id`, `referenceId` (`REQ-`/`RQI-`), `supplierId`, `purpose` (`newPurchase` | `refill`), `status` (`pending` | `partiallyReceived` | `completed` | `closedPartial` | `cancelled`), `businessDate`, `expectedDate`, `closeReason`, `notes`, items (`cylinderTypeId`, `requestedQty`, `dispatchedQty`, `receivedQty`, `closedQty`, `expectedRatePaise`).
- **`CylinderTransaction` & `CylinderTransactionItem`**: `id`, `referenceId` (`TXN-`/`TXI-`), `type` (`give` | `take` | `exchange` | `supplierDispatch` | `supplierReceiveNew` | `supplierReceiveRefill` | `opening` | `reversal`), `partyId?`, `supplierId?`, `supplierRequestId?`, `reversesTransactionId?`, `reason?`, `businessDate`, `totalAmountPaise`, `createdByUserId`, `notes`, items (`direction`: `in`/`out`, `cylinderTypeId`, `quantity`, `unitPricePaise`, `lineAmountPaise`).
- **`StockMovement` (Append-Only Ledger)**: `id`, `referenceId` (`MOV-`), `transactionId`, `cylinderTypeId`, `quantity`, `fromBucket`, `toBucket`, `partyId?`, `supplierId?`, `occurredAt`, `notes`.
  - Buckets: `external`, `agencyFilled`, `agencyEmpty`, `supplierCustody`, `partyCustody`.
  - **All stock balances** (agency filled/empty, party custody, supplier custody) are **derived purely from `StockMovement`** by a single domain helper (`StockCalculator`), making drift impossible and reconciliation trivial!
- **`Sale` / `Purchase`**: `id`, `referenceId` (`SAL-`/`PUR-`), `transactionId`, `counterpartyId`, `purpose?` (`newPurchase`/`refill`), `businessDate`, `totalAmountPaise`, `status` (`posted` | `reversed`), `notes`.
- **`Payment` & `PaymentAllocation`**: `id`, `referenceId` (`PAY-`), `direction` (`received` | `made`), `counterpartyId`, `method` (`cash` | `upi` | `bankTransfer` | `other`), `externalRef?`, `businessDate`, `amountPaise`, `status` (`posted` | `reversed`), `notes`, allocations (`targetType`: `sale`/`purchase`, `targetId`, `allocatedPaise`).
- **`Invoice` (Non-Tax Bill Snapshot)**: `id`, `referenceId` (`INV-`), `partyId`, `issueDate`, `agencySnapshot`, `partySnapshot`, `lineSnapshots`, `totalAmountPaise`, `saleIds`, `customerNotes`, `internalNotes`.

---

## 8. Local Data Persistence Strategy

### Approach: Versioned JSON Collections via `shared_preferences`
1. **`LocalDatabase` (in-memory store + persistence)**:
   - On app startup, loads a single JSON document keyed `gca_mvp_db_v1` (with `schemaVersion: 1` and `sequenceCounters` map for concurrency-safe prefix IDs like `TXN-000001`).
   - If empty, automatically executes **`DemoDataSeeder`** to populate realistic sample records (2 users, 4 cylinder types, 2 suppliers, 6 parties, opening stock, 2 active/partial supplier requests, sample Give/Take/Exchange/Payment history).
2. **Atomic Mutations (All-or-Nothing)**:
   - Before executing any multi-entity posting (e.g., Exchange = Transaction + Movements + Sale), `LocalDatabase.runAtomic(...)` creates a deep copy of the current state snapshot, runs validation + writes against the copy, and only commits + persists to `shared_preferences` if **every** rule succeeds. On any error, state remains completely unchanged.
3. **Reset Demo Data**:
   - One tap in Settings clears `gca_mvp_db_v1` and re-runs `DemoDataSeeder`.
4. **Honest Limitations**:
   - `shared_preferences` on Web uses `localStorage` (~5 MB quota, single-origin, single-device). Totally ample for MVP demo datasets (hundreds–thousands of transactions), but not meant for multi-user production concurrency or sensitive financial storage.

---

## 9. Project Architecture & Folder Structure

Clean, pragmatic **feature-first modular architecture** with strict separation between **Presentation → Domain (Repositories/Models/Rules) → Data (Local Data Sources)**. Zero overengineering—no redundant UseCase wrapper classes for simple CRUD.

```text
gas_cylinder_mvp/
├── lib/
│   ├── main.dart
│   ├── app/
│   │   ├── app.dart                  # MaterialApp.router + l10n + Theme
│   │   ├── di.dart                   # get_it registration (swap point for API)
│   │   ├── router.dart               # go_router routes + role guards
│   │   └── theme/
│   │       ├── app_theme.dart        # Material 3 light theme & tokens
│   │       └── app_colors.dart       # Semantic colors (Give/Take/Pending/etc.)
│   ├── core/
│   │   ├── errors/app_exception.dart # Typed domain errors
│   │   ├── utils/
│   │   │   ├── money_utils.dart      # Exact paise math + INR formatting
│   │   │   ├── date_utils.dart       # Display date formatting (e.g. 27 Dec 2026)
│   │   │   └── reference_id.dart     # Prefixed sequence formatter
│   │   └── storage/
│   │       ├── local_database.dart   # Versioned JSON store + atomic runner
│   │       └── demo_data_seeder.dart # Realistic deterministic sample data
│   ├── shared/
│   │   └── widgets/                  # AppButton, AppMoneyText, AppStatusBadge,
│   │                                 # AppQtySelector, AppNotesField, AppEmptyState,
│   │                                 # AppConfirmDialog, AppResponsiveShell, etc.
│   ├── l10n/
│   │   └── app_en.arb                # All user-facing English strings
│   └── features/
│       ├── auth/                     # domain/, data/, presentation/
│       ├── parties/                  # domain/, data/, presentation/
│       ├── suppliers/                # domain/, data/, presentation/
│       ├── cylinder_types/           # domain/, data/, presentation/
│       ├── stock/                    # StockCalculator + ledger + reconciliation
│       ├── supplier_requests/        # Requests, dispatch, partial/full receipt
│       ├── transactions/             # Give, Take, Exchange, history, reversal
│       ├── finance/                  # Sales, Purchases, Payments, auto-allocation
│       ├── bills/                    # Non-tax single-party bill snapshot & view
│       ├── reports/                  # On-screen summary reports + filters
│       ├── dashboard/                # Admin Dashboard & Data Entry Home
│       └── settings/                 # Agency profile + Reset Demo Data
├── test/
│   ├── domain/                       # Pure Dart invariant & lifecycle tests
│   └── widget/                       # Core workflow & role-guard widget tests
├── web/                              # PWA manifest, icons, index.html
├── l10n.yaml
├── pubspec.yaml
└── README.md
```

---

## 10. Technology Stack & Required Dependencies

Keeping dependencies **minimal, verified, free, and web-compatible** on Flutter 3.50.0 / Dart 3.14.0:

| Package | Purpose | Justification |
|---|---|---|
| `flutter_bloc` | State management (`Cubit`) | Matches master spec; simple, predictable immutable states. |
| `get_it` | Dependency injection | Clean single swap point between Local and Remote repositories. |
| `go_router` | Routing & role guards | Deep links, browser refresh, clean shell navigation. |
| `shared_preferences` | Local persistence | Zero native/WASM headaches on Flutter Web & mobile for MVP JSON store. |
| `hugeicons` | Icon system | Required by master spec (exact version & identifiers verified at install; Material Icons fallback documented if any symbol mismatch). |
| `equatable` | Value equality | Clean immutable states & models with zero code-gen boilerplate. |
| `intl` + `flutter_localizations` | INR/date formatting & ARB l10n | Official Flutter localization foundation. |
| `bloc_test` *(dev)* | Cubit unit tests | Standard BLoC/Cubit testing helper. |
| `flutter_lints` *(dev)* | Static analysis | Baseline Dart/Flutter code quality. |

**Deliberately omitted**: `dio`, `freezed`, `json_serializable`, `build_runner`, `drift`, `sqflite`, `pdf`, `excel` — none are needed for the MVP; keeping `pubspec.yaml` lean speeds up builds and reduces failure surface.

---

## 11. Future Backend Integration Strategy

When transitioning from this MVP to the **Core PHP + MySQL** backend described in the master specification:

```mermaid
flowchart LR
    UI["Flutter UI & Cubits\n(Unchanged)"] --> REPO["Abstract Repositories\n(Unchanged interfaces)"]
    REPO -.->|"MVP (Now)"| LOCAL["Local*Repository\n(LocalDatabase + JSON)"]
    REPO -.->|"Production (Later)"| REMOTE["Remote*Repository\n(Dio REST /api/v1)"]
    REMOTE --> PHP["Core PHP + MySQL\n(Authoritative server)"]
```

1. **Zero UI/Cubit Rewrites**: Screens and Cubits depend only on abstract repository interfaces (e.g., `PartyRepository`, `TransactionRepository`, `FinanceRepository`) returning domain models and throwing typed `AppException`s.
2. **One-File Composition Swap**: Update `lib/app/di.dart` to bind `Remote*Repository` implementations using `Dio` instead of `Local*Repository`.
3. **Matching Data Contracts**: All models already use integer paise (`*Paise`), ISO-8601 date strings, `referenceId`, nullable `notes`, and enum codes mirroring `/api/v1`.
4. **Domain Logic Ready to Mirror**: Invariants implemented in `StockCalculator` and `PaymentAllocator` map 1:1 to PHP backend services; in production, the PHP server becomes authoritative and Flutter uses those helpers only for instant UI preview.
5. **Auth Upgrade**: Replace the demo `AuthRepository` role switcher with real cookie/session login (`/api/v1/auth/login`) + CSRF handling—route guards and role checks stay intact.

---

## 12. UI/UX Design Strategy

- **Clean Light Theme (Material 3)**: Sober, high-contrast, professional palette—no flashy gradients, glassmorphism, or unnecessary charts.
- **Consistent Semantic Colors** (always paired with icon + short text label, never color alone):
  - **Green**: Give (outgoing filled) / Filled Stock / Success
  - **Blue**: Take (incoming empty) / Info
  - **Amber / Orange**: Pending / Return Due / Awaiting Delivery
  - **Neutral Gray**: Empty Stock / Inactive records
  - **Red**: Error / Validation / Reversal / Destructive
- **Typography & Touch Targets**:
  - Titles: 24–26 px | Body: 16 px | Key numbers: 28–32 px | Action buttons: ≥ 52–56 px tall | Min touch target: 48×48 px.
- **Action-First Simplicity**:
  - **Data Entry Home**: 3 unmistakable big cards (**Give Cylinder**, **Take Empty**, **Exchange**) + secondary links (Parties, Stock, History).
  - **Explicit Direction Text**: *"Give to Party"*, *"Take Empty from Party"*, *"Send Empty to Supplier"*, *"Receive from Supplier"*.
  - **Progressive Disclosure**: Notes collapsed as *"Notes (Optional)"*; single-item transactions effortless, *"+ Add another size"* button for multi-line.
  - **Single Confirmation Step**: Clear summary before posting, disabled button while saving, honest inline error messages in plain English.
- **Responsive Breakpoints**: `< 600` (mobile single-column + cards), `600–1023` (tablet rail + adaptive grid), `1024+` (desktop sidebar + readable data tables with bounded form width).

---

## 13. Phased Implementation Roadmap

| Phase | Deliverable | Exit Check |
|---|---|---|
| **Phase 1: Foundation** | Create standalone Flutter project, dependencies, `l10n`, theme/tokens, `core/` utilities (money, dates, reference IDs), `LocalDatabase` + `DemoDataSeeder`, shared widgets. | App boots, theme & seeded DB load cleanly, `flutter analyze` green. |
| **Phase 2: Auth, Shell & Master Data** | Demo Login + role guards, responsive shell, Parties CRUD, Suppliers CRUD, Cylinder Types CRUD, Stock Overview + `StockCalculator`. | Both roles navigate correctly; master records persist across reload. |
| **Phase 3: Core Cylinder Workflows** | Give, Take, Exchange (multi-line, atomic commit, price snapshot), Transaction History & Detail, Admin safe Reversal. | Master spec 19 KG lifecycle works end-to-end; negative stock blocked. |
| **Phase 4: Supplier Lifecycle** | Supplier Requests (New/Refill), Dispatch Empties, Receive New vs Refill (partial/full), Close Remaining. | Request pending, physical custody, and total tracked stay distinct. |
| **Phase 5: Finance, Tracking, Bills & Reports** | Sales & Purchases history, Payments & oldest-first auto-allocation, Tracking tabs, Summary Reports, Non-Tax Bill preview/issue, Settings + Reset Demo Data. | Money & cylinder balances remain independent; all screens populated & functional. |
| **Phase 6: Polish, Testing & Build** | Pure Dart invariant tests, widget tests, responsive/overflow check, `flutter analyze`, `flutter test`, `flutter build web --release`, concise `README.md`. | All acceptance criteria pass; deployable build ready. |

---

## 14. Testing & Validation Strategy

### Automated Tests
1. **Pure Dart Unit Tests (`test/domain/`)**:
   - Exact money arithmetic & INR grouping (`MoneyUtils`).
   - Deterministic **Section 6.5 acceptance fixture** (all 13 steps from the master spec: opening stock → request → partial receipts → give → take → exchange → dispatch → refill → payments → bill → negative-stock rejection → reconciliation).
   - Overpayment rejection, oldest-first allocation, reversal dependency guards.
   - `LocalDatabase` atomic rollback (failed mutation leaves prior state intact).
2. **Widget Tests (`test/widget/`)**:
   - Role guard redirects (Data Entry cannot open Admin routes).
   - Give / Take / Exchange validation and confirmation flow.
   - Empty / no-results states on list & search screens.

### Manual & Visual Verification
- Run `flutter analyze`, `dart format --output=none --set-exit-if-changed .`, `flutter test`, and `flutter build web --release`.
- Verify responsive layouts across mobile (`360–390 px`), tablet (`768 px`), and desktop (`1280–1440 px`) viewports—zero render overflows.
- Confirm persistence across browser refresh, and clean recovery via **Reset Demo Data**.

---

## 15. MVP Acceptance Criteria

The MVP is complete when every item below passes:
- [ ] Standalone Flutter project builds and runs cleanly with **zero backend required**.
- [ ] Realistic demo data loads automatically on first launch; **Reset Demo Data** restores it cleanly.
- [ ] All changes persist locally across page refreshes / app restarts.
- [ ] Both **Admin** and **Data Entry Person** demo roles work with strict route and visibility separation.
- [ ] Physical stock invariant holds across every operation: `Total Tracked = Agency Filled + Agency Empty + With Suppliers + With Parties`.
- [ ] **Give**, **Take**, **Exchange** (including mixed sizes/quantities), **Supplier Requests**, **Dispatch**, **Partial/Full New & Refill Receipts** all work end-to-end.
- [ ] Negative stock, excess party returns, excess refill receipts, and overpayments are rejected with clear plain-English messages and zero state mutation.
- [ ] **Money** and **cylinder custody** remain independent; **Sales/Purchases** snapshot rates at posting time.
- [ ] **Payments** allocate cleanly (oldest-first) and reconcile against Receivables/Payables.
- [ ] Single-party **Non-Tax Bill** issues from unbilled sales as an immutable snapshot without creating duplicate charges.
- [ ] Safe **Reversal** works for eligible transactions with a mandatory reason and prevents double reversal.
- [ ] Every entity displays its `reference_id` and supports optional `notes`.
- [ ] Zero dead buttons, placeholder screens, or unimplemented actions.
- [ ] `flutter analyze`, `flutter test`, and `flutter build web --release` succeed cleanly.

---

## 16. Build & Distribution Strategy

- **Primary Artifact**: `flutter build web --release` producing a static, self-contained PWA-ready `build/web/` bundle.
- **Zero-Cost Demo Hosting Options**: Easily deployed as static files to **GitHub Pages**, **Cloudflare Pages**, **Netlify**, or **Vercel** (no server, PHP, or DB required for the MVP).
- **Local Demo Sharing**: Can also be served directly with any static file server (e.g., `python3 -m http.server`) or built for macOS/Android later from the same codebase.
- **No Sensitive Data**: Strictly fictitious seeded data; includes a clear *"Demo Mode — Local Browser Storage"* indicator so evaluators understand persistence boundaries.

---

## Assumptions, Risks & Open Questions

> [!WARNING]
> **Assumptions**
> - Single agency, single stock location, INR (`₹`), English only (with `app_en.arb` ready for future translations).
> - Quantity-based tracking by cylinder type (no QR/serial tracking).
> - Demo mode uses pre-seeded sample data; no real customer/financial data should be entered into the browser-persisted MVP.
> - Overpayments are rejected (no advance/wallet credit balance in MVP).
> - Non-tax billing documents only (no GST calculations or statutory invoice claims).

> [!NOTE]
> **Key Risks & Mitigations**
> - **`hugeicons` API compatibility with Flutter 3.50.0**: Verify exact version and exported icon names at project setup; avoid inventing symbols.
> - **`localStorage` size/clearing**: Users clearing browser data lose demo changes—mitigated by clear Demo Mode messaging and one-tap **Reset Demo Data**.
> - **Flutter Web CanvasKit/HTML rendering size**: Keep asset count and dependencies minimal for fast first load.

### Open Questions for Your Approval
1. **Project folder location**: Should I create the new standalone Flutter project inside `/Users/dharam/Documents/project/gas_cylinder_mvp` (alongside the master prompt file)?
2. **Target demo platform**: Confirm **Flutter Web (responsive PWA)** as the primary distribution target (with mobile-friendly layouts tested at 360–390 px), rather than Android APK only?
3. **Included scope check**: Are you happy with including **on-screen Summary Reports + single-party Non-Tax Bill preview/issuance** (while deferring PDF/XLSX file exports and the full 15-report suite), or would you prefer to cut or expand any specific item?
4. **Demo Login style**: Is a **one-tap Role Selector / Pre-filled Demo Login** (Admin & Data Entry Person) preferred for smooth demos, or do you want a username/password form with demo credentials displayed?
