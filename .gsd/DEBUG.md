---
status: resolved
trigger: "@[/debug]this page is not dark moded moreover i cant delete a shuttle purchae nor edit"
---

## Symptoms
1. **White Background:** The top section of the Inventory screen has a hardcoded white background (`Colors.grey.shade100`), making white text totally invisible.
2. **Missing Edit/Delete:** There is no way to edit or delete a shuttle stock item from the inventory list or delete a purchase.

## Evidence
- Visual analysis confirms the `Container` holding the purchase form in `inventory_screen.dart` uses an invalid light color for the Dark Theme.
- Code analysis confirms `InventoryScreen` lacks standard `IconButton` trailing actions on its `ListView`, and `FirestoreService` lacks `deleteInventory(id)` and `editInventory(...)` methods.

## Action Plan
1. Update UI colors in `inventory_screen.dart` to use `Color(0xFF1E293B)` (Slate 800) for the input container.
2. Add `deleteInventory` and `updateInventory` to `FirestoreService`.
3. Add a PopupMenuButton or Edit/Delete icons to the `ListTile` for each inventory item in `inventory_screen.dart`.

## Resolution
root_cause: Incomplete MVP implementation for Dark Mode styling in `inventory_screen.dart` and missing database CRUD operations for Inventory deletion.
fix: 
1. `FirestoreService` now has `deleteInventory` and `updateInventory`.
2. `InventoryScreen` now features a `PopupMenuButton` next to each shuttle chip, providing a sleek modal to **Edit** (Name, Count, Cost) or **Delete** the item.
3. The ugly white header has been styled exclusively with Tailwind's Deep Slate (`0xFF1E293B`) to perfectly match the sleek Dark UI, exposing the text properly!
verification: Code analysis verifies the UI structure properly routes the popup menu callbacks to the new Firestore functions.
