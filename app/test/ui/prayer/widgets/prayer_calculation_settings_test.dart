import 'dart:io';
import 'dart:ui' show SemanticsAction;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vasl/app.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/repositories/prayer_location_repository.dart';
import 'package:vasl/data/repositories/prayer_repository_local.dart';
import 'package:vasl/data/repositories/prayer_timetable_asset.dart';
import 'package:vasl/data/repositories/settings_repository.dart';
import 'package:vasl/domain/models/prayer_calculation.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

import '../../../../testing/fakes/fake_clock.dart';
import '../../../../testing/fakes/fake_prayer_location_repository.dart';
import '../../../../testing/fakes/fake_settings_repository.dart';
import '../../../../testing/fakes/fake_zikr_repository.dart';
import '../../../data/repositories/prayer_location_repository_contract.dart'
    show samarkand, tashkent;

final _editor = find.byKey(const Key('prayer-calculation-settings'));
final _save = find.byKey(const Key('prayer-calculation-save'));
final _cancel = find.byKey(const Key('prayer-calculation-cancel'));
final _nextPrayer = find.byKey(const Key('prayer-countdown'));
const _method = 'prayer-calculation-method';
const _asrRule = 'prayer-calculation-asr-rule';
const _highLatitude = 'prayer-calculation-high-latitude';
const _fajrAngle = 'prayer-calculation-fajr-angle';
const _ishaAngle = 'prayer-calculation-isha-angle';
const _asrOffset = 'prayer-calculation-offset-asr';
const _sunriseOffset = 'prayer-calculation-offset-sunrise';
const _ishaOffset = 'prayer-calculation-offset-isha';

class _PreferenceState {
  String? value;
  bool failWrite = false;
  int writes = 0;
}

class _Preferences implements SharedPreferencesAsync {
  _Preferences(this._state);

  final _PreferenceState _state;

  @override
  Future<String?> getString(String key) async => _state.value;

