# User Flows & Roles (Current MVP State)

## Roles

The app provides a one-tap **Demo Login** (`/login`) with two pre-seeded accounts:

| Role | Default Route | Capabilities |
|---|---|---|
| **Admin** (`Rajesh Patel`) | `/dashboard` | Direct Give/Take tabs, Stock KPIs, Parties CRUD, Stock CRUD + Add Cylinder Type, Reports, Bills, Settings (Reset Demo Data) |
| **Data Entry Person** (`Suresh Kumar`) | `/home` | Direct Give/Take tabs only (no Filled/Empty cards on home), Parties (view/search), Stock (read-only), Reports |

## Active Navigation & Screens

- **`/login`** — Demo role selector.
- **`/dashboard`** *(Admin)* — Embedded **Give Cylinder | Take Empty** tab bar + Stock KPI cards (`Filled`, `Empty`, `With Parties`, `Total Tracked`).
- **`/home`** *(Data Entry)* — Embedded **Give Cylinder | Take Empty** tab bar only.
- **`/parties`** *(Both; CRUD Admin-only)* — Searchable list with multi-size pending return summary; Admin gets **Add Party**, **Edit**, and **Delete** directly on each row. No Party Details screen.
- **`/stock`** *(Both; CRUD Admin-only)* — Per-type pills (`Filled`, `Empty`, `With Parties`, `Total Tracked`). Admin gets **Add Cylinder** FAB, direct per-row **Edit** (Filled/Empty/Notes, no dropdown), and **Clear Agency Stock**.
- **`/reports`** *(Both)* — Filter card with **multi-select Party** chips (empty = all parties), **From Date** / **To Date** pickers, **Clear**, and **Submit**.
  - Shows **nothing by default** until **Submit** is tapped.
  - Results include both **GIVEN** and **EMPTY RETURN** transactions matching the filters, with reference ID, date & time, cylinder type & qty, notes, and sale amount (`No Charge` badge for empty returns).
- **`/bills`** *(Admin)* — Non-tax single-party bill snapshot creation & preview.
- **`/settings`** *(Admin)* — Agency profile editing + **Reset Demo Data**.

## Intentionally Removed / Not Exposed in Current MVP

- Exchange flow (`/transactions/exchange`)
- Suppliers & Supplier Requests
- Due / Receivable balances & Finance screen
- Party Details (`/parties/:id`)
- Recent Stock Movements list
- Separate Types menu item (merged into Stock)
- Standalone Transactions menu item (consolidated into Reports)
