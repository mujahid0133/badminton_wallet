# ROADMAP.md

> **Current Phase**: Not started
> **Milestone**: v1.0

## Must-Haves (from SPEC)
- [ ] Email/Password Authentication & User Modeling
- [ ] Dashboard with Player List & Balances
- [ ] Add Shuttle Flow (multi-select, auto-split, deduction, history)
- [ ] Top-up Flow (Admin only)
- [ ] Transaction History View

## Phases

### Phase 1: Foundation (Flutter + Firebase Setup)
**Status**: ⬜ Not Started
**Objective**: Scaffold the Flutter project (`com.badminton.shuttlewallet`), connect to Firebase, and set up basic authentication (Email/Password) along with Riverpod state management logic.

### Phase 2: Data Models & Core Services
**Status**: ⬜ Not Started
**Objective**: Build out the Firestore schemas, models (User, Shuttle, Transaction), and services to fetch users, update balances, and create shuttle deductions/top-ups.

### Phase 3: Admin Features (Shuttle & Top-up)
**Status**: ⬜ Not Started
**Objective**: Build the "Add Shuttle" multi-select UI, implement the auto-split/deduct logic, and build the "Top-up" flow for the hardcoded admin.

### Phase 4: Player Views & Polish
**Status**: ⬜ Not Started
**Objective**: Create the dashboard for Players, displaying balances (with negative UI warning) and transaction histories. Ensure speed and design meet the PRD guidelines.
