# SPEC.md — Project Specification

> **Status**: `FINALIZED`

## Vision
The Shuttle Wallet System is a fast, simple mobile application to manage shared sports expenses using a prepaid wallet and usage-based deduction model, ensuring fair cost distribution based on actual shuttle usage per session without manual money collection.

## Goals
1. Auto-deduct shuttle costs from players based strictly on their selection per shuttle.
2. Provide real-time, transparent balance visibility for all players to eliminate disputes.
3. Keep the shuttle entry process under 5 seconds with zero complex data entry.

## Non-Goals (Out of Scope)
- Push notifications
- Payment gateway integrations (Easypaisa/JazzCash)
- Complex session or split customization analytics
- Offline sync optimization (relying on default Firestore cache is fine)
- Advanced Authentication (Start with simple Email/Password; Admin is hardcoded)

## Users
- **Admin**: An organizer (hardcoded for MVP) who curates the session, adds shuttle usage, selects players, and tops up balances.
- **Player**: A participant who can log in to view their balance, top-ups, and shuttle deductions.

## Constraints
- **Technical**: Flutter for frontend (iOS/Android), Firebase for Auth & Firestore for data. Package name must be `com.badminton.shuttlewallet`.
- **Scope**: Must remain strictly within MVP bounds (no feature creep).
- **UX**: Shuttle entry must take < 5 seconds and involve multi-selection. The app must never block operations for negative balances; instead, it should visually indicate (e.g., in red) balances below Rs. 0.

## Success Criteria
- [ ] Admin can add a shuttle and select players in under 5 seconds.
- [ ] Users can view their correct usage-based deduction per shuttle.
- [ ] Admin can top-up user balances.
- [ ] System accurately displays transaction history and visually warns on negative balances (no blocking).
