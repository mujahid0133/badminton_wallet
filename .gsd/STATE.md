# Shuttle Wallet — Session State

## Current Position
- **Phase**: Post-MVP Polish & Bug Fixes
- **Task**: Firebase provisioning + second device deployment
- **Status**: Paused at 2026-04-14 01:06 PKT

## Last Session Summary
Massive bug-fixing and feature session focused on inventory management integrity and dark mode polish.

### Accomplished
- ✅ Added `updateInventory` and `deleteInventory` CRUD methods to `FirestoreService`
- ✅ Rewrote `InventoryScreen` with full Dark Mode theme (Deep Slate palette)
- ✅ Added Edit dialog (with pool cash auto-adjustment) and Delete/Refund for inventory items
- ✅ Fixed **double-spend exploit**: deleting a purchase receipt from History no longer refunds cash twice
- ✅ Fixed `deleteInventory` to atomically refund remaining stock value back to pool cash
- ✅ Fixed `updateInventory` to calculate value delta and adjust pool cash + create ledger entry
- ✅ Replaced all `Rs.` / `₹` with `PKR` across entire codebase (6 screens)
- ✅ Pool Cash now renders **red** when negative
- ✅ Added "Nuke Database" flush button to Command Center for dev resets
- ✅ Made inventory-related History entries (Purchase, Refund, Adjustment) **undeletable** to prevent accounting exploits
- ✅ Added "Shuttles in Hand" panel to Command Center home page with per-category chips and total count
- ✅ Rewrote `HistoryScreen` with full Dark Mode theme and inline delete confirmations
- ✅ Tied `purchaseShuttles` ledger entries to their inventory IDs via `affectedInventoryId`

### Verification
- [x] Dark mode renders correctly on all screens
- [x] Edit inventory adjusts pool cash by calculated delta
- [x] Delete inventory refunds remaining stock value
- [x] Purchase/Refund/Adjustment history entries are locked (no trash icon)
- [x] Game logs and deposit entries remain deletable with proper undo
- [x] Shuttles in Hand panel renders on Command Center
- [ ] Firebase Firestore database needs to be **created** (currently not provisioned!)
- [ ] Second device (physical iPhone) deployment — Xcode wireless build failed
- [ ] Multi-device real-time sync verification

## Blockers
1. **Firestore not provisioned**: User's Firebase Console shows "Create database" — no cloud DB exists yet. App has been running on local cache only.
2. **Physical iPhone deploy**: `flutter run --release` to wireless device failed with Xcode signing error. Needs USB or Xcode direct launch.

## Context Dump

### Decisions Made
- **Purchases undeletable from History**: Because the physical inventory might already be partially consumed (shuttles used in games), deleting the receipt would refund the full original amount, creating a double-spend. The only approved correction path is via Inventory Screen → Delete/Refund, which calculates `remaining count × cost per item`.
- **Inventory Adjustments undeletable**: Same principle — the physical stock change already happened, deleting the receipt doesn't un-edit the stock.
- **PKR not Rs.**: App is used in Pakistan, standardized currency label across all 6 screens.
- **Pool Cash color-coded**: Red when negative, blue when positive for instant visual alert.

### Key Accounting Rules Established
1. To undo a purchase → go to Inventory → Delete/Refund (calculates remaining value)
2. To correct inventory count → go to Inventory → Edit (auto-adjusts pool cash by delta)
3. History deletion only allowed for: game logs (deduction) and deposits/refunds (payment with player IDs)
4. History deletion blocked for: purchases, inventory refunds, inventory adjustments

### Files of Interest
- `lib/services/firestore_service.dart`: Core atomic batch logic, all CRUD, flush method
- `lib/screens/inventory_screen.dart`: Full dark mode, edit/delete dialogs
- `lib/screens/history_screen.dart`: Rewritten with dark mode, selective delete blocking
- `lib/screens/command_center_screen.dart`: Shuttles in Hand panel, nuke button, PKR labels
- `lib/models/ledger_entry.dart`: `affectedInventoryId` field for purchase ↔ inventory linkage

## Next Steps
1. **Create Firestore Database**: User must click "Create database" in Firebase Console (asia-south1, test mode)
2. **Verify multi-device sync**: Once DB is provisioned, confirm both devices see same real-time data
3. **Deploy to physical iPhone**: Fix Xcode signing for wireless deploy or use USB
4. **Remove Nuke button**: Once production-ready, strip the dev flush button from Command Center
5. **Consider**: Firebase security rules for production (currently open test mode)
