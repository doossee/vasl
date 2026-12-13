import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vasl/app.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/repositories/settings_repository.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

import '../../../../testing/fakes/fake_clock.dart';
import '../../../../testing/fakes/fake_prayer_location_repository.dart';
import '../../../../testing/fakes/fake_prayer_repository.dart';
import '../../../../testing/fakes/fake_settings_repository.dart';
import '../../../../testing/fakes/fake_zikr_repository.dart';
import '../../../data/repositories/prayer_location_repository_contract.dart'
    show tashkent;

final _today = DateTime.utc(2026, 12, 6);

PrayerTimetable _fixture(DateTime date) {
  // UTC instants from the approved timetable scenarios in #31.
  final firstDay = date == _today;
  return PrayerTimetable(
    city: tashkent,
    date: date,
    entries: {
      PrayerTime.sunrise: firstDay
          ? DateTime.utc(2026, 12, 6, 2, 34)
          : DateTime.utc(2026, 12, 7, 2, 30),
    },
    additionalTimes: firstDay
        ? (
            duha: DateTime.utc(2026, 12, 6, 2, 49),
            middleOfNight: DateTime.utc(2026, 12, 6, 18, 33, 30),
            lastThird: DateTime.utc(2026, 12, 6, 20, 45, 40),
          )
        : null,
  );
}

Future<void> _openPrayer(
  WidgetTester tester,
  FakePrayerRepository repository, {
  String locale = 'en',
  String theme = 'light',
}) async {
  final location = FakePrayerLocationRepository(cities: [tashkent]);
  await location.selectCity(tashkent.id);
  final clock = FakeClock(DateTime.utc(2026, 12, 6, 13, 16));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(clock.call),
        prayerRepositoryProvider.overrideWithValue(repository),
        prayerLocationRepositoryProvider.overrideWithValue(location),
        settingsRepositoryProvider.overrideWithValue(
          FakeSettingsRepository(
            StoredSettings(localeTag: locale, themeMode: theme),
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
}

Finder get _section => find.byKey(const Key('prayer-additional-times'));

void main() {
  testWidgets('shows the reviewed times and the following local date', (
    tester,
  ) async {
    await _openPrayer(
      tester,
      FakePrayerRepository((date, _) => _fixture(date ?? _today)),
    );

    expect(find.text('Sunrise'), findsOneWidget);
    expect(find.text('07:34'), findsOneWidget);
    expect(find.text('07:49'), findsOneWidget);
    expect(find.text('23:33'), findsOneWidget);
    expect(find.text('01:45 · Mon, Dec 7'), findsOneWidget);
  });

  testWidgets('browsing to a date with missing times keeps the sunrise row', (
    tester,
  ) async {
    await _openPrayer(
      tester,
      FakePrayerRepository((date, _) => _fixture(date ?? _today)),
    );
    await tester.tap(find.byKey(const Key('prayer-next-date')));
    await tester.pumpAndSettle();

    expect(find.text('Monday, December 7, 2026'), findsOneWidget);
    expect(find.text('07:30'), findsOneWidget);
    expect(
      find.descendant(of: _section, matching: find.text('Unavailable')),
      findsNWidgets(3),
    );
    expect(find.text('07:49'), findsNothing);
    await tester.ensureVisible(_section);
    await tester.pumpAndSettle();
    for (final label in [
      'Approximate Duha start',
      'Middle of the night',
      'Start of the last third',
    ]) {
      expect(
        find.bySemanticsLabel(RegExp('$label\\s+Unavailable')),
        findsOneWidget,
      );
    }
  });

  testWidgets(
    'the timetable retry loads the additional section after an error',
    (tester) async {
      var fail = true;
      final repository = FakePrayerRepository((date, _) {
        if (fail) throw StateError('Failed to load the timetable');
        return _fixture(date ?? _today);
      });

      await _openPrayer(tester, repository);
      expect(find.text('Could not load the prayer timetable.'), findsOneWidget);
      expect(_section, findsNothing);
      fail = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(_section, findsOneWidget);
    },
  );

  for (final (locale, heading) in const [
    ('en', 'Additional worship times'),
    ('ru', 'Дополнительное время для поклонения'),
    ('uz', 'Qo‘shimcha ibodat vaqtlari'),
    ('uz_Cyrl', 'Қўшимча ибодат вақтлари'),
  ]) {
    for (final theme in ['light', 'dark']) {
      testWidgets('$locale $theme shows the section with large text', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(320, 568);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await _openPrayer(
          tester,
          FakePrayerRepository((date, _) => _fixture(date ?? _today)),
          locale: locale,
          theme: theme,
        );

        expect(find.text(heading), findsOneWidget);
        await tester.ensureVisible(find.text(heading));
        await tester.pumpAndSettle();
        expect(find.bySemanticsLabel(heading), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
