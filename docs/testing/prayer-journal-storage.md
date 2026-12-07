# Prayer journal storage verification

The prayer journal shares the existing `AppDatabase` with zikr. SQLite stores one authenticated ciphertext for the journal. Dates, prayer marks, exemption intervals and missed-fast reasons are inside that payload. Zikr keeps its existing storage and backup behavior.

Android protects the journal key with Android Keystore. iOS uses Keychain with `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`. An OS backup or transfer can carry the encrypted SQLite payload. A different device without the matching key opens an empty journal and may start a new one. Authentication failures with the matching key surface as errors.

## Automated checks

- The shared repository suite covers daily corrections, an exemption boundary, streak recalculation and an idempotent make-up undo. The Drift tests also close and reopen a file, verify concurrent writes and exercise the missing-key path.
- The schema upgrade test verifies existing sessions, taps and custom sequences survive the migration from version 1.
- Run `flutter test integration_test/prayer_journal_protection_device_test.dart -d <device>` to exercise the native implementation on Android or iOS. The test verifies encryption, decryption and rejection of altered ciphertext.

## Backup and device transfer

On each OS, use synthetic test records and current builds on two test phones. Never reset a personal phone for this check.

1. On the source phone, mark Fajr on December 6, 2026 as late, start a two-day exemption on December 4, 2026 and record a missed fast for March 5, 2026 without a reason. Record one zikr tap.
2. Reopen the app on the source. Verify the three journal records and the zikr tap are present.
3. Run both the OS backup-and-restore flow and its direct device transfer flow, with the destination using a distinct device key. Verify that the destination has none of the three journal records. Record what the OS restored for zikr and verify that the source still has its entire journal.
4. Create a synthetic journal entry on the destination and reopen. Verify that only the new destination entry appears.
5. Record the two OS versions, which transfer flow ran and the source and destination results in #74.

The platform integration test exercises the encryption channel. Step 3 needs the actual OS transfer flows.
