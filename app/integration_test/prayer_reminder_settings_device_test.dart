import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vasl/app.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/repositories/settings_repository.dart';
import 'package:vasl/domain/models/prayer_reminder.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

import '../test/data/repositories/prayer_location_repository_contract.dart'
    show tashkent;
import '../testing/fakes/fake_prayer_location_repository.dart';
import '../testing/fakes/fake_prayer_reminders.dart';
import '../testing/fakes/fake_prayer_repository.dart';
import '../testing/fakes/fake_settings_repository.dart';
import '../testing/fakes/fake_zikr_repository.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const capture = bool.fromEnvironment(
    'VASL_PRAYER_REMINDER_SETTINGS_SCREENSHOTS',
  );
  if (capture) {
    binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  }

  testWidgets(
    'Android reminder settings stay editable when fake delivery is disabled',
    (tester) async {
      final date = DateTime.utc(2026, 12, 7);
      final location = FakePrayerLocationRepository(cities: [tashkent]);
      await location.selectCity(tashkent.id);
      final timetable = PrayerTimetable(
        city: tashkent,
        date: date,
        entries: {
          PrayerTime.fajr: DateTime.utc(2026, 12, 7, 1, 10),
          PrayerTime.sunrise: DateTime.utc(2026, 12, 7, 2, 29),
          PrayerTime.dhuhr: DateTime.utc(2026, 12, 7, 7, 19),
          PrayerTime.asr: DateTime.utc(2026, 12, 7, 10, 12),
          PrayerTime.maghrib: DateTime.utc(2026, 12, 7, 11, 57),
          PrayerTime.isha: DateTime.utc(2026, 12, 7, 13, 15),
        },
      );
      // No platform permissions or notification scheduling are exercised.
      final reminders = FakePrayerReminders(
        currentStatus: (
          supported: true,
          notificationsAllowed: true,
          exactAlarmsAllowed: false,
          batteryRestricted: true,
        ),
      );

      Future<void> screenshot(String name) async {
        if (!capture) return;
        await tester.pump();
        await binding.takeScreenshot(name);
      }

      if (capture) await binding.convertFlutterSurfaceToImage();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            clockProvider.overrideWithValue(() => date),
            prayerLocationRepositoryProvider.overrideWithValue(location),
            prayerRepositoryProvider.overrideWithValue(
              FakePrayerRepository((_, _) => timetable),
            ),
            prayerRemindersProvider.overrideWithValue(reminders),
            settingsRepositoryProvider.overrideWithValue(
              FakeSettingsRepository(
                const StoredSettings(localeTag: 'en', themeMode: 'light'),
              ),
            ),
            zikrRepositoryProvider.overrideWithValue(FakeZikrRepository()),
          ],
          child: const VaslApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('tab-2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('prayer-reminders')));
      await tester.pumpAndSettle();

      Finder row(PrayerTime prayer) =>
          find.byKey(Key('prayer-reminder-${prayer.name}'));
      Finder modeLabel(PrayerTime prayer, String label) =>
          find.descendant(of: row(prayer), matching: find.text(label));

      final obligatory = PrayerTime.values.where(
        (prayer) => prayer != PrayerTime.sunrise,
      );
      final disabled = find.text('Reminder delivery is disabled.');
      final recover = find.text('Open exact alarm settings');
      expect(disabled, findsOneWidget);
      expect(find.text('Notifications allowed'), findsOneWidget);
      expect(find.text('Exact alarms not allowed'), findsOneWidget);
      expect(find.text('Battery restrictions active'), findsOneWidget);

      for (final prayer in obligatory) {
        await tester.scrollUntilVisible(row(prayer), 120);
        expect(modeLabel(prayer, 'Off'), findsOneWidget);
      }
      expect(row(PrayerTime.sunrise), findsNothing);
      await tester.pumpAndSettle();
      await screenshot('51-prayer-reminders-all-off');

      await tester.scrollUntilVisible(row(PrayerTime.fajr), -120);
      await tester.tap(row(PrayerTime.fajr));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(SimpleDialog),
          matching: find.text('Vibration'),
        ),
      );
      await tester.pumpAndSettle();

      for (final prayer in obligatory) {
        final isFajr = prayer == PrayerTime.fajr;
        final saved = await reminders.loadPreference(prayer);
        expect(
          saved.mode,
          isFajr ? PrayerReminderMode.vibration : PrayerReminderMode.off,
        );
        expect(saved.leadTime, Duration.zero);
        await tester.scrollUntilVisible(row(prayer), 120);
        expect(modeLabel(prayer, isFajr ? 'Vibration' : 'Off'), findsOneWidget);
      }
      await tester.scrollUntilVisible(disabled, -120);
      await tester.pumpAndSettle();
      expect(disabled.hitTestable(), findsOneWidget);
      expect(recover.hitTestable(), findsOneWidget);
      await screenshot('51-prayer-reminders-delivery-disabled');

      await tester.tap(recover);
      await tester.pumpAndSettle();
      expect(reminders.lastRecovery, PrayerReminderRecovery.exactAlarms);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
