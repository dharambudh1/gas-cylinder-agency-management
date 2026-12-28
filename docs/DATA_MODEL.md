# Data Model & Invariants

All persistent models live in `gas_cylinder_mvp/lib/core/models/models.dart` and serialize to/from JSON under the single `shared_preferences` key `gca_mvp_db_v1` (with `schemaVersion: 1` and `sequences` map for prefixed IDs).

## Reference ID Prefixes

| Entity | Prefix | Example |
|---|---|---|
| User | `USR` | `USR-000001` |
| Party (Customer) | `PTY` | `PTY-000001` |
| Cylinder Type | `CYL` | `CYL-000001` |
| Transaction | `TXN` | `TXN-000001` |
| Transaction Item | `TXI` | `TXI-000001` |
| Stock Movement | `MOV` | `MOV-000001` |
| Sale / Purchase | `SAL` / `PUR` | `SAL-000001` |
| Payment | `PAY` | `PAY-000001` |
| Non-Tax Bill | `INV` | `INV-000001` |

## Core Invariants

1. **Physical Stock Conservation** (per cylinder type):
   ```
   totalTracked = agencyFilled + agencyEmpty + withSuppliers + withParties
   ```
2. **No Negative Balances**:
   - Cannot give more filled cylinders than `agencyFilled`.
   - Cannot take back more empty cylinders than that party currently holds.
   - Cannot delete a party or cylinder type that still has pending custody with parties.
3. **Give vs Take Semantics**:
   - **Give Cylinder (`postGive`)**: Moves `agencyFilled → partyCustody`, records a `FinancialRecord` (sale) using the **user-entered Sell Price** (and records Purchase/Sell prices in notes), and persists the user-selected **`businessDate` / `occurredAt`**.
   - **Take Empty (`postTake`)**: Moves `partyCustody → agencyEmpty`, `totalAmountPaise = 0`, **no financial record**, and persists the user-selected **`businessDate` / `occurredAt`**.
4. **Multi-Size Party Custody**:
   - `StockCalculator.partyCustodyByType(movements, partyId)` returns `Map<String, int>` keyed by `cylinderTypeId` so a single party can hold multiple cylinder sizes and quantities simultaneously.
   - Demo seed data includes **Royal Caterers** (`3×5 KG`, `4×14.2 KG`, `6×19 KG`, `2×47.5 KG`) and **Annapurna Hotel** (`7×19 KG`, `2×14.2 KG`).
