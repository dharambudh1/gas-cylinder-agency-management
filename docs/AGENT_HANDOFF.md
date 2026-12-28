# Agent Handoff Guide

Read this file first if you are a new AI agent, developer, or starting a fresh conversation on this repository.

## Project Context
- **Repository**: `https://github.com/dharambudh1/gas-cylinder-agency-management` (`main`)
- **Full Production Vision**: [`docs/MASTER_PROMPT.md`](./MASTER_PROMPT.md) (Flutter Web + Core PHP + MySQL).
- **Reduced MVP Plan**: [`docs/MVP_IMPLEMENTATION_PLAN.md`](./MVP_IMPLEMENTATION_PLAN.md).
- **What Changed After Initial MVP**: [`docs/MVP_CHANGES_LOG.md`](./MVP_CHANGES_LOG.md).
- **Architecture**: [`docs/ARCHITECTURE.md`](./ARCHITECTURE.md).
- **Data Model & Invariants**: [`docs/DATA_MODEL.md`](./DATA_MODEL.md).
- **Current Roles & Screens**: [`docs/USER_FLOWS_AND_ROLES.md`](./USER_FLOWS_AND_ROLES.md).

## Current State & Verification
- **Flutter SDK used**: Flutter 3.50.0 (stable) / Dart 3.14.0.
- **App path**: `gas_cylinder_mvp/`
- **Storage**: Local JSON in `shared_preferences` (`gca_mvp_db_v1`), auto-seeded by `DemoDataSeeder`.
- **Last verified commands**:
  - `flutter analyze --no-fatal-infos`: 0 errors (1 unused import warning in `dashboard_screen.dart` + Flutter 3.50 `material.dart` deprecation infos).
  - `flutter test`: 2/2 passed (`test/widget_test.dart`).
  - `flutter build web --release`: Succeeded (`build/web`, Wasm dry run succeeded).

## Essential Commands

```bash
cd gas_cylinder_mvp
flutter pub get
flutter run -d chrome      # Local dev server
flutter test               # Unit/invariant tests
flutter build web --release
```

## Known Notes / Gotchas
- **Chrome WebGL/CanvasKit blinking**: On macOS Chrome, repeated hot-restarts can trigger `failed to attach a stencil buffer` GPU context loss. Fix with hard refresh (`Cmd+Shift+R`), `--web-browser-flag="--disable-gpu-sandbox"`, or serving `build/web` via `python3 -m http.server 8080`.
- **Demo data reset**: Because `shared_preferences` persists in `localStorage`, users must tap **Settings → Reset Demo Data** after seed-data changes to see updated sample records.
- **Moving to Production**: Do not rewrite UI/Cubits. Implement `RemoteAgencyRepository` against `/api/v1` (Core PHP + MySQL) and swap the single registration in `gas_cylinder_mvp/lib/app/di.dart`.
