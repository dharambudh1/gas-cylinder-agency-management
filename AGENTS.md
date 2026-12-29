# Agent Instructions

Before making any changes or answering architectural questions, read:

1. [`docs/AGENT_HANDOFF.md`](./docs/AGENT_HANDOFF.md) — current status, SDK, commands, gotchas
2. [`docs/ARCHITECTURE.md`](./docs/ARCHITECTURE.md) — layered architecture, `di.dart` swap point, folder map
3. [`docs/DATA_MODEL.md`](./docs/DATA_MODEL.md) — models, integer-paise money, stock ledger invariants
4. [`docs/USER_FLOWS_AND_ROLES.md`](./docs/USER_FLOWS_AND_ROLES.md) — active screens, roles, removed features

## Key Rules
- The standalone Flutter MVP lives in `gas_cylinder_mvp/` (no backend required right now).
- Keep UI and Cubits depending only on the abstract `AgencyRepository` interface so `LocalAgencyRepository` can be swapped for a future Core PHP + MySQL `RemoteAgencyRepository` in `gas_cylinder_mvp/lib/app/di.dart`.
- Use exact integer paise (`int`) for money — never `double`.
- Empty returns (**Take Empty**) never calculate or record money.
- After code changes, run `cd gas_cylinder_mvp && flutter test` (and `flutter build web --release` for release changes).
- Update `docs/MVP_CHANGES_LOG.md` when making significant product/UX changes.
