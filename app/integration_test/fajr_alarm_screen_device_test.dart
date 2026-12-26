import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vasl/app.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/repositories/settings_repository.dart';
import 'package:vasl/domain/models/fajr_alarm.dart';
import 'package:vasl/domain/models/prayer_reminder.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';
import 'package:vasl/ui/prayer/view_models/prayer_location_view_model.dart';
import 'package:vasl/ui/settings/view_models/settings_view_model.dart';

import '../test/data/repositories/prayer_location_repository_contract.dart'
    show samarkand, tashkent;
import '../testing/fakes/fake_fajr_alarm.dart';
import '../testing/fakes/fake_prayer_location_repository.dart';
import '../testing/fakes/fake_prayer_repository.dart';
import '../testing/fakes/fake_settings_repository.dart';
import '../testing/fakes/fake_zikr_repository.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const capture = bool.fromEnvironment('VASL_FAJR_ALARM_SCREENSHOTS');
  if (capture) {
    binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  }

  testWidgets(
    'previews, enables, disables and refreshes the Fajr alarm on device',
    (tester) async {
      final now = DateTime.utc(2026, 12, 7, 1);
      final today = DateTime.utc(2026, 12, 7);
      final location = FakePrayerLocationRepository(
        cities: [tashkent, samarkand],
      );
      await location.selectCity(tashkent.id);
      final windows = <FajrAlarmWindow>[
        (
          fajr: DateTime.utc(2026, 12, 7, 1, 30),
          sunrise: DateTime.utc(2026, 12, 7, 2),
        ),
        (
          fajr: DateTime.utc(2026, 12, 8, 1, 35),
          sunrise: DateTime.utc(2026, 12, 8, 2, 10),
        ),
      ];
      final alarm = FakeFajrAlarm(clock: () => now, windows: () => windows);

      Future<void> screenshot(String name) async {
        if (!capture) return;
        await tester.pump();
        await binding.takeScreenshot(name);
      }

      Future<void> openAlarm() async {
        await tester.tap(find.byKey(const Key('tab-2')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('fajr-alarm')));
        await tester.pumpAndSettle();
      }

      if (capture) await binding.convertFlutterSurfaceToImage();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            clockProvider.overrideWithValue(() => now),
            prayerLocationRepositoryProvider.overrideWithValue(location),
            prayerRepositoryProvider.overrideWithValue(
              FakePrayerRepository((date, _) {
                final window = windows.firstOrNull;
                return PrayerTimetable(
                  city: tashkent,
                  date: date ?? today,
                  entries: {
                    PrayerTime.fajr: ?window?.fajr,
                    PrayerTime.sunrise: ?window?.sunrise,
                  },
                );
              }),
            ),
            fajrAlarmProvider.overrideWithValue(alarm),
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
      final container = ProviderScope.containerOf(
        tester.element(find.byType(VaslApp)),
      );
      await container.read(appSettingsProvider.notifier).loaded;
      await tester.pumpAndSettle();
      await openAlarm();

      expect(find.text('Fajr alarm'), findsOneWidget);
      expect(find.text('06:40'), findsOneWidget);
      expect(find.text('06:30'), findsOneWidget);
      expect(find.text('07:00'), findsOneWidget);
      expect(find.text('10 minutes after Fajr'), findsOneWidget);
      expect(
        find.text("Today's window: up to 29 minutes after Fajr."),
        findsOneWidget,
      );
      expect(alarm.pending, isNull);
      await screenshot('54-fajr-alarm-preview');

      await tester.tap(find.byKey(const Key('fajr-alarm-enabled')));
      await tester.pumpAndSettle();
      expect(alarm.pending, DateTime.utc(2026, 12, 7, 1, 40));

      await tester.tap(find.byKey(const Key('fajr-alarm-enabled')));
      await tester.pumpAndSettle();
      expect(alarm.pending, isNull);
      expect(find.text('06:40'), findsOneWidget);

      await alarm.save(
        const FajrAlarmPreference(enabled: true, offsetMinutes: 30),
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('fajr-alarm')));
      await tester.pumpAndSettle();

      expect(find.text('07:05'), findsOneWidget);
      expect(find.text('Tuesday, December 8, 2026'), findsOneWidget);
      expect(find.text('06:35'), findsOneWidget);
      expect(find.text('07:10'), findsOneWidget);
      expect(find.text('30 minutes after Fajr'), findsOneWidget);
      expect(alarm.pending, DateTime.utc(2026, 12, 8, 2, 5));
      await screenshot('54-fajr-alarm-next-day');

      await tester.pageBack();
      await tester.pumpAndSettle();
      windows
        ..clear()
        ..addAll([
          (
            fajr: DateTime.utc(2026, 12, 7, 1, 45),
            sunrise: DateTime.utc(2026, 12, 7, 2, 30),
          ),
          (
            fajr: DateTime.utc(2026, 12, 8, 1, 45),
            sunrise: DateTime.utc(2026, 12, 8, 2, 30),
          ),
        ]);
      await container
          .read(prayerLocationViewModelProvider.notifier)
          .select(samarkand);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('fajr-alarm')));
      await tester.pumpAndSettle();

      expect(find.text('07:15'), findsOneWidget);
      expect(find.text('06:45'), findsOneWidget);
      expect(find.text('07:30'), findsOneWidget);
      expect(alarm.pending, DateTime.utc(2026, 12, 7, 2, 15));

      await tester.pageBack();
      await tester.pumpAndSettle();
      alarm.block = FajrAlarmBlock.exactAlarms;
      await tester.tap(find.byKey(const Key('fajr-alarm')));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Exact alarms are not allowed, so the wake-up alarm cannot be '
          'scheduled.',
        ),
        findsOneWidget,
      );
      expect(find.text('Open exact alarm settings'), findsOneWidget);
      await screenshot('54-fajr-alarm-permission-blocked');

      await tester.tap(find.text('Open exact alarm settings'));
      await tester.pumpAndSettle();
      expect(alarm.openedSettings, PrayerReminderRecovery.exactAlarms);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
