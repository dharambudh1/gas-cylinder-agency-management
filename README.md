# Gas Cylinder Agency Management System

A **standalone, responsive Flutter MVP** for daily Gas Cylinder Agency operations — plus the complete production specification (`Flutter Web + Core PHP + MySQL`) and full handoff documentation so the project can stay lightweight today or evolve smoothly into the full production system later.

**Live Demo:** [https://dharambudh1.github.io/gas-cylinder-agency-management/](https://dharambudh1.github.io/gas-cylinder-agency-management/)

---

## Preview

### Role Login
![Demo Role Login](docs/screenshots/login.png)

### Admin Dashboard (Direct Give / Take)
![Admin Dashboard](docs/screenshots/admin_dashboard.png)

### Data Entry Person — Daily Counter
![Data Entry Person Home](docs/screenshots/data_entry_home.png)

---

## Key Features (Current MVP)

- **Role-Based Demo Login** (`/login`) — One-tap access as **Admin** or **Data Entry Person** with route guards.
- **Direct Give / Take Data Entry** — Embedded 2-tab bar (**Give Cylinder** | **Take Empty**) directly on both **Admin Dashboard** and **Data Entry Home**:
  - **Give Cylinder**: Select Party, Cylinder Type, Quantity, editable **Purchase Price (₹)** & **Sell Price (₹)**, **Date & Time**, and optional Notes. Live sale total preview.
  - **Take Empty**: Select Party, pending Cylinder Type & Quantity, **Date & Time**, and optional Notes. **No charge / no amount calculated** for empty returns.
- **Multi-Size Party Custody** — Each party can hold multiple cylinder sizes and quantities independently (seeded with realistic examples like **Royal Caterers**: `3×5 KG`, `4×14.2 KG`, `6×19 KG`, `2×47.5 KG`).
- **Admin Parties CRUD** (`/parties`) — Searchable list with **Add**, **Edit**, and **Delete** (safely blocks deleting parties with pending cylinders).
- **Admin Stock CRUD** (`/stock`) — **Add Cylinder** type, direct per-row **Edit** (Filled/Empty counts & Notes — no dropdown), and **Clear Agency Stock**.
- **Filterable Reports** (`/reports`, **Admin & Data Entry**) — Multi-select **Party** chips (empty = all parties), **From Date / To Date** filters, and a **Submit** button. Nothing is shown by default until **Submit** is tapped; results show per-transaction **Given** and **Empty Return** entries with summary totals.
- **Non-Tax Bills** (`/bills`, Admin) — Generate single-party immutable non-tax bill snapshots from posted sales.
- **Local Persistence & Demo Reset** (`/settings`, Admin) — Data persists locally via `shared_preferences` (`gca_mvp_db_v1`). One-tap **Reset Demo Data** restores the initial sample dataset.

---

## Roles Overview

| Screen / Feature | Admin | Data Entry Person |
|---|:---:|:---:|
| Direct **Give / Take** tab bar (with Date & Time) | Yes | Yes |
| Stock KPIs on Home/Dashboard | Yes | No |
| **Parties** List (view/search) | Yes | Yes |
| **Parties** Add / Edit / Delete | Yes | No |
| **Stock** Overview (view) | Yes | Yes |
| **Stock** Add Cylinder / Edit / Clear | Yes | No |
| **Reports** (multi-select Party + Date + Submit) | Yes | Yes |
| **Bills** (non-tax single-party snapshot) | Yes | No |
| **Settings** (profile & Reset Demo Data) | Yes | No |

---

## Documentation Index

Start with **`docs/AGENT_HANDOFF.md`** if you are a new developer, AI agent, or starting a fresh conversation.

| Document | Purpose |
|---|---|
| [`docs/AGENT_HANDOFF.md`](./docs/AGENT_HANDOFF.md) | Complete context & quickstart for future agents/developers |
| [`docs/ARCHITECTURE.md`](./docs/ARCHITECTURE.md) | Layered architecture, DI swap point, and folder structure |
| [`docs/DATA_MODEL.md`](./docs/DATA_MODEL.md) | Entity models, `reference_id` prefixes, and invariants |
| [`docs/USER_FLOWS_AND_ROLES.md`](./docs/USER_FLOWS_AND_ROLES.md) | Active routes, role behavior, and removed features |
| [`docs/MVP_CHANGES_LOG.md`](./docs/MVP_CHANGES_LOG.md) | Summary of all post-MVP iterations |
| [`docs/MVP_IMPLEMENTATION_PLAN.md`](./docs/MVP_IMPLEMENTATION_PLAN.md) | Original reduced MVP technical plan |
| [`docs/MASTER_PROMPT.md`](./docs/MASTER_PROMPT.md) | Full production specification (Flutter Web + Core PHP + MySQL) |

---

## Repository Structure

```text
.
├── docs/                                            # All specs, plans, architecture & handoff guides
├── gas_cylinder_mvp/                                # Standalone Flutter MVP application
│   ├── lib/
│   │   ├── app/                                     # App root, DI (get_it), router (go_router), theme
│   │   ├── core/                                    # Models, repository, local DB, stock calculator, utils
│   │   ├── shared/widgets/                          # Reusable Material 3 widgets
│   │   └── features/                                # Auth, dashboard, transactions, parties, stock, reports, bills, settings
│   └── test/widget_test.dart                        # Money & domain lifecycle invariant tests
├── GAS_CYLINDER_AGENCY_MASTER_PROMPT 6.11.07 PM.md  # Original master specification file
└── README.md
```

---

## Quickstart

**Prerequisites**: Flutter 3.50.0+ (Dart 3.14.0+), Chrome (for web).

```bash
cd gas_cylinder_mvp
flutter pub get
flutter run -d chrome
```

### Testing & Release Build

```bash
cd gas_cylinder_mvp
flutter analyze --no-fatal-infos
flutter test
flutter build web --release
```

To serve the compiled `build/web` bundle locally:

```bash
cd gas_cylinder_mvp/build/web
python3 -m http.server 8080
```
Then open `http://localhost:8080`.

> **Tip**: Because demo data is stored in browser `localStorage`, tap **Settings → Reset Demo Data** after pulling updates to reload the latest sample records.

---

## Architecture & Future Backend Integration

```text
UI Screens (Material 3)
   └── Cubits (AuthCubit, AgencyCubit)
         └── AgencyRepository (abstract interface)
               ├── [NOW]   LocalAgencyRepository  (shared_preferences JSON + atomic runner)
               └── [LATER] RemoteAgencyRepository (Dio REST /api/v1 → Core PHP + MySQL)
```

All screens and Cubits depend only on `AgencyRepository` (`gas_cylinder_mvp/lib/core/repositories/agency_repository.dart`). To connect a real Core PHP + MySQL backend later, implement `RemoteAgencyRepository` and swap the single registration in `gas_cylinder_mvp/lib/app/di.dart`.
