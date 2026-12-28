import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/services/notifications/fajr_alarm.dart';
import 'package:vasl/data/services/notifications/prayer_reminder_channel.dart';
import 'package:vasl/data/services/widgets/prayer_widget_snapshots.dart';
import 'package:vasl/domain/models/fajr_alarm.dart';
import 'package:vasl/domain/models/prayer_reminder.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';
import 'package:vasl/domain/models/prayer_widget_snapshot.dart';

import '../data/repositories/prayer_location_repository_contract.dart'
    show tashkent;

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  late List<MethodCall> reminderCalls;

  setUp(() {
    reminderCalls = [];
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      prayerReminderChannel,
      (call) async {
        reminderCalls.add(call);
        return switch (call.method) {
          'status' => {
            'notificationsAllowed': false,
            'exactAlarmsAllowed': false,
            'batteryRestricted': false,
          },
          'pending' => <String, Object?>{},
          _ => null,
        };
      },
    );
  });

  tearDown(() {
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      prayerReminderChannel,
      null,
    );
  });

  Future<ProviderContainer> container({
    required _MemoryPreferences preferences,
    required _SpyWidgetSnapshots widgets,
    required _SpyFajrAlarm fajrAlarm,
  }) async {
    final value = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        prayerWidgetSnapshotsProvider.overrideWithValue(widgets),
        fajrAlarmProvider.overrideWithValue(fajrAlarm),
      ],
    );
    addTearDown(value.dispose);
    return value;
  }

  test(
    'selecting a prayer city refreshes reminders, widgets and Fajr alarm',
    () async {
      final preferences = _MemoryPreferences();
      final widgets = _SpyWidgetSnapshots();
      final fajrAlarm = _SpyFajrAlarm();
      final app = await container(
        preferences: preferences,
        widgets: widgets,
        fajrAlarm: fajrAlarm,
      );

      final location = app.read(prayerLocationRepositoryProvider);
      await location.selectCity(tashkent.id);

      expect((await location.loadSelectedCity())?.id, tashkent.id);
      expect(widgets.refreshes, 1);
      expect(fajrAlarm.reconciliations, 1);
      expect(
        reminderCalls.map((call) => call.method),
        containsAll(['status', 'pending']),
      );
    },
  );

  test(
    'saving calculation settings refreshes reminders, widgets and Fajr alarm',
    () async {
      final preferences = _MemoryPreferences();
      final widgets = _SpyWidgetSnapshots();
      final fajrAlarm = _SpyFajrAlarm();
      final app = await container(
        preferences: preferences,
        widgets: widgets,
        fajrAlarm: fajrAlarm,
      );

      final repository = app.read(prayerRepositoryProvider);
      await repository.saveSettings(
        PrayerCalculationSettings(method: PrayerMethod.karachi),
      );

      expect((await repository.loadSettings()).method, PrayerMethod.karachi);
      expect(widgets.refreshes, 1);
      expect(fajrAlarm.reconciliations, 1);
      expect(
        reminderCalls.map((call) => call.method),
        containsAll(['status', 'pending']),
      );
    },
  );
}

class _MemoryPreferences implements SharedPreferencesAsync {
  final _ints = <String, int>{};
  final _strings = <String, String>{};

  @override
  Future<int?> getInt(String key) async => _ints[key];

  @override
  Future<void> setInt(String key, int value) async {
    _ints[key] = value;
  }

  @override
  Future<String?> getString(String key) async => _strings[key];

  @override
  Future<void> setString(String key, String value) async {
    _strings[key] = value;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SpyWidgetSnapshots implements PrayerWidgetSnapshots {
  int refreshes = 0;

  @override
  Future<PrayerWidgetState> read() async =>
      PrayerWidgetState.at(null, DateTime.utc(2026, 12, 7));

  @override
  Future<void> refresh() async {
    refreshes++;
  }
}

class _SpyFajrAlarm implements FajrAlarm {
  int reconciliations = 0;

  @override
  Future<FajrAlarmState> read() async => (
    preference: const FajrAlarmPreference(),
    maximumOffsetMinutes: null,
    next: null,
    block: null,
  );

  @override
  Future<FajrAlarmState> save(FajrAlarmPreference preference) => read();

  @override
  Future<FajrAlarmState> reconcile() async {
    reconciliations++;
    return read();
  }

  @override
  Future<void> openSettings(PrayerReminderRecovery recovery) async {}
}
