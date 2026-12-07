import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/domain/models/fajr_alarm.dart';

void main() {
  group('Requirement: Preview within the Fajr window', () {
    final fajr = DateTime.utc(2026, 12, 7, 1, 30);
    final sunrise = DateTime.utc(2026, 12, 7, 2);
    final now = DateTime.utc(2026, 12, 7, 1);

    FajrAlarmPreview? preview(int offset, {DateTime? current}) =>
        previewFajrAlarm(
          fajr: fajr,
          sunrise: sunrise,
          now: current ?? now,
          offsetMinutes: offset,
        );

    test('the initial offset previews 01:40 UTC', () {
      const preference = FajrAlarmPreference();
      expect(preference.enabled, isFalse);
      expect(preference.offsetMinutes, 10);
      expect(
        preview(preference.offsetMinutes)?.at,
        DateTime.utc(2026, 12, 7, 1, 40),
      );
    });

    test('the window includes Fajr and ends one minute before sunrise', () {
      expect(maxFajrAlarmOffset(fajr, sunrise), 29);
      expect(preview(0)?.at, fajr);
      expect(preview(29)?.at, DateTime.utc(2026, 12, 7, 1, 59));
      expect(preview(30), isNull);
      expect(preview(31), isNull);
    });

    test('a trigger equal to the current instant has passed', () {
      expect(preview(0, current: fajr), isNull);
    });
  });
}
