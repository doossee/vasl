# Prayer city picker verification

Run the widget suite from `app/`.

```sh
flutter test test/ui/prayer/widgets/prayer_city_picker_test.dart
```

## Android device or emulator

Start with a test install and location permission unset.

1. Open Vasl and go to **Settings → Prayer city**. On first launch, the app should leave the Android permission dialog closed.
2. Tap **Use my location** and choose **Don't allow**. Enable airplane mode with Wi-Fi off. Search for `tash`, then select **Tashkent**. Force-stop and reopen Vasl. Confirm the Settings row still shows Tashkent.
3. With device location switched off, reopen the picker. Confirm it explains how to enable device location and still finds Tashkent through manual search.
4. Turn location on. Allow access while using the app and supply a fix at the Tashkent catalog center. On an emulator, run `adb emu geo fix 69.21627 41.26465`. With Tashkent already selected, the app should offer no change.
5. Put Vasl in the background, supply a Samarkand fix with `adb emu geo fix 66.96445 39.65456`, and reopen it. Confirm it offers Samarkand and shows Tashkent as the current city. Tap **Cancel**. Check that Settings still shows Tashkent after a restart. If the suggestion reappears at startup because the device is still near Samarkand, dismiss it again.
6. Bring Vasl to the foreground with the same Samarkand fix. Tap **Use this city**. Force-stop and reopen Vasl. Confirm Settings shows Samarkand and the app offers no change while still near Samarkand.

## Verification record

The Android 16 emulator opened Vasl without a permission dialog and showed the system permission prompt after **Use my location** was tapped. The debug APK built successfully. The emulator then stopped rendering, reported that System UI was unresponsive, and disconnected from ADB after cold-boot retries.

Steps 2–6 still need device verification. The widget tests cover denied and disabled location, Tashkent selection on reopening, and both outcomes of the Samarkand suggestion with a provider override. Review screenshots were rendered with that fake. The iOS build was unavailable on the Windows host.
