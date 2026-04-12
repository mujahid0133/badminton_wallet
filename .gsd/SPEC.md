# SPEC.md — Project Specification

> **Status**: `FINALIZED`

## Vision
A dead-simple app to replace a Google Sheet for tracking badminton shuttle expenses. It acts as a ledger to record when players pay money, and deducts from their balance when they play. 

## Core Mechanics
1. **Adding Money (Ledger)**: Admin manually enters when someone pays money (e.g., "Mujahid paid Rs. 1000"). This shows up with a timestamp.
2. **Deducting Money (Playing)**: Admin selects the players who played, enters the total shuttle cost for that game (e.g., 2 shuttles = Rs. 600), and the app divides the cost and deducts it from the selected players (e.g., Rs. 100 deducted from 6 players). 
3. **Buying Shuttles**: Handled manually outside the app. The app ONLY tracks the players' balances based on money paid and shuttles consumed.

## Goals
- Make it as simple to use as a Google Sheet, but automated for math.
- Keep a clear, timestamped history of who paid what and what was deducted.
- Let players open the app to see their current balance. 
- Allow balances to go negative if a player plays without having enough money (just show it in red so the admin can say "pay to play").

## Non-Goals (Out of Scope)
- No complicated session tracking or buying inventory.
- No payment gateway integrations.
- Hardcoded admin for now (no complex role systems).
- No complex authentication (simple database pulling / basic login).

## Success Criteria
- [ ] Admin can add a "Payment Received" entry.
- [ ] Admin can select players and add a "Game Deduction".
- [ ] Everyone sees their correct, updated balance instantly.
