import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vasl/app.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/repositories/settings_repository.dart';
import 'package:vasl/domain/models/prayer_journal.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

import '../test/data/repositories/prayer_location_repository_contract.dart'
    show tashkent;
import '../testing/fakes/fake_clock.dart';
import '../testing/fakes/fake_prayer_journal_repository.dart';
import '../testing/fakes/fake_prayer_location_repository.dart';
import '../testing/fakes/fake_prayer_repository.dart';
import '../testing/fakes/fake_settings_repository.dart';
import '../testing/fakes/fake_zikr_repository.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const capture = bool.fromEnvironment('VASL_PRAYER_JOURNAL_SCREENSHOTS');
  if (capture) {
    binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.onlyPumps;
  }

  testWidgets('Android shows the seven-day prayer overview', (tester) async {
    final today = DateTime.utc(2026, 12, 7);
    final clock = FakeClock(DateTime.utc(2026, 12, 7, 14));
    final timetable = FakePrayerRepository((date, _) {
      final day = date ?? today;
      return PrayerTimetable(
        city: tashkent,
        date: day,
        entries: {
          PrayerTime.fajr: DateTime.utc(2026, 12, 7, 1, 10),
          PrayerTime.sunrise: DateTime.utc(2026, 12, 7, 2, 29),
          PrayerTime.dhuhr: DateTime.utc(2026, 12, 7, 7, 19),
          PrayerTime.asr: DateTime.utc(2026, 12, 7, 10, 12),
          PrayerTime.maghrib: DateTime.utc(2026, 12, 7, 11, 57),
          PrayerTime.isha: DateTime.utc(2026, 12, 7, 13, 15),
        },
      );
    });
    final journal = FakePrayerJournalRepository(
      clock: clock.call,
      timetable: timetable,
    );
    for (final prayer in obligatoryPrayers) {
      await journal.savePrayer(
        DateTime.utc(2026, 12, 3),
        prayer,
        PrayerMark.onTime,
      );
    }
    await journal.saveExemption(
      DateTime.utc(2026, 12, 4),
      lastExemptDay: DateTime.utc(2026, 12, 5),
    );
    await journal.savePrayer(
      DateTime.utc(2026, 12, 6),
      PrayerTime.fajr,
      PrayerMark.missed,
    );
    await journal.savePrayer(
      DateTime.utc(2026, 12, 6),
      PrayerTime.dhuhr,
      PrayerMark.late,
    );
    await journal.savePrayer(
      DateTime.utc(2026, 12, 6),
      PrayerTime.asr,
      PrayerMark.onTime,
    );
    await journal.savePrayer(
      DateTime.utc(2026, 12, 6),
      PrayerTime.maghrib,
      PrayerMark.onTime,
    );
    await journal.savePrayer(today, PrayerTime.fajr, PrayerMark.onTime);
    final location = FakePrayerLocationRepository(cities: [tashkent]);
    await location.selectCity(tashkent.id);

    Future<void> screenshot(String name) async {
      if (!capture) return;
      await tester.pump();
      await binding.takeScreenshot(name);
    }

    Future<void> press(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    if (capture) await binding.convertFlutterSurfaceToImage();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clockProvider.overrideWithValue(clock.call),
          prayerLocationRepositoryProvider.overrideWithValue(location),
          prayerRepositoryProvider.overrideWithValue(timetable),
          prayerJournalRepositoryProvider.overrideWithValue(journal),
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
    await press(find.byKey(const Key('prayer-journal')));

    final week = find.text('Seven-day overview');
    await tester.ensureVisible(week);
    await tester.pumpAndSettle();
    expect(find.text('0 of 5'), findsNWidgets(2));
    expect(find.text('5 of 5'), findsOneWidget);
    expect(find.text('Exempt'), findsNWidgets(2));
    expect(find.text('3 of 5'), findsOneWidget);
    expect(find.text('1 of 5'), findsOneWidget);
    expect(find.text('Day streak: 1 day'), findsOneWidget);
    await screenshot('47-prayer-week');
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
