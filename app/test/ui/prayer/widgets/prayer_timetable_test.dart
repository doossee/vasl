import 'dart:ui' show SemanticsAction;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vasl/app.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/repositories/settings_repository.dart';
import 'package:vasl/domain/models/prayer_city.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

import '../../../../testing/fakes/fake_clock.dart';
import '../../../../testing/fakes/fake_prayer_location_repository.dart';
import '../../../../testing/fakes/fake_prayer_repository.dart';
import '../../../../testing/fakes/fake_settings_repository.dart';
import '../../../../testing/fakes/fake_zikr_repository.dart';
import '../../../data/repositories/prayer_location_repository_contract.dart'
    show tashkent;

final _today = DateTime.utc(2026, 12, 6);
final _tomorrow = DateTime.utc(2026, 12, 7);
final _fajr = DateTime.utc(2026, 12, 7, 1, 10);
final _sunset = DateTime.utc(2026, 12, 6, 11, 57);
final _midnight = DateTime.utc(2026, 12, 6, 19);

class _Repository extends FakePrayerRepository {
  _Repository(FakeClock clock)
    : super((date, settings) {
        final chosen =
            date ?? (clock.now.isBefore(_midnight) ? _today : _tomorrow);
        final hijriDay = chosen == _today && clock.now.isBefore(_sunset)
            ? 25
            : 26;
        return PrayerTimetable(
          city: tashkent,
          date: chosen,
          entries: {
            PrayerTime.fajr: chosen == _today
                ? DateTime.utc(2026, 12, 6, 1, 9)
                : _fajr,
            if (chosen == _today) ...{
              PrayerTime.sunrise: DateTime.utc(2026, 12, 6, 2, 29),
              PrayerTime.dhuhr: DateTime.utc(2026, 12, 6, 7, 19),
              PrayerTime.asr: DateTime.utc(2026, 12, 6, 10, 12),
              PrayerTime.maghrib: _sunset.add(
                Duration(minutes: settings.offsets[PrayerTime.maghrib] ?? 0),
              ),
              PrayerTime.isha: DateTime.utc(2026, 12, 6, 13, 15),
            },
          },
          hijriDate: (
            year: 1448,
            month: 6,
            day: hijriDay + settings.hijriCorrection,
          ),
          nextPrayer: (prayer: PrayerTime.fajr, at: _fajr),
        );
      });

  bool missing = false;
  bool failLoad = false;
  bool failSave = false;
  bool failAfterSave = false;

  @override
  Future<PrayerTimetable?> load({DateTime? date}) async {
    if (failLoad) throw StateError('Failed to load timetable');
    return missing ? null : super.load(date: date);
  }

  @override
  Future<void> saveSettings(PrayerCalculationSettings settings) async {
    if (failSave) throw StateError('Failed to save settings');
    await super.saveSettings(settings);
    if (failAfterSave) throw StateError('Failed after saving settings');
  }
}

class _CityRepository extends FakePrayerLocationRepository {
  _CityRepository() : super(cities: [tashkent]);

  bool failLoad = true;

  @override
  Future<PrayerCity?> loadSelectedCity() async {
    if (failLoad) throw StateError('Failed to load the selected city');
    return super.loadSelectedCity();
  }
}

