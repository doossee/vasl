# Prayer calculation settings editor

## Entry and ownership

Add the calculation settings action to the Prayer tab in `app/lib/ui/prayer/widgets/prayer_timetable_screen.dart`, next to Hijri correction. Keep the existing city selection recovery when the timetable has no confirmed city. Open `PrayerCalculationSettingsScreen` in `app/lib/ui/prayer/widgets/prayer_calculation_settings_screen.dart` with the active settings. Use a scrollable form so every control and action is reachable at 320 × 568 dp and 2× text.

```dart
class PrayerCalculationSettingsScreen extends StatefulWidget {
  const PrayerCalculationSettingsScreen({
    super.key,
    required this.settings,
    required this.onSave,
  });

  final PrayerCalculationSettings settings;
  final Future<bool> Function(PrayerCalculationSettings) onSave;
}
```

NodirbekXaydarov owns the widgets, view model, four ARBs and tests. Use Vasl theme roles, tokens and localized control labels, units and validation messages. Reuse the timetable's localized names for all six offset fields. Each field and action has a readable accessibility label.

## Draft, save and refresh

Show the stored method and Asr rule. The high-latitude choice includes the optional preset default and the three rules from the contract. Blank angle fields use the active method's values. Empty or zero offsets mean zero minutes. Accept finite decimal angles from 12° to 20° inclusive and signed whole-minute offsets from −60 to +60 inclusive. Accept a locale's decimal separator and a decimal point for angle input. These editor bounds cover the 12° France convention documented by [Adhan Dart](https://pub.dev/packages/adhan_dart) and the 20° Singapore Fajr preset documented by [Adhan](https://pub.dev/documentation/adhan/latest/index.html#calculationmethod). The one-hour offset bound leaves room for local corrections while catching large accidental entries. Show field-level errors and skip the write until all fields are valid.

Keep form edits local until Save. Cancel and system Back discard the draft without calling the repository. Keep the form open on a save error. While saving, prevent a second submission and prevent closing the editor.

Add `Future<bool> saveCalculationSettings(PrayerCalculationSettings draft)` to `PrayerTimetableViewModel` in `app/lib/ui/prayer/view_models/prayer_timetable_view_model.dart`. Use `prayerRepositoryProvider` and preserve the current Hijri correction when building the replacement. Serialize writes with the existing Hijri correction flow. A successful save returns true and reloads the current timetable view without changing its selected date. A repository error returns false and reloads the persisted state, since the repository may report an error after persisting settings during dependent prayer service refresh. A timetable load error uses the existing retry flow.

Prayer settings apply to the confirmed city. Reuse the existing city confirmation and provider refresh from #30 and #32 when a foreground fix suggests Samarkand. Cancelling the suggestion keeps the Tashkent timetable and its saved settings. Confirming uses Samarkand and applies the same saved settings to its timetable.

## Verification

Write app-shell widget tests first in `app/test/ui/prayer/widgets/prayer_calculation_settings_test.dart`. Use the timetable and location provider fixtures and injected clock. Use the published source rows already bundled by #31 for the Tashkent and Samarkand acceptance cases. Verify input validation, cancellation, storage errors, confirmed travel, four locales, both themes and large text. Capture Android screenshots and record the verification steps in `docs/testing/prayer-calculation-settings.md`.
