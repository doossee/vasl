# Tasks

## 1. Offline city selection and foreground location (#73, backend: sisharpchi)

- [x] 1.1 Contract PR (`Part of #73`): add the exact model and interface from design.md, provider, fake and shared contract suite. Write and run the fake contract tests first for manual search with denied access, permission and location outcomes, read-only suggestions, and confirmed selection. Merge before #30 starts against the fake.
- [x] 1.2 Add the deterministic offline catalog and its attribution. Test the source filter, ID deduplication, schema validation, matching, deterministic order, and an airplane-mode search for a bundled city.
- [x] 1.3 Write the repository and adapter tests first for the device permission outcomes, disabled location, missing fix, nearest/same city, explicit permission requests, invalid IDs, first use, cancel and confirm. Reuse the fake contract suite for the real repository and include a fresh repository instance on the same underlying storage to verify both post-cancel and post-confirm persistence. Assert the saved payload contains only the city ID.
- [x] 1.4 Implement the local repository and foreground location adapter, then bind them to the provider. Run the shared tests and app checks. Check Android's merged release manifest, run the foreground location scenario on Android, and verify an iOS build without signing. Record any required device follow-up on #73.

## 2. Prayer city picker and travel confirmation (#30, frontend: NodirbekXaydarov)

- [x] 2.1 Write and run failing widget tests with `prayerLocationRepositoryProvider` overrides for offline `tash` lookup with denied and disabled location, permission requests only after tapping the location action, and restored Tashkent selection with zone `Asia/Tashkent`. Build the picker with manual search, localized permission states, accessible controls, and empty and error states.
- [x] 2.2 Write and run failing widget tests for the startup and foreground checks. With Tashkent saved and Samarkand suggested, cancelling preserves Tashkent on reopen and confirming restores Samarkand on reopen. Cover no fix, the nearest city already selected, and a first Tashkent suggestion without a saved city. Connect the lifecycle and show the confirmation without persisting a suggestion until it is selected.
- [ ] 2.3 Verify offline search and foreground permission on Android. Check the UI in both themes and all four locales, including large text and accessible action labels. Capture screenshots and record device results and any outstanding platform checks.
