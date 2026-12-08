# Prayer journal storage verification

The prayer journal shares the existing `AppDatabase` with zikr. SQLite stores one authenticated ciphertext for the journal. Dates, prayer marks, exemption intervals and missed-fast reasons are inside that payload. Zikr keeps its existing storage and backup behavior.

Android protects the journal key with Android Keystore. iOS uses Keychain with `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`. An OS backup or transfer can carry the encrypted SQLite payload. A different device without the matching key opens an empty journal and may start a new one. Authentication failures with the matching key surface as errors.

## Automated checks

- The shared repository suite covers daily corrections, an exemption boundary, streak recalculation and an idempotent make-up undo. The Drift tests also close and reopen a file, verify concurrent writes and exercise the missing-key path.
- The schema upgrade test verifies existing sessions, taps and custom sequences survive the migration from version 1.
- Run `flutter test integration_test/prayer_journal_protection_device_test.dart -d <device>` to exercise the native implementation on Android or iOS. The test verifies encryption, decryption and rejection of altered ciphertext.

## Backup and device transfer

On each OS, use synthetic test records and current builds on two test phones. Never reset a personal phone for this check.

Use the device test's fixture phases, so this procedure also works before the journal screens ship. Run each phase with a fresh invocation and keep the app installed so its local state survives.

```sh
flutter test --no-uninstall integration_test/prayer_journal_protection_device_test.dart \
  -d <device> --dart-define=VASL_JOURNAL_TRANSFER_PHASE=<phase>
```

1. Run `seed` on the source phone. It records Fajr on December 6, 2026 as late, a two-day exemption starting December 4, 2026 and one missed fast for March 5, 2026 without a reason. Record one zikr tap with the normal app.
2. Run `source` after reopening on the same phone. Verify the zikr tap remains visible in the app.
3. Run the OS backup-and-restore flow on the two phones. Run `destination` on the phone that received the backup. It checks that the source journal is absent and adds a different test entry on the destination. Run `destination-reopen` to check that only the new test entry survived reopening.
4. Repeat step 3 using direct device transfer and a clean destination on that OS. Run `source` again on the original phone.
5. Record versions, transfer mode, phase output and what the OS restored for zikr in #74.

The default device test exercises the encryption channel. Steps 3 and 4 need the actual OS transfer flows.
