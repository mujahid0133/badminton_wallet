# ROADMAP.md

> **Current Phase**: ✅ All Phases Complete
> **Milestone**: v1.0 Delivered

## Must-Haves (from SPEC)
- [ ] Simple login / user selection
- [ ] Ledger view showing balances like a Google Sheet
- [ ] Add Payment flow (Admin records money received)
- [ ] Add Game Deduction flow (Admin selects players and total cost to split)
- [ ] Simple history showing payments and deductions

## Phases

### Phase 1: App Foundation & Database setup
**Status**: ✅ Complete
**Objective**: Setup the Flutter app (`com.badminton.shuttlewallet`) and connect to Firebase. Setup a dead-simple User model (Name, Balance). 

### Phase 2: Ledger & History UI
**Status**: ✅ Complete
**Objective**: Build the main screen that mimics a simple Google Sheet. Show a list of all players and their current balances. Build a simple history screen to see past deductions and payments.

### Phase 3: Admin Actions (Payments & Deductions)
**Status**: ✅ Complete
**Objective**: Build two simple buttons for the Admin: "Add Payment" (select user, enter amount) and "Add Game Deduction" (select multiple users, enter total amount, divide & deduct).

### Phase 4: Polish & Run
**Status**: ✅ Complete
**Objective**: Ensure the UI warns (red text) when balances are negative. Applied a curated Deep Dark aesthetic (Tailwind Slate / Emerald / Coral pattern) with Google Fonts for maximum premium feel. Mathematical precision verified.
