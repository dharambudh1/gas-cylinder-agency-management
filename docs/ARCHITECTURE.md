# Architecture — Gas Cylinder Agency Management MVP

## High-Level Layers

```text
UI Screens (Flutter Material 3)
   └── Cubits (AuthCubit, AgencyCubit)
         └── Abstract Repository (AgencyRepository)
               ├── [NOW] LocalAgencyRepository (LocalDatabase + shared_preferences JSON)
               └── [LATER] RemoteAgencyRepository (Dio REST /api/v1 → Core PHP + MySQL)
```

## Key Design Decisions

- **Single Swap Point**: `gas_cylinder_mvp/lib/app/di.dart` registers `AgencyRepository`. Replacing `LocalAgencyRepository` with a `Dio`-backed `RemoteAgencyRepository` requires zero changes to screens or Cubits.
- **Append-Only Stock Ledger**: All stock counts (agency filled, agency empty, party custody, total tracked) are **derived** from `StockMovement` records via `StockCalculator`. No disconnected mutable stock counters.
- **Atomic Local Commits**: `LocalDatabase.runAtomic(...)` deep-copies the in-memory `AppDatabaseState`, runs validation and writes against the draft, and persists to `shared_preferences` only if everything succeeds.
- **Exact Money**: All currency amounts are stored as **integer paise** (`int`, e.g., `₹1,800.00` = `180000`) and formatted via `MoneyUtils` (`en_IN` locale). No `double` arithmetic.
- **Routing & Role Guards**: `go_router` in `lib/app/router.dart` redirects unauthenticated users to `/login` and prevents **Data Entry Person** from accessing Admin-only routes (`/dashboard`, `/bills`, `/settings`).

## Folder Map (`gas_cylinder_mvp/lib/`)

```text
lib/
├── main.dart                 # Calls setupDependencies() and runs GasCylinderApp
├── app/
│   ├── app.dart              # MaterialApp.router + MultiBlocProvider
│   ├── di.dart               # get_it registrations (swap point for backend)
│   ├── router.dart           # go_router routes + role guards
│   └── theme/                # AppColors & Material 3 light AppTheme
├── core/
│   ├── errors/               # Typed AppException(code, message)
│   ├── models/models.dart    # Immutable domain entities with fromJson/toJson
│   ├── repositories/         # AgencyRepository interface + LocalAgencyRepository
│   ├── storage/              # LocalDatabase, AppDatabaseState, StockCalculator, DemoDataSeeder
│   └── utils/                # MoneyUtils, AppDateUtils, ReferenceId
├── shared/widgets/           # Reusable Material 3 widgets (KPI cards, Qty selector, Notes, etc.)
└── features/
    ├── auth/                 # Demo login, AuthCubit, AgencyCubit
    ├── dashboard/            # AppShell (responsive nav), AdminDashboardScreen, DataEntryHomeScreen
    ├── transactions/         # DirectGiveTakeTabs (Give | Take + Date & Time + Purchase/Sell price)
    ├── parties/              # Searchable Party List + Admin CRUD (Edit / Delete)
    ├── stock/                # Stock Overview + Admin Add Cylinder & Edit/Clear Stock
    ├── reports/              # Filterable Reports (Party multi-select, From/To Date, Submit)
    ├── bills/                # Non-tax single-party bill snapshot & preview
    └── settings/             # Agency profile + Reset Demo Data
```

> Legacy/unused feature files from the initial MVP (`suppliers/`, `supplier_requests/`, `finance/`, `cylinder_types/`, `transactions_screen.dart`) remain in the repo for easy reference if re-enabled in the future, but are **not wired into navigation or routes**.