Future<void> _openPrayer(
  WidgetTester tester,
  FakeClock clock,
  _Repository repository, {
  String locale = 'en',
  String theme = 'light',
  FakePrayerLocationRepository? location,
}) async {
  final cityRepository =
      location ?? FakePrayerLocationRepository(cities: [tashkent]);
  if (!repository.missing) await cityRepository.selectCity(tashkent.id);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(clock.call),
        prayerRepositoryProvider.overrideWithValue(repository),
        prayerLocationRepositoryProvider.overrideWithValue(cityRepository),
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

Future<void> _chooseCorrection(WidgetTester tester, String choice) async {
  final correction = find.byKey(const Key('prayer-hijri-correction'));
  await tester.scrollUntilVisible(correction, 100);
  await tester.pumpAndSettle();
  await tester.tap(correction);
  await tester.pumpAndSettle();
  await tester.tap(find.text(choice).last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the daily rows and rolls today across city midnight', (
    tester,
  ) async {
    final clock = FakeClock(DateTime.utc(2026, 12, 6, 13, 16));
    await _openPrayer(tester, clock, _Repository(clock));

    expect(find.text('Tashkent'), findsOneWidget);
    expect(find.text('Sunday, December 6, 2026'), findsOneWidget);
    expect(find.text('Hijri 26/6/1448'), findsOneWidget);
    expect(find.byKey(const Key('prayer-countdown')), findsOneWidget);
    expect(find.text('11:54:00'), findsOneWidget);
    expect(find.text('Fajr'), findsNWidgets(2));
    for (final time in ['06:09', '07:29', '12:19', '15:12', '16:57', '18:15']) {
      expect(find.text(time), findsOneWidget);
    }

    clock.advance(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('11:53:59'), findsOneWidget);

    clock.now = _midnight;
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Monday, December 7, 2026'), findsOneWidget);
    expect(find.text('Hijri 26/6/1448'), findsOneWidget);
    expect(find.text('06:10:00'), findsOneWidget);
  });

  testWidgets('browses a date and returns to today', (tester) async {
    final clock = FakeClock(DateTime.utc(2026, 12, 6, 13, 16));
    await _openPrayer(tester, clock, _Repository(clock));
    await tester.tap(find.byKey(const Key('prayer-next-date')));
    await tester.pumpAndSettle();

    expect(find.text('Monday, December 7, 2026'), findsOneWidget);
    // Five daily times and three additional times are unavailable.
    expect(find.text('Unavailable'), findsNWidgets(8));
    expect(find.byKey(const Key('prayer-countdown')), findsNothing);

    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    expect(find.text('Sunday, December 6, 2026'), findsOneWidget);
    expect(find.text('11:54:00'), findsOneWidget);
  });

  testWidgets('uses unadjusted sunset and saves only the Hijri correction', (
    tester,
  ) async {
    final clock = FakeClock(_sunset.subtract(const Duration(seconds: 1)));
    final repository = _Repository(clock);
    await repository.saveSettings(
      PrayerCalculationSettings(
        method: PrayerMethod.karachi,
        offsets: {PrayerTime.maghrib: 2},
      ),
    );
    await _openPrayer(tester, clock, repository);
    expect(find.text('Hijri 25/6/1448'), findsOneWidget);

    clock.advance(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Hijri 26/6/1448'), findsOneWidget);

    await _chooseCorrection(tester, '+1 day');
    expect(find.text('Hijri 27/6/1448', skipOffstage: false), findsOneWidget);
    final saved = await repository.loadSettings();
    expect(saved.hijriCorrection, 1);
    expect(saved.method, PrayerMethod.karachi);
    expect(saved.offsets, {PrayerTime.maghrib: 2});
  });

  testWidgets('exposes a retry after load or save failure', (tester) async {
    final clock = FakeClock(_sunset);
    final repository = _Repository(clock)..failLoad = true;
    await _openPrayer(tester, clock, repository);
    expect(find.text('Could not load the prayer timetable.'), findsOneWidget);
    repository.failLoad = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    repository.failSave = true;
    await _chooseCorrection(tester, '+1 day');
    expect(
      find.text('Could not finish updating the Hijri correction.'),
      findsOneWidget,
    );
    expect((await repository.loadSettings()).hijriCorrection, 0);
  });

  testWidgets('Retry recovers after a cached city lookup failure', (
    tester,
  ) async {
    final clock = FakeClock(DateTime.utc(2026, 12, 6, 13, 16));
    final location = _CityRepository();
    await _openPrayer(tester, clock, _Repository(clock), location: location);

    final loadError = find.text('Could not load the prayer timetable.');
    expect(loadError, findsOneWidget);
    location.failLoad = false;
    await tester.pumpAndSettle();
    expect(loadError, findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Tashkent'), findsOneWidget);
    expect(find.text('11:54:00'), findsOneWidget);
    expect(loadError, findsNothing);
  });

  testWidgets('reads back the correction when a post-save refresh fails', (
    tester,
  ) async {
    final clock = FakeClock(_sunset);
    final repository = _Repository(clock)..failAfterSave = true;
    await _openPrayer(tester, clock, repository);

    await _chooseCorrection(tester, '+1 day');
    expect((await repository.loadSettings()).hijriCorrection, 1);
    expect(find.text('Hijri 27/6/1448', skipOffstage: false), findsOneWidget);
  });

  testWidgets('opens the city picker when no city is confirmed', (
    tester,
  ) async {
    final clock = FakeClock(_sunset);
    await _openPrayer(tester, clock, _Repository(clock)..missing = true);
    expect(find.text('Choose a city to see prayer times.'), findsOneWidget);
    await tester.tap(find.text('Choose a city'));
    await tester.pumpAndSettle();
    expect(find.text('Search cities'), findsOneWidget);
  });

  for (final (locale, label) in const [
    ('en', 'Next date'),
    ('ru', 'Следующая дата'),
    ('uz', 'Keyingi sana'),
    ('uz_Cyrl', 'Кейинги сана'),
  ]) {
    for (final theme in ['light', 'dark']) {
      testWidgets('$locale $theme has accessible date controls at large text', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(320, 568);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final clock = FakeClock(_sunset);

        await _openPrayer(
          tester,
          clock,
          _Repository(clock),
          locale: locale,
          theme: theme,
        );

        final button = tester.getSemantics(
          find.byKey(const Key('prayer-next-date')),
        );
        expect(button.label, label);
        expect(
          button.getSemanticsData().hasAction(SemanticsAction.tap),
          isTrue,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}
