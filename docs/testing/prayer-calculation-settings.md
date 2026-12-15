# Verify prayer calculation settings

Run the app-shell widget tests from `app/`.

```sh
flutter test test/ui/prayer/widgets/prayer_calculation_settings_test.dart
```

The fixed 2026-12-07 test opens Tashkent's bundled Muslim Board row at 15:13 local time. Saving a +2 minute Asr offset moves Asr from 15:12 to 15:14 and changes the next prayer from Maghrib to Asr. Cancelling a draft leaves 15:12 in place. Confirming the Samarkand travel suggestion after saving the offset uses the bundled Samarkand row with Asr at 15:29. The tests also cover validation, retry, localization and screens at 320 × 568 dp with 2× text.

## Android device or emulator

1. Go offline and open **Prayer**. If needed, choose **Tashkent** using offline city search.
2. Note the Asr time, scroll to **Calculation settings** near **Hijri correction**, and review the active options. Enter `2` for the Asr offset and tap **Cancel**. Reopen the editor and confirm the prior value and prayer time are intact.
3. Enter `2` again and tap **Save**. The Asr row should move two minutes from its unadjusted time. Reopen the editor and check it shows `+2`. Try `61` and check that a field error keeps the saved value intact. A blank twilight angle uses the current method's preset.
4. With foreground location enabled, background the app and move the device fix to Samarkand. On an emulator use `adb emu geo fix 66.96445 39.65456`. Resume the app and cancel the city suggestion. Check that Tashkent and its adjusted time are still shown.
5. Present the Samarkand suggestion again and confirm it. Check the city and its timetable, then reopen the editor to verify the Asr offset remains `+2`.

For the emulator check, use a release-mode APK. In Flutter debug mode, an existing Riverpod circular-dependency check in the shared prayer-service refresh can report a save error after the city or calculation settings have already persisted.

## Verification record

The Android 16 emulator ran a release build with airplane mode on and Wi-Fi off. On 2026-12-15, cancelling the draft kept Tashkent's Asr at 15:14. Saving +2 minutes moved Asr to 15:16, and reopening showed +2. The editor rejected a 61-minute offset and retained the saved result.

With Samarkand injected through the Android GPS test provider, cancelling the suggestion kept Tashkent and Asr at 15:16. Confirming switched to Samarkand, displayed Asr at 15:30, and preserved the +2 offset. Screenshots were captured in light and dark mode.
