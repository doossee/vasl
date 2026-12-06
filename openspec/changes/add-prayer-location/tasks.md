# Tasks

## 1. Offline city selection and foreground location (#73, backend: sisharpchi)

- [x] 1.1 Contract PR (`Part of #73`): add the exact model and interface from design.md, provider, fake and shared contract suite. Write and run the fake contract tests first for manual search with denied access, permission and location outcomes, read-only suggestions, and confirmed selection. Merge before #30 starts against the fake.
- [ ] 1.2 Add the deterministic offline catalog and its attribution. Test the source filter, ID deduplication, schema validation, matching, deterministic order, and an airplane-mode search for a bundled city.
- [x] 1.3 Write the repository and adapter tests first for the device permission outcomes, disabled location, missing fix, nearest/same city, explicit permission requests, invalid IDs, first use, cancel and confirm. Reuse the fake contract suite for the real repository and include a fresh repository instance on the same underlying storage to verify both post-cancel and post-confirm persistence. Assert the saved payload contains only the city ID.
- [ ] 1.4 Implement the local repository and foreground location adapter, then bind them to the provider. Run the shared tests and app checks. Check Android's merged release manifest, run the foreground location scenario on Android, and verify an iOS build without signing. Record any required device follow-up on #73.
