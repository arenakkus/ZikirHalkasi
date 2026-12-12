# Spark integration

Default deployment must not require Cloud Functions or billing. Existing server modules remain reference implementations, not active services.

## Required before enabling real accounts
- Review age eligibility, privacy and special-category data handling; no real personal data in prototype tests.
- Use Firebase Auth and Firestore emulator with synthetic accounts first.
- Default deny; public directory documents must not expose member identities.
- Private membership and invitation redemption must be atomic and verified by rules.
- Claim transactions must require active membership, accepted current week, unclaimed task and consistent personal ledger.
- Completion must be restricted to the task holder and preserve aggregate counters atomically.
- Test concurrent claims, cross-account reads, forged membership, private directory access and archived groups.
- No local fake shared groups or task claims.
- Weekly rollover, allocation, deletion and notifications remain disabled until equivalent trusted processing is designed and verified.
- No billing upgrade, service-account keys in repository, or unrestricted Firestore rules.

## Acceptance
Two synthetic accounts on separate devices see the same public group; second account joins and accepts the week; concurrent claims for the same cüz produce exactly one success; nonmembers cannot claim; private groups do not appear in directory. Verify emulator rules and Android build before any controlled live pilot.
