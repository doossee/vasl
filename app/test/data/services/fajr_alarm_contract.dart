import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/data/services/notifications/fajr_alarm.dart';
import 'package:vasl/domain/models/fajr_alarm.dart';

typedef FajrAlarmFixture = ({
  FajrAlarm service,
  DateTime? Function() pending,
  int Function() scheduleCount,
  void Function(FajrAlarmBlock?) setBlock,
});
typedef FajrAlarmFixtureFactory = FajrAlarmFixture Function(
  DateTime Function() clock,
  List<FajrAlarmWindow> Function() windows,
);

void fajrAlarmContract(FajrAlarmFixtureFactory makeFixture) {
  group('Fajr alarm contract', () {
    late DateTime now;
    late List<FajrAlarmWindow> windows;
    late FajrAlarmFixture fixture;
    late FajrAlarm service;

    FajrAlarmWindow window(
      int day,
      int fajrMinute,
      int sunriseHour,
      int sunriseMinute,
    ) => (
      fajr: DateTime.utc(2026, 12, day, 1, fajrMinute),
      sunrise: DateTime.utc(2026, 12, day, sunriseHour, sunriseMinute),
    );

    setUp(() {
      now = DateTime.utc(2026, 12, 7, 1);
      windows = [window(7, 30, 2, 0), window(8, 32, 2, 10)];
      fixture = makeFixture(() => now, () => windows);
      service = fixture.service;
    });

    test('a disabled default previews 01:40 without scheduling', () async {
      final state = await service.read();
      expect(state.preference.enabled, isFalse);
      expect(state.preference.offsetMinutes, 10);
      expect(state.maximumOffsetMinutes, 29);
      expect(state.next?.at, DateTime.utc(2026, 12, 7, 1, 40));
      expect(fixture.pending(), isNull);
    });

    test(
      'a shortened window preserves the offset and skips the date',
      () async {
        windows = [windows.first, window(8, 35, 2, 10)];
        final state = await service.save(
          const FajrAlarmPreference(enabled: true, offsetMinutes: 30),
        );
        expect(state.preference.offsetMinutes, 30);
        expect(state.next?.at, DateTime.utc(2026, 12, 8, 2, 5));
        expect(fixture.pending(), state.next?.at);
      },
    );

    test('the confirmed city replaces the alarm only once', () async {
      await service.save(
        const FajrAlarmPreference(enabled: true, offsetMinutes: 20),
      );
      expect(fixture.pending(), DateTime.utc(2026, 12, 7, 1, 50));
      windows = [window(7, 45, 2, 30)];
      await service.reconcile();
      await service.reconcile();
      expect(fixture.pending(), DateTime.utc(2026, 12, 7, 2, 5));
      expect(fixture.scheduleCount(), 2);
    });

    test('an elapsed trigger is replaced with the next date', () async {
      await service.save(const FajrAlarmPreference(enabled: true));
      now = DateTime.utc(2026, 12, 7, 1, 40);
      await service.reconcile();
      expect(fixture.pending(), DateTime.utc(2026, 12, 8, 1, 42));
    });

    test('disabling clears the pending wake-up alarm', () async {
      await service.save(
        const FajrAlarmPreference(enabled: true, offsetMinutes: 20),
      );
      expect(fixture.pending(), DateTime.utc(2026, 12, 7, 1, 50));
      await service.save(const FajrAlarmPreference(offsetMinutes: 20));
      expect(fixture.pending(), isNull);
    });

    test(
      'denied exact alarm access clears pending and reports the failure',
      () async {
        await service.save(
          const FajrAlarmPreference(enabled: true, offsetMinutes: 20),
        );
        expect(fixture.pending(), DateTime.utc(2026, 12, 7, 1, 50));
        fixture.setBlock(FajrAlarmBlock.exactAlarms);
        final state = await service.reconcile();
        expect(state.block, FajrAlarmBlock.exactAlarms);
        expect(fixture.pending(), isNull);
      },
    );
  });
}
