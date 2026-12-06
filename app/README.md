# Vasl Flutter app

## Set up the SDKs

Install Flutter 3.50.1 stable, JDK 17, Android SDK Platform 36, and NDK
28.2.13676358. On Windows, add the Flutter SDK's `bin` directory to `PATH`.
If Flutter detects a different JDK, set the JDK 17 directory with
`flutter config --jdk-dir "<JDK 17 directory>"`. Run `flutter doctor` and verify
that both Flutter and the Android toolchain pass.

## Run on Android

Start an Android emulator or connect an Android device with USB debugging
enabled. Run these commands from the repository root.

```sh
cd app
flutter pub get
flutter devices
flutter run
```

If Flutter lists several devices, choose one with `flutter run -d <device-id>`.

## Build for iOS

On macOS with Xcode 26.1.1 or newer, run from `app/`. The build flag
compiles the location plugin with foreground-only authorization support.

```sh
BYPASS_PERMISSION_LOCATION_ALWAYS=1 flutter build ios --no-codesign
```

## Run the checks

Run these commands from `app/`.

```sh
dart format .
flutter analyze
flutter test
```

The architecture test checks imports between the domain, data, and UI layers.
The startup test checks that the app displays the Vasl wordmark.

## Regenerate code

After changing an ARB file or adding a Drift schema, run these commands from
`app/` and commit the generated outputs.

```sh
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
```

Run the checks again after regeneration.