  @override
  Future<void> setString(String key, String value) async {
    if (_state.failWrite) throw StateError('Storage unavailable');
    _state.writes++;
    _state.value = value;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Fixture {
  _Fixture({DateTime? now, DailyPrayerCalculator? calculate})
    : clock = FakeClock(now ?? DateTime.utc(2026, 12, 7, 10, 13)) {
    final table = RegionalPrayerTable.decode(
      File(regionalPrayerTimetableAsset).readAsStringSync(),
    );
    repository = LocalPrayerRepository(
      loadCity: location.loadSelectedCity,
      clock: clock.call,
      preferences: _Preferences(preferences),
      calculate: calculate ?? calculatePrayerTimes,
      loadRegionalTable: () async => table,
    );
  }

  final FakeClock clock;
  final preferences = _PreferenceState();
  final location = FakePrayerLocationRepository(cities: [tashkent, samarkand]);
  late final LocalPrayerRepository repository;

  Future<void> openPrayer(
    WidgetTester tester, {
    String locale = 'en',
    String theme = 'light',
    bool hasCity = true,
  }) async {
    if (hasCity) await location.selectCity(tashkent.id);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clockProvider.overrideWithValue(clock.call),
          prayerLocationRepositoryProvider.overrideWithValue(location),
          prayerRepositoryProvider.overrideWithValue(repository),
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
}

Future<void> _tap(WidgetTester tester, Finder control) async {
  expect(control, findsOneWidget);
  await tester.ensureVisible(control);
  await tester.pumpAndSettle();
  await tester.tap(control);
  await tester.pumpAndSettle();
}

Finder _field(String key) => find.byKey(Key(key));

Future<void> _select(WidgetTester tester, String field, String option) async {
  await _tap(tester, _field(field));
  await _tap(tester, find.text(option).last);
}

Future<void> _enter(WidgetTester tester, String field, String text) async {
  final control = _field(field);
  await tester.ensureVisible(control);
  await tester.pumpAndSettle();
  await tester.enterText(control, text);
  await tester.pumpAndSettle();
}

String _input(WidgetTester tester, String field) => tester
    .widget<EditableText>(
      find.descendant(of: _field(field), matching: find.byType(EditableText)),
    )
    .controller
    .text;

void _expectNext(String name, String remaining) {
  for (final value in [name, remaining]) {
    expect(
      find.descendant(of: _nextPrayer, matching: find.text(value)),
      findsOneWidget,
    );
  }
}

Future<void> _resumeInSamarkand(WidgetTester tester, _Fixture fixture) async {
  fixture.location.devicePosition = (
    latitude: samarkand.latitude,
    longitude: samarkand.longitude,
  );
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await tester.pumpAndSettle();
  expect(find.text('Use Samarkand for prayer times?'), findsOneWidget);
}

void main() {
  testWidgets('shows active values and can restore optional method defaults', (
    tester,
  ) async {
    final fixture = _Fixture();
    await fixture.repository.saveSettings(
      PrayerCalculationSettings(
        method: PrayerMethod.karachi,
        highLatitudeRule: PrayerHighLatitudeRule.seventhOfNight,
        fajrAngle: 18,
        ishaAngle: 17,
        offsets: {PrayerTime.asr: 2},
      ),
    );
    await fixture.openPrayer(tester);
    await _tap(tester, _editor);

    for (final choice in ['Karachi', 'Hanafi', 'One seventh of the night']) {
      expect(find.text(choice), findsOneWidget);
    }
    expect(_input(tester, _fajrAngle), '18');
    expect(_input(tester, _ishaAngle), '17');
    expect(_input(tester, _sunriseOffset), '0');
    expect(_input(tester, _asrOffset), '+2');

    await _select(tester, _highLatitude, 'Use method default');
    await _enter(tester, _fajrAngle, '');
    await _enter(tester, _ishaAngle, '');
    await _tap(tester, _save);
    await _tap(tester, _editor);

    expect(find.text('Use method default'), findsOneWidget);
    expect(_input(tester, _fajrAngle), '');
    expect(_input(tester, _ishaAngle), '');
    expect(_input(tester, _asrOffset), '+2');
    final saved = await fixture.repository.loadSettings();
    expect(saved.highLatitudeRule, isNull);
    expect(saved.fajrAngle, isNull);
    expect(saved.ishaAngle, isNull);
  });

  testWidgets('a +2 minute offset updates the Board row and the next prayer', (
    tester,
  ) async {
    final fixture = _Fixture();
    await fixture.repository.saveSettings(
      PrayerCalculationSettings(hijriCorrection: 1),
    );
    await fixture.openPrayer(tester);
    expect(find.text('15:12'), findsOneWidget);
    _expectNext('Maghrib', '01:43:00');

    await _tap(tester, _editor);
    await _enter(tester, _asrOffset, '+2');
    await _tap(tester, _save);

    expect(find.text('15:14'), findsOneWidget);
    expect(find.text('16:56'), findsOneWidget);
    _expectNext('Asr', '00:01:00');
    final saved = await fixture.repository.loadSettings();
    expect(saved.hijriCorrection, 1);
    expect(saved.offsets, {PrayerTime.asr: 2});
  });

  testWidgets('applies Karachi and refreshes the next prayer', (tester) async {
    final fixture = _Fixture(
      now: DateTime.utc(2026, 12, 6, 10, 13),
      calculate: (_, date, settings) => {
        PrayerTime.asr: date.add(
          Duration(
            hours: 10,
            minutes: settings.method == PrayerMethod.karachi ? 12 : 15,
          ),
        ),
        PrayerTime.maghrib: date.add(const Duration(hours: 11, minutes: 57)),
      },
    );
    await fixture.repository.saveSettings(
      PrayerCalculationSettings(method: PrayerMethod.muslimWorldLeague),
    );
    await fixture.openPrayer(tester);
    expect(find.text('15:15'), findsOneWidget);
    _expectNext('Asr', '00:02:00');

    await _tap(tester, _editor);
    await _select(tester, _method, 'Karachi');
    await _tap(tester, _save);

    expect(find.text('15:12'), findsOneWidget);
    expect(find.text('16:57'), findsOneWidget);
    _expectNext('Maghrib', '01:44:00');
    await _tap(tester, _editor);
    expect(find.text('Karachi'), findsOneWidget);
  });

  for (final systemBack in [false, true]) {
    testWidgets(
      systemBack ? 'Back discards the draft' : 'Cancel discards the draft',
      (tester) async {
        final fixture = _Fixture();
        await fixture.openPrayer(tester);
        await _tap(tester, _editor);
        await _enter(tester, _asrOffset, '+2');

        if (systemBack) {
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
        } else {
          await _tap(tester, _cancel);
        }

        expect(find.text('15:12'), findsOneWidget);
        expect(fixture.preferences.writes, 0);
        await _tap(tester, _editor);
        expect(_input(tester, _asrOffset), '0');
      },
    );
  }

  testWidgets('validates both bounds for angles and signed offsets', (
    tester,
  ) async {
    final fixture = _Fixture();
    await fixture.openPrayer(tester);
    await _tap(tester, _editor);

    await _enter(tester, _fajrAngle, '11.9');
    await _enter(tester, _ishaAngle, '20.1');
    await _enter(tester, _sunriseOffset, '-61');
    await _enter(tester, _ishaOffset, '+61');
    await _tap(tester, _save);

    expect(find.text('Enter an angle from 12° to 20°.'), findsNWidgets(2));
    expect(find.text('Enter whole minutes from −60 to +60.'), findsNWidgets(2));
    expect(fixture.preferences.writes, 0);

    await _enter(tester, _fajrAngle, '12');
    await _enter(tester, _ishaAngle, '20');
    await _enter(tester, _sunriseOffset, '-60');
    await _enter(tester, _ishaOffset, '+60');
    await _select(tester, _asrRule, 'Standard');
    await _tap(tester, _save);
    await _tap(tester, _editor);

    expect(_input(tester, _fajrAngle), '12');
    expect(_input(tester, _ishaAngle), '20');
    expect(_input(tester, _sunriseOffset), '−60');
    expect(_input(tester, _ishaOffset), '+60');
    expect(find.text('Standard'), findsOneWidget);
  });

  testWidgets('reopens a saved Russian decimal with a comma', (tester) async {
    final fixture = _Fixture();
    await fixture.openPrayer(tester, locale: 'ru');
    await _tap(tester, _editor);
    await _enter(tester, _fajrAngle, '18,5');
    await _tap(tester, _save);
    await _tap(tester, _editor);

    expect(_input(tester, _fajrAngle), '18,5');
    expect((await fixture.repository.loadSettings()).fajrAngle, 18.5);
  });

  testWidgets(
    'keeps the offset and changes the travel timetable on confirmation',
    (tester) async {
      final fixture = _Fixture();
      fixture.location.access = PrayerLocationAccess.available;
      await fixture.openPrayer(tester);
      await _tap(tester, _editor);
      await _enter(tester, _asrOffset, '+2');
      await _tap(tester, _save);
      expect(find.text('15:14'), findsOneWidget);

      await _resumeInSamarkand(tester, fixture);
      await _tap(tester, find.widgetWithText(TextButton, 'Cancel'));
      expect(find.text('Tashkent'), findsOneWidget);
      expect(find.text('15:14'), findsOneWidget);

      await _resumeInSamarkand(tester, fixture);
      await _tap(tester, find.text('Use this city'));
      expect(find.text('Samarkand'), findsOneWidget);
      expect(find.text('15:29'), findsOneWidget);
      await _tap(tester, _editor);
      expect(_input(tester, _asrOffset), '+2');
    },
  );

  testWidgets('retains the draft for a retry when storage fails', (
    tester,
  ) async {
    final fixture = _Fixture();
    await fixture.openPrayer(tester);
    expect(find.text('15:12'), findsOneWidget);
    await _tap(tester, _editor);
    await _enter(tester, _asrOffset, '+2');
    fixture.preferences.failWrite = true;

    await _tap(tester, _save);

    expect(
      find.text('Could not finish updating the calculation settings.'),
      findsOneWidget,
    );
    expect(_input(tester, _asrOffset), '+2');
    expect((await fixture.repository.loadSettings()).offsets, isEmpty);
    fixture.preferences.failWrite = false;
    await _tap(tester, _save);
    expect(find.text('15:14'), findsOneWidget);
  });

  testWidgets('keeps the selected date when refreshing a saved override', (
    tester,
  ) async {
    final fixture = _Fixture();
    await fixture.openPrayer(tester);
    await _tap(tester, find.byKey(const Key('prayer-next-date')));
    expect(find.text('Tuesday, December 8, 2026'), findsOneWidget);

    await _tap(tester, _editor);
    await _enter(tester, _asrOffset, '+2');
    await _tap(tester, _save);

    expect(find.text('Tuesday, December 8, 2026'), findsOneWidget);
    expect(_nextPrayer, findsNothing);
  });

  testWidgets('offers offline city selection when the timetable is empty', (
    tester,
  ) async {
    final fixture = _Fixture();
    await fixture.openPrayer(tester, hasCity: false);
    expect(_editor, findsNothing);
    expect(find.text('Choose a city to see prayer times.'), findsOneWidget);
    await _tap(tester, find.text('Choose a city'));
    expect(find.text('Search cities'), findsOneWidget);
  });

  for (final (locale, title) in const [
    ('en', 'Calculation settings'),
    ('ru', 'Настройки расчёта'),
    ('uz', 'Hisoblash sozlamalari'),
    ('uz_Cyrl', 'Ҳисоблаш созламалари'),
  ]) {
    for (final theme in ['light', 'dark']) {
      testWidgets('$locale $theme editor remains accessible at large text', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(320, 568);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        final fixture = _Fixture();
        await fixture.openPrayer(tester, locale: locale, theme: theme);
        await _tap(tester, _editor);

        expect(find.text(title), findsOneWidget);
        final save = tester.getSemantics(_save);
        expect(save.label, isNotEmpty);
        expect(save.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
        for (final field in [_fajrAngle, _ishaAngle, _asrOffset]) {
          final control = _field(field);
          await tester.ensureVisible(control);
          await tester.pumpAndSettle();
          expect(tester.getSemantics(control).label, isNotEmpty);
        }
        expect(tester.takeException(), isNull);
        await _tap(tester, _cancel);
      });
    }
  }
}
