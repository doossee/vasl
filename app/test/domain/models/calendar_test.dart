import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/domain/models/calendar.dart';

void main() {
  final tuesday = DateTime(2026, 11, 24);

  group('Requirement: History ranges', () {
    test('day keys use the local date and zero-padded fields', () {
      expect(dayKey(DateTime(2026, 1, 2, 23, 59, 58)), '2026-01-02');
      expect(dayKey(DateTime(2026, 1, 3, 0, 0, 1)), '2026-01-03');
    });

    test('Day runs from today through today', () {
      expect(rangeFor(HistoryRange.day, tuesday), ('2026-11-24', '2026-11-24'));
    });

    test('Week runs from Monday through Sunday', () {
      expect(rangeFor(HistoryRange.week, tuesday), (
        '2026-11-23',
        '2026-11-29',
      ));
    });

    test('Week can start in the previous year', () {
      expect(rangeFor(HistoryRange.week, DateTime(2028, 1, 2)), (
        '2027-12-27',
        '2028-01-02',
      ));
    });

    test('Month runs from the first through the last day', () {
      expect(rangeFor(HistoryRange.month, tuesday), (
        '2026-11-01',
        '2026-11-30',
      ));
    });

    test('February 2028 ends on the leap day', () {
      expect(rangeFor(HistoryRange.month, DateTime(2028, 2, 14)), (
        '2028-02-01',
        '2028-02-29',
      ));
    });
  });
}
