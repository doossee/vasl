import 'dart:async';
import 'dart:ui' show SemanticsAction;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vasl/app.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/repositories/settings_repository.dart';
import 'package:vasl/domain/models/fajr_alarm.dart';
import 'package:vasl/domain/models/prayer_reminder.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';
import 'package:vasl/ui/prayer/view_models/prayer_location_view_model.dart';
import 'package:vasl/ui/settings/view_models/settings_view_model.dart';

import '../../../../testing/fakes/fake_clock.dart';
import '../../../../testing/fakes/fake_fajr_alarm.dart';
import '../../../../testing/fakes/fake_prayer_location_repository.dart';
import '../../../../testing/fakes/fake_prayer_repository.dart';
import '../../../../testing/fakes/fake_settings_repository.dart';
import '../../../../testing/fakes/fake_zikr_repository.dart';
import '../../../data/repositories/prayer_location_repository_contract.dart'
    show samarkand, tashkent;

final _today = DateTime.utc(2026, 12, 7);
final _now = DateTime.utc(2026, 12, 7, 1);

List<FajrAlarmWindow> _defaultWindows() => [
  (
    fajr: DateTime.utc(2026, 12, 7, 1, 30),
    sunrise: DateTime.utc(2026, 12, 7, 2),
  ),
  (
    fajr: DateTime.utc(2026, 12, 8, 1, 35),
    sunrise: DateTime.utc(2026, 12, 8, 2, 10),
  ),
];

class _FajrAlarm extends FakeFajrAlarm {
  _FajrAlarm({required super.clock, required super.windows});

  final saves = <FajrAlarmPreference>[];
  final recoveries = <PrayerReminderRecovery>[];
  Completer<void>? holdSave;
  Completer<void>? holdOpenSettings;
  Completer<void>? holdReconcile;
  bool failBeforeSave = false;
  bool failAfterSave = false;
  bool failRead = false;
  bool failReconcile = false;
  bool failOpenSettings = false;

  @override
  Future<FajrAlarmState> read() async {
    if (failRead) throw StateError('Preference read failed');
    return super.read();
  }

  @override
  Future<FajrAlarmState> reconcile() async {
    await holdReconcile?.future;
    if (failReconcile) throw StateError('Reconciliation failed');
    return super.reconcile();
  }

  @override
  Future<FajrAlarmState> save(FajrAlarmPreference preference) async {
    saves.add(preference);
    await holdSave?.future;
    if (failBeforeSave) throw StateError('Preference write failed');
    final state = await super.save(preference);
    if (failAfterSave) throw StateError('Reconciliation failed');
    return state;
  }

  @override
  Future<void> openSettings(PrayerReminderRecovery recovery) async {
    recoveries.add(recovery);
    await holdOpenSettings?.future;
    if (failOpenSettings) throw StateError('Settings unavailable');
    await super.openSettings(recovery);
  }
}

PrayerTimetable? _timetable(DateTime? date, List<FajrAlarmWindow> windows) {
  final day = date ?? _today;
  final window = windows.firstOrNull;
  return PrayerTimetable(
    city: tashkent,
    date: day,
    entries: {
      PrayerTime.fajr: ?window?.fajr,
      PrayerTime.sunrise: ?window?.sunrise,
    },
  );
}

Future<ProviderContainer> _openAlarm(
  WidgetTester tester,
  _FajrAlarm alarm, {
  String locale = 'en',
  String theme = 'light',
  FakePrayerLocationRepository? location,
  bool selectCity = true,
}) async {
  final city = location ?? FakePrayerLocationRepository(cities: [tashkent]);
  if (selectCity && await city.loadSelectedCity() == null) {
    await city.selectCity(tashkent.id);
  }
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(alarm.clock),
        prayerRepositoryProvider.overrideWithValue(
          FakePrayerRepository(
            (date, _) => _timetable(date, alarm.windows().toList()),
          ),
        ),
        prayerLocationRepositoryProvider.overrideWithValue(city),
        fajrAlarmProvider.overrideWithValue(alarm),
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
  final container = ProviderScope.containerOf(
    tester.element(find.byType(VaslApp)),
  );
  await container.read(appSettingsProvider.notifier).loaded;
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('tab-2')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('fajr-alarm')));
  await tester.pumpAndSettle();
  return container;
}

