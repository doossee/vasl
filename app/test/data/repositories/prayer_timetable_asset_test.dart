import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/data/repositories/prayer_timetable_asset.dart';
import 'package:vasl/domain/models/prayer_timetable.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'the bundled table covers 366 days for all fourteen regional centres',
    () async {
      final table = RegionalPrayerTable.decode(
        await rootBundle.loadString(regionalPrayerTimetableAsset),
      );
      const ids = [
        601294,
        1215957,
        1216265,
        1216311,
        1217662,
        1512473,
        1512524,
        1512569,
        1513131,
        1513157,
        1513886,
        1513966,
        1514019,
        1514588,
      ];
      for (final id in ids) {
        for (var offset = 0; offset < 366; offset++) {
          final day = DateTime.utc(2026, 12, 7 + offset);
          final row = table.find(id, day);
          expect(row?.localMinutes, hasLength(6), reason: '$id $day');
          expect(
            row?.source,
            id == 1512569 && offset == 0
                ? PrayerTimetableSource.muslimBoard
                : PrayerTimetableSource.regionalSnapshot,
          );
        }
        expect(table.find(id, DateTime.utc(2027, 12, 8)), isNull);
      }
      expect(table.find(2950159, DateTime.utc(2026, 12, 7)), isNull);
      expect(table.find(1512569, DateTime.utc(2026, 12, 6))?.localMinutes, [
        369,
        449,
        739,
        912,
        1017,
        1095,
      ]);
      expect(table.find(1512569, DateTime.utc(2026, 12, 7))?.localMinutes, [
        370,
        450,
        740,
        912,
        1016,
        1095,
      ]);
      expect(table.find(1216265, DateTime.utc(2026, 12, 7))?.localMinutes, [
        376,
        459,
        743,
        927,
        1032,
        1111,
      ]);
      expect(table.find(1217662, DateTime.utc(2027, 12, 7))?.localMinutes, [
        386,
        469,
        754,
        937,
        1042,
        1121,
      ]);
    },
  );
}
