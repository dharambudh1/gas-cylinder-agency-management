# Gas Cylinder Agency Management System

This repository contains both the **full production specification** and the **standalone Flutter MVP/prototype** for the Gas Cylinder Agency Management System.

## Repository Structure

```text
.
├── docs/
│   ├── MASTER_PROMPT.md            # Complete production specification (Flutter Web + Core PHP + MySQL)
│   ├── MVP_IMPLEMENTATION_PLAN.md  # Original reduced MVP design & architecture plan
│   └── MVP_CHANGES_LOG.md          # Post-MVP iterations and scope refinements
├── gas_cylinder_mvp/               # Standalone Flutter MVP (local persistence, no backend required)
└── GAS_CYLINDER_AGENCY_MASTER_PROMPT 6.11.07 PM.md
```

## Quickstart (MVP)

```bash
cd gas_cylinder_mvp
flutter pub get
flutter run -d chrome
```

## Build & Test

```bash
cd gas_cylinder_mvp
flutter test
flutter build web --release
```

## Evolving to the Full Production System

All UI and Cubits depend on the abstract `AgencyRepository` interface in `gas_cylinder_mvp/lib/core/repositories/agency_repository.dart`. To upgrade to the full Core PHP + MySQL backend described in `docs/MASTER_PROMPT.md`:
1. Implement `RemoteAgencyRepository` using `Dio` against `/api/v1`.
2. Swap the single registration in `gas_cylinder_mvp/lib/app/di.dart`.