Future<void> _press(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(finder, 120);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder get _enable => find.byKey(const Key('fajr-alarm-enabled'));
Finder get _slider => find.byKey(const Key('fajr-alarm-offset'));

SwitchListTile _switchTile(WidgetTester tester) => tester.widget(
  find.descendant(of: _enable, matching: find.byType(SwitchListTile)),
);

bool _isEnabled(WidgetTester tester) => _switchTile(tester).value;

Future<void> _toggle(WidgetTester tester) async {
  await tester.ensureVisible(_enable);
  await tester.pumpAndSettle();
  await tester.tap(_enable);
  await tester.pumpAndSettle();
}

Future<void> _dragOffset(WidgetTester tester, double dx) async {
  await tester.ensureVisible(_slider);
  await tester.pumpAndSettle();
  await tester.drag(_slider, Offset(dx, 0));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('previews the default alarm relative to Fajr and sunrise', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      final alarm = _FajrAlarm(clock: () => _now, windows: _defaultWindows);
      await _openAlarm(tester, alarm);

      expect(find.text('Fajr alarm'), findsOneWidget);
      expect(_isEnabled(tester), isFalse);
      expect(alarm.pending, isNull);
      expect(alarm.scheduleCount, 0);

      expect(find.text('Next alarm'), findsOneWidget);
      expect(find.text('06:40'), findsOneWidget);
      expect(find.text('Monday, December 7, 2026'), findsOneWidget);
      expect(find.text('Fajr'), findsOneWidget);
      expect(find.text('06:30'), findsOneWidget);
      expect(find.text('Sunrise'), findsOneWidget);
      expect(find.text('07:00'), findsOneWidget);
      expect(find.text('10 minutes after Fajr'), findsOneWidget);
      expect(
        find.text("Today's window: up to 29 minutes after Fajr."),
        findsOneWidget,
      );

      final toggle = tester.getSemantics(_enable).getSemanticsData();
      expect(toggle.label, contains('Wake-up alarm'));
      expect(toggle.hasAction(SemanticsAction.tap), isTrue);

      final offset = tester
          .getSemantics(find.byKey(const Key('fajr-alarm-offset-semantics')))
          .getSemanticsData();
      expect(offset.label, 'Time after Fajr');
      expect(offset.value, '10 minutes after Fajr');
      expect(offset.hasAction(SemanticsAction.increase), isTrue);
      expect(offset.hasAction(SemanticsAction.decrease), isTrue);
      expect(find.text('Time after Fajr'), findsOneWidget);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('enabling schedules and disabling cancels while preview stays', (
    tester,
  ) async {
    final alarm = _FajrAlarm(clock: () => _now, windows: _defaultWindows);
    await _openAlarm(tester, alarm);

    await _toggle(tester);
    expect(_isEnabled(tester), isTrue);
    final enabled = await alarm.read();
    expect(enabled.preference.enabled, isTrue);
    expect(enabled.preference.offsetMinutes, 10);
    expect(alarm.pending, DateTime.utc(2026, 12, 7, 1, 40));
    expect(alarm.scheduleCount, 1);

    await _toggle(tester);
    expect(_isEnabled(tester), isFalse);
    final disabled = await alarm.read();
    expect(disabled.preference.enabled, isFalse);
    expect(disabled.preference.offsetMinutes, 10);
    expect(alarm.pending, isNull);
    expect(find.text('06:40'), findsOneWidget);
    expect(find.text('10 minutes after Fajr'), findsOneWidget);
  });

  testWidgets('choosing boundary offsets previews Fajr and one minute before '
      'sunrise', (tester) async {
    final alarm = _FajrAlarm(clock: () => _now, windows: _defaultWindows);
    await _openAlarm(tester, alarm);
    await _toggle(tester);

    await _dragOffset(tester, 1000);
    final latest = await alarm.read();
    expect(latest.preference.enabled, isTrue);
    expect(latest.preference.offsetMinutes, 29);
    expect(alarm.pending, DateTime.utc(2026, 12, 7, 1, 59));
    expect(find.text('06:59'), findsOneWidget);
    expect(find.text('29 minutes after Fajr'), findsOneWidget);

    await _dragOffset(tester, -1000);
    final earliest = await alarm.read();
    expect(earliest.preference.enabled, isTrue);
    expect(earliest.preference.offsetMinutes, 0);
    expect(alarm.pending, DateTime.utc(2026, 12, 7, 1, 30));
    expect(find.text('06:30'), findsWidgets);
    expect(find.text('At Fajr'), findsOneWidget);
  });

  testWidgets('skips a shortened window and previews the next day', (
    tester,
  ) async {
    final alarm = _FajrAlarm(clock: () => _now, windows: _defaultWindows);
    await alarm.save(
      const FajrAlarmPreference(enabled: true, offsetMinutes: 30),
    );
    await _openAlarm(tester, alarm);

    final state = await alarm.read();
    expect(state.preference.enabled, isTrue);
    expect(state.preference.offsetMinutes, 30);
    expect(state.maximumOffsetMinutes, 29);
    expect(state.next?.at, DateTime.utc(2026, 12, 8, 2, 5));
    expect(alarm.pending, DateTime.utc(2026, 12, 8, 2, 5));

    expect(find.text('07:05'), findsOneWidget);
    expect(find.text('Tuesday, December 8, 2026'), findsOneWidget);
    expect(find.text('06:35'), findsOneWidget);
    expect(find.text('07:10'), findsOneWidget);
    expect(find.text('30 minutes after Fajr'), findsOneWidget);
    expect(
      find.text("Today's window: up to 29 minutes after Fajr."),
      findsOneWidget,
    );
  });

  testWidgets('changing the confirmed city replaces the preview and alarm', (
    tester,
  ) async {
    final windows = _defaultWindows();
    final alarm = _FajrAlarm(clock: () => _now, windows: () => windows);
    final location = FakePrayerLocationRepository(
      cities: [tashkent, samarkand],
    );
    final container = await _openAlarm(tester, alarm, location: location);
    await _toggle(tester);
    expect(alarm.pending, DateTime.utc(2026, 12, 7, 1, 40));
    expect(find.text('06:40'), findsOneWidget);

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

    expect(find.text('06:55'), findsOneWidget);
    expect(find.text('06:45'), findsOneWidget);
    expect(find.text('07:30'), findsOneWidget);
    expect(find.text('06:40'), findsNothing);
    expect(alarm.pending, DateTime.utc(2026, 12, 7, 1, 55));
    expect(alarm.scheduleCount, 2);
    expect((await alarm.read()).preference.offsetMinutes, 10);
  });

  for (final (block, message, action, recovery) in [
    (
      FajrAlarmBlock.notifications,
      'Notifications are not allowed, so the wake-up alarm cannot be '
          'scheduled.',
      'Open notification settings',
      PrayerReminderRecovery.notifications,
    ),
    (
      FajrAlarmBlock.exactAlarms,
      'Exact alarms are not allowed, so the wake-up alarm cannot be '
          'scheduled.',
      'Open exact alarm settings',
      PrayerReminderRecovery.exactAlarms,
    ),
  ]) {
    testWidgets('${block.name} block explains the state and opens settings', (
      tester,
    ) async {
      final alarm = _FajrAlarm(clock: () => _now, windows: _defaultWindows)
        ..block = block;
      await _openAlarm(tester, alarm);

      expect(find.text(message), findsOneWidget);
      expect(find.text(action), findsOneWidget);
      await alarm.save(
        const FajrAlarmPreference(enabled: true, offsetMinutes: 10),
      );
      expect(alarm.pending, isNull);
      expect(alarm.scheduleCount, 0);

      await _press(tester, find.text(action));
      expect(alarm.recoveries, [recovery]);
      expect(alarm.openedSettings, recovery);
    });
  }

  testWidgets('returning from settings refreshes permission recovery', (
    tester,
  ) async {
    final alarm = _FajrAlarm(clock: () => _now, windows: _defaultWindows)
      ..block = FajrAlarmBlock.exactAlarms;
    await alarm.save(
      const FajrAlarmPreference(enabled: true, offsetMinutes: 10),
    );
    await _openAlarm(tester, alarm);
    expect(
      find.text(
        'Exact alarms are not allowed, so the wake-up alarm cannot be '
        'scheduled.',
      ),
      findsOneWidget,
    );
    expect(alarm.pending, isNull);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    alarm.block = null;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Exact alarms are not allowed, so the wake-up alarm cannot be '
        'scheduled.',
      ),
      findsNothing,
    );
    expect(find.text('Open exact alarm settings'), findsNothing);
    expect(alarm.pending, DateTime.utc(2026, 12, 7, 1, 40));
  });

  testWidgets('unsupported alarm shows no recovery action', (tester) async {
    final alarm = _FajrAlarm(clock: () => _now, windows: _defaultWindows)
      ..block = FajrAlarmBlock.unsupported;
    await _openAlarm(tester, alarm);

    expect(
      find.text('Wake-up alarm is not supported on this device.'),
      findsOneWidget,
    );
    expect(find.text('Open notification settings'), findsNothing);
    expect(find.text('Open exact alarm settings'), findsNothing);
  });

  testWidgets('opening settings shows pending and recoverable failure states', (
    tester,
  ) async {
    final alarm = _FajrAlarm(clock: () => _now, windows: _defaultWindows)
      ..block = FajrAlarmBlock.notifications
      ..failOpenSettings = true;
    await _openAlarm(tester, alarm);

    await _press(tester, find.text('Open notification settings'));
    expect(alarm.recoveries, [PrayerReminderRecovery.notifications]);
    expect(find.text('Could not open device settings.'), findsOneWidget);
    expect(alarm.openedSettings, isNull);

    alarm
      ..failOpenSettings = false
      ..holdOpenSettings = Completer<void>();
    await _press(tester, find.text('Open notification settings'));
    await tester.pump();
    expect(find.text('Opening device settings…'), findsOneWidget);
    final openingButton = find.ancestor(
      of: find.text('Open notification settings'),
      matching: find.byType(OutlinedButton),
    );
    expect(tester.widget<OutlinedButton>(openingButton).onPressed, isNull);

    alarm.holdOpenSettings!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Opening device settings…'), findsNothing);
    expect(find.text('Could not open device settings.'), findsNothing);
    expect(alarm.openedSettings, PrayerReminderRecovery.notifications);
  });

  testWidgets('shows empty states without a timetable or eligible trigger', (
    tester,
  ) async {
    final noTimetable = _FajrAlarm(clock: () => _now, windows: () => const []);
    await _openAlarm(tester, noTimetable);
    expect(find.text('Prayer times are not available yet.'), findsOneWidget);
    expect(_slider, findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    final noTrigger = _FajrAlarm(
      clock: () => _now,
      windows: () => [_defaultWindows().first],
    );
    await noTrigger.save(const FajrAlarmPreference(offsetMinutes: 30));
    await _openAlarm(tester, noTrigger);
    expect(find.text('No upcoming alarm for this offset.'), findsOneWidget);
    expect(find.text('30 minutes after Fajr'), findsOneWidget);
    expect(_slider, findsOneWidget);
  });

  testWidgets('shows loading while reconciliation is pending', (tester) async {
    final alarm = _FajrAlarm(clock: () => _now, windows: _defaultWindows);
    await _openAlarm(tester, alarm);
    expect(find.text('06:40'), findsOneWidget);

    alarm.holdReconcile = Completer<void>();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.text('Loading the wake-up alarm…'), findsOneWidget);

    alarm.holdReconcile!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Loading the wake-up alarm…'), findsNothing);
    expect(find.text('06:40'), findsOneWidget);
  });

  testWidgets('load failure offers retry', (tester) async {
    final alarm = _FajrAlarm(clock: () => _now, windows: _defaultWindows)
      ..failReconcile = true;
    await _openAlarm(tester, alarm);

    expect(find.text('Could not load the wake-up alarm.'), findsOneWidget);
    alarm.failReconcile = false;
    await _press(tester, find.byKey(const Key('fajr-alarm-retry-load')));
    expect(find.text('Could not load the wake-up alarm.'), findsNothing);
    expect(find.text('06:40'), findsOneWidget);
  });

  testWidgets('held save blocks another edit and a failed save offers retry', (
    tester,
  ) async {
    final alarm = _FajrAlarm(clock: () => _now, windows: _defaultWindows)
      ..holdSave = Completer<void>();
    await _openAlarm(tester, alarm);

    await tester.ensureVisible(_enable);
    await tester.pumpAndSettle();
    await tester.tap(_enable);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Saving wake-up alarm…'), findsOneWidget);
    expect(alarm.saves, hasLength(1));
    final pendingTile = _switchTile(tester);
    expect(pendingTile.onChanged, isNull);
    final pendingSlider = tester.widget<Slider>(_slider);
    expect(pendingSlider.onChanged, isNull);
    await tester.tap(_enable, warnIfMissed: false);
    await tester.pump();
    expect(alarm.saves, hasLength(1));

    alarm
      ..holdSave!.complete()
      ..holdSave = null;
    await tester.pumpAndSettle();
    expect(_isEnabled(tester), isTrue);
    expect(find.text('Saving wake-up alarm…'), findsNothing);
    expect(alarm.pending, DateTime.utc(2026, 12, 7, 1, 40));

    alarm.failBeforeSave = true;
    await _toggle(tester);
    expect(alarm.saves, hasLength(2));
    expect(alarm.saves.last.enabled, isFalse);
    expect(_isEnabled(tester), isTrue);
    expect((await alarm.read()).preference.enabled, isTrue);
    expect(find.text('Could not save the wake-up alarm.'), findsOneWidget);

    alarm.failBeforeSave = false;
    await _press(tester, find.byKey(const Key('fajr-alarm-retry-save')));
    expect(alarm.saves, hasLength(3));
    expect(alarm.saves.last.enabled, isFalse);
    expect(_isEnabled(tester), isFalse);
    expect(alarm.pending, isNull);
    expect(find.text('Could not save the wake-up alarm.'), findsNothing);
  });

  testWidgets('an unreadable post-save state blocks edits until reload', (
    tester,
  ) async {
    final alarm = _FajrAlarm(clock: () => _now, windows: _defaultWindows);
    await _openAlarm(tester, alarm);

    alarm
      ..failAfterSave = true
      ..failRead = true;
    await _toggle(tester);
    expect(alarm.saves, hasLength(1));
    expect(_isEnabled(tester), isFalse);
    expect(_switchTile(tester).onChanged, isNull);
    expect(tester.widget<Slider>(_slider).onChanged, isNull);
    expect(
      find.text('Saved alarm not confirmed. Reload to continue.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('fajr-alarm-retry-save')), findsNothing);

    await _press(tester, find.byKey(const Key('fajr-alarm-reload')));
    expect(
      find.text('Saved alarm not confirmed. Reload to continue.'),
      findsOneWidget,
    );
    expect(_switchTile(tester).onChanged, isNull);

    alarm.failRead = false;
    await _press(tester, find.byKey(const Key('fajr-alarm-reload')));
    expect(
      find.text('Saved alarm not confirmed. Reload to continue.'),
      findsNothing,
    );
    expect(_isEnabled(tester), isTrue);
    expect(_switchTile(tester).onChanged, isNotNull);
    expect(tester.widget<Slider>(_slider).onChanged, isNotNull);
    expect(alarm.pending, DateTime.utc(2026, 12, 7, 1, 40));
  });

  testWidgets('refreshes the preview when its trigger elapses', (tester) async {
    final clock = FakeClock(_now);
    final alarm = _FajrAlarm(clock: clock.call, windows: _defaultWindows);
    await _openAlarm(tester, alarm);
    await _toggle(tester);
    expect(find.text('06:40'), findsOneWidget);

    clock.advance(const Duration(minutes: 40));
    await tester.pump(const Duration(minutes: 40));
    await tester.pumpAndSettle();

    expect(alarm.pending, DateTime.utc(2026, 12, 8, 1, 45));
    expect(find.text('06:45'), findsOneWidget);
    expect(find.text('Tuesday, December 8, 2026'), findsOneWidget);
    expect(find.text('06:40'), findsNothing);
  });

  testWidgets('refreshes today maximum at the confirmed city midnight', (
    tester,
  ) async {
    final clock = FakeClock(DateTime.utc(2026, 12, 7, 18, 59));
    List<FajrAlarmWindow> windows() =>
        clock.now.isBefore(DateTime.utc(2026, 12, 7, 19))
        ? _defaultWindows()
        : [_defaultWindows()[1]];
    final alarm = _FajrAlarm(clock: clock.call, windows: windows);
    await _openAlarm(tester, alarm);
    expect(find.text('06:45'), findsOneWidget);
    expect(
      find.text("Today's window: up to 29 minutes after Fajr."),
      findsOneWidget,
    );

    clock.advance(const Duration(minutes: 1));
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();

    expect(
      find.text("Today's window: up to 34 minutes after Fajr."),
      findsOneWidget,
    );
  });

  testWidgets('Russian plural forms keep 21 and 31 minute counts', (
    tester,
  ) async {
    final alarm = _FajrAlarm(
      clock: () => _now,
      windows: () => [
        (
          fajr: DateTime.utc(2026, 12, 7, 1, 30),
          sunrise: DateTime.utc(2026, 12, 7, 2, 2),
        ),
      ],
    );
    await alarm.save(const FajrAlarmPreference(offsetMinutes: 21));
    await _openAlarm(tester, alarm, locale: 'ru');

    expect(find.text('21 минуту после Фаджра'), findsOneWidget);
    expect(
      find.text('Сегодня можно до 31 минуты после Фаджра.'),
      findsOneWidget,
    );
  });

  testWidgets('a reconciliation failure after persistence shows stored state '
      'and retries', (tester) async {
    final alarm = _FajrAlarm(clock: () => _now, windows: _defaultWindows)
      ..failAfterSave = true;
    await _openAlarm(tester, alarm);

    await _toggle(tester);
    expect(alarm.saves, hasLength(1));
    expect((await alarm.read()).preference.enabled, isTrue);
    expect(alarm.pending, DateTime.utc(2026, 12, 7, 1, 40));
    expect(_isEnabled(tester), isTrue);
    expect(find.text('Could not save the wake-up alarm.'), findsOneWidget);

    alarm.failAfterSave = false;
    await _press(tester, find.byKey(const Key('fajr-alarm-retry-save')));
    expect(alarm.saves, hasLength(2));
    expect(alarm.pending, DateTime.utc(2026, 12, 7, 1, 40));
    expect(find.text('Could not save the wake-up alarm.'), findsNothing);
  });

  for (final (locale, title, offset) in const [
    ('en', 'Fajr alarm', '10 minutes after Fajr'),
    ('ru', 'Будильник на Фаджр', '10 минут после Фаджра'),
    ('uz', 'Bomdod budilnigi', 'Bomdoddan 10 daqiqa keyin'),
    ('uz_Cyrl', 'Бомдод будильниги', 'Бомдоддан 10 дақиқа кейин'),
  ]) {
    for (final theme in ['light', 'dark']) {
      testWidgets('$locale $theme renders at 320 x 568 with 2x text', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(320, 568);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        final alarm = _FajrAlarm(clock: () => _now, windows: _defaultWindows);
        await _openAlarm(tester, alarm, locale: locale, theme: theme);

        expect(find.text(title), findsOneWidget);
        await tester.scrollUntilVisible(_slider, 120);
        await tester.scrollUntilVisible(find.text(offset), 120);
        expect(find.text(offset), findsOneWidget);
        expect(tester.takeException(), isNull, reason: '$locale $theme');
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      });
    }
  }
}
