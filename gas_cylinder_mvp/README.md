# Gas Cylinder Agency Management System — MVP

A standalone, responsive **Flutter** MVP/prototype derived from the Gas Cylinder Agency Management System master specification. Runs completely locally with no backend required, using realistic sample data persisted in browser/local storage.

## Features Included
- **Demo Role Login**: Admin and Data Entry Person with role-guarded navigation.
- **Master Data**: Parties (Customers), Suppliers, Cylinder Types (5 KG, 14.2 KG, 19 KG, 47.5 KG) with prefixed `reference_id` and optional `notes`.
- **Core Workflows**: Give Cylinder, Take Empty, Exchange (atomic dual-direction), Transaction History, and Admin-only Safe Reversal.
- **Supplier Lifecycle**: Create Request (New/Refill), Dispatch Empties, Receive New or Refill (partial/full), Close Remaining.
- **Stock & Ledger**: Append-only `StockMovement` ledger with live derived balances (`Total Tracked = Filled + Empty + With Suppliers + With Parties`).
- **Finance**: Receivables, Payables, Payments (Cash/UPI/Bank/Other) with oldest-first auto-allocation and overpayment protection.
- **Non-Tax Bills & Reports**: Single-party immutable non-tax bill snapshots and on-screen summary reports.
- **Demo Reset**: One-tap *Reset Demo Data* in Settings.

## Running Locally
```bash
flutter pub get
flutter run -d chrome
```

## Testing & Building
```bash
flutter analyze
flutter test
flutter build web --release
```

## Architecture (Future Backend Ready)
All UI and Cubits depend on the abstract `AgencyRepository` interface (`lib/core/repositories/agency_repository.dart`). To integrate the production Core PHP + MySQL REST API later, implement `RemoteAgencyRepository` using `Dio` and swap the single registration in `lib/app/di.dart`.
