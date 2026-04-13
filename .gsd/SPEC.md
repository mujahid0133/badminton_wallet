# SPEC.md — Project Specification

> **Status**: `FINALIZED`

## Vision
A dead-simple app to replace a Google Sheet for tracking badminton shuttle expenses. It acts as a ledger to record when players pay money, and deducts from their balance when they play. 

## Core Mechanics
1. **Adding Money (Ledger)**: Admin manually enters when someone pays money (e.g., "Mujahid paid Rs. 1000"). This shows up with a timestamp.
2. **Deducting Money (Playing)**: Admin selects the players who played, enters the total shuttle cost for that game (e.g., 2 shuttles = Rs. 600), and the app divides the cost and deducts it from the selected players (e.g., Rs. 100 deducted from 6 players). 
3. **Buying Shuttles**: Handled manually outside the app. The app ONLY tracks the players' balances based on money paid and shuttles consumed.

## Handling Early Departures (Edge Case)
- **Scenario**: 6 players start playing and use 1 shuttle (Rs. 300). One player leaves early. The remaining 5 players use another shuttle (Rs. 300). The player who left should only be charged Rs. 50, not Rs. 100.
- **Solution**: Because the app is a simple ledger, the Admin can easily handle this by entering two separate, rapid deductions. 
  - Deduction 1: 1 shuttle (Rs. 300) split among 6 players.
  - Deduction 2: 1 shuttle (Rs. 300) split among 5 players.
  - The UX for adding a deduction must be fast enough that logging these two separate entries takes < 5 seconds total.

## Goals
- Make it as simple to use as a Google Sheet, but automated for math.
- Keep a clear, timestamped history of who paid what and what was deducted.
- Let players open the app to their "Player Dashboard" to see their current balance at any time.
- Provide an "Admin Dashboard" where the Admin can execute payments and deductions.
- Allow balances to go negative if a player plays without having enough money (just show it in red so the admin can say "pay to play").

## Non-Goals (Out of Scope)
- No complicated session tracking or buying inventory.
- No payment gateway integrations.
- Hardcoded admin for now (no complex role systems).
- No complex authentication (simple database pulling / basic login).

## Success Criteria
- [ ] Admin can add a "Payment Received" entry.
- [ ] Admin can select players and add a "Game Deduction".
- [ ] Admin can handle early departures by rapidly adding separate deductions for different player groups.
- [ ] Everyone sees their correct, updated balance instantly.

## The "End of Day Check-Out" Rule
You don't track the exact moment a shuttle dies. You track its primary lifespan to ensure accounting is clean and fast.
- **Day 1**: Play finishes. A shuttle is 80% used. Admin logs the Rs. 300 shuttle against the players who played that day.
- **Day 2**: The leftover 80%-used shuttle is used as an off-the-books "warm-up" freebie until it breaks. It is NOT logged on Day 2. A fresh shuttle is pulled, and that fresh one is logged at the end of Day 2.
- **Rule of Thumb**: Whoever took the "new shine" off the shuttle and used the vast majority of its life gets the bill at the end of that specific day. 

## The 5 Screens Blueprint
1. **Command Center**: Read-only pulse of the group. Player names left, balances right. Massive FAB for actions.
2. **Log Shuttle (Money Out)**: 3-Tap UI. Date (auto-today), Cost (Default 300), Tapable Grid of players.
3. **Add Funds (Money In)**: Dropdown player selector, Quick Chips for amounts, Cash vs Shuttle Box toggle.
4. **History & Undo**: Chronological feed with delete option to reverse state.
5. **Manage Players**: Admin-only setup screen to add players to DB.
