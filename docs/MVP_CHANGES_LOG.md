# MVP Changes Log

This document tracks the significant product and UX changes applied after the initial MVP implementation described in [`MVP_IMPLEMENTATION_PLAN.md`](./MVP_IMPLEMENTATION_PLAN.md).

## Post-MVP Iterations

1. **Direct Give / Take Data Entry (Removed Exchange)**
   - Embedded a 2-tab **Give Cylinder | Take Empty** bar (`DirectGiveTakeTabs`) directly on both the **Admin Dashboard** and **Data Entry Person Home** screens.
   - Removed the **Exchange** flow, buttons, and `/transactions/exchange` route.
   - Removed the Filled/Empty summary cards from the **Data Entry Person** home screen for a focused counter experience.

2. **Removed Suppliers & Supplier Requests**
   - Removed **Supplier Requests** (`/supplier-requests`) and **Suppliers** (`/suppliers`) from navigation, routes, dashboard KPIs, stock pills, finance, and reports.
   - Simplified the MVP to **Agency ↔ Party (Customer)** workflows.

3. **Per-Transaction Pricing on Give Cylinder**
   - Added editable **Purchase Price (₹)** and **Sell Price (₹)** inputs on the **Give Cylinder** tab (pre-filled from defaults; sale total updates live).
   - Removed price fields from Cylinder Type add/edit forms.
   - Ensured **Take Empty (return)** never calculates, displays, or records any amount.

4. **Removed Due / Receivable & Finance Navigation**
   - Removed **Due** amounts from the Party List and **To Receive** from the Admin Dashboard.
   - Removed the **Finance** screen from navigation and routes.

5. **Removed Party Details & Stock Movements**
   - Removed `/parties/:id` (**Party Details**) while preserving the searchable Party List.
   - Removed **Recent Stock Movements** from **Stock Overview**.

6. **Consolidated Transactions into Reports (Available to Both Roles)**
   - Removed **Transactions** from navigation and **Recent Activity** from the Admin Dashboard.
   - Opened **Reports** (`/reports`) to both **Admin** and **Data Entry Person**.
   - Removed **Payments Received** and **Stock Summary by Type** from Reports.
   - Added **multi-select Party** chips (empty = all parties) and **From Date / To Date** filters (lifetime / beginning→to / from→today).
   - Added a **Submit** button with draft vs applied filter state; **nothing is shown by default** until the user taps **Submit**.

7. **Full Admin CRUD for Parties & Stock**
   - Added **Edit** and **Delete** directly on each Party row (blocks deleting parties with pending cylinders).
   - Merged **Add Cylinder Type** directly into **Stock Overview** (`Add Cylinder` button) and removed the separate **Types** menu item.
   - Each Stock row edits/clears its **own** Filled/Empty counts directly with no dropdown selection.

8. **Date & Time Selection on Give & Take**
   - Added a tappable **Date & Time** picker (defaults to now) to both **Give Cylinder** and **Take Empty**.
   - Fixed `postGive` and `postTake` in `LocalAgencyRepository` to persist `effectiveDate` (`businessDate` / `occurredAt`).

9. **Multi-Size Demo Data**
   - Added realistic multi-size cylinder holdings in `DemoDataSeeder` (e.g., **Royal Caterers** holding `3×5 KG`, `4×14.2 KG`, `6×19 KG`, `2×47.5 KG`, and **Annapurna Hotel** holding `7×19 KG`, `2×14.2 KG`).
