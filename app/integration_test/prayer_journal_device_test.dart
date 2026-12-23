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

  testWidgets('Android records and corrects a past prayer status', (
    tester,
  ) async {
    final today = DateTime.utc(2026, 12, 7);
    final yesterday = DateTime.utc(2026, 12, 6);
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
    await journal.savePrayer(yesterday, PrayerTime.fajr, PrayerMark.missed);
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

    Finder row(PrayerTime prayer) =>
        find.byKey(Key('prayer-journal-${prayer.name}'));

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

    expect(find.text('Prayer journal'), findsOneWidget);
    expect(find.text('Monday, December 7, 2026'), findsOneWidget);
    for (final prayer in obligatoryPrayers) {
      expect(
        find.descendant(of: row(prayer), matching: find.text('Not recorded')),
        findsOneWidget,
      );
    }
    await screenshot('46-prayer-journal');

    await press(find.byKey(const Key('prayer-journal-previous-day')));
    expect(find.text('Sunday, December 6, 2026'), findsOneWidget);
    expect(
      find.descendant(of: row(PrayerTime.fajr), matching: find.text('Missed')),
      findsOneWidget,
    );
    await press(row(PrayerTime.fajr));
    expect(find.byType(SimpleDialog), findsOneWidget);
    await screenshot('46-prayer-journal-status-dialog');
    await press(
      find.descendant(
        of: find.byType(SimpleDialog),
        matching: find.text('Late'),
      ),
    );
    expect(
      find.descendant(of: row(PrayerTime.fajr), matching: find.text('Late')),
      findsOneWidget,
    );
    await screenshot('46-prayer-journal-corrected');

    expect(
      (await journal.loadDay(yesterday)).marks[PrayerTime.fajr],
      PrayerMark.late,
    );
    expect((await journal.loadDay(today)).marks, isEmpty);
    await press(find.byKey(const Key('prayer-journal-today')));
    expect(find.text('Monday, December 7, 2026'), findsOneWidget);
    expect(
      find.descendant(of: row(PrayerTime.fajr), matching: find.text('Late')),
      findsNothing,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
