import 'dart:convert';
import 'dart:io';

const _uzbekistanSeatCodes = {'PPLC', 'PPLA', 'PPLA2', 'PPLA3', 'PPLA4'};

void main(List<String> arguments) {
  if (arguments.length != 4) {
    stderr.writeln(
      'Usage: dart run tool/import_prayer_cities.dart '
      '<cities15000.txt> <UZ.txt> <timeZones.txt> <output.json>',
    );
    exitCode = 64;
    return;
  }

  final zones = File(arguments[2]).readAsLinesSync().skip(1);
  final result = importPrayerCities(
    world: File(arguments[0]).readAsLinesSync(),
    uzbekistan: File(arguments[1]).readAsLinesSync(),
    timeZones: {
      for (final zone in zones)
        if (zone.isNotEmpty) zone.split('\t')[1],
    },
  );
  File(arguments[3])
      .writeAsStringSync('[\n${result.map(jsonEncode).join(',\n')}\n]\n');
  stdout.writeln('Wrote ${result.length} cities.');
}

List<Map<String, Object>> importPrayerCities({
  required Iterable<String> world,
  required Iterable<String> uzbekistan,
  required Set<String> timeZones,
}) {
  final cities = <int, Map<String, Object>>{};

  void addRows(Iterable<String> lines, {required bool uzbekSeatsOnly}) {
    for (final line in lines) {
      final fields = line.split('\t');
      if (fields.length < 19 || fields[6] != 'P') continue;
      if (uzbekSeatsOnly &&
          (fields[8] != 'UZ' || !_uzbekistanSeatCodes.contains(fields[7]))) {
        continue;
      }
      final id = int.tryParse(fields[0]);
      final latitude = double.tryParse(fields[4]);
      final longitude = double.tryParse(fields[5]);
      final timeZone = fields[17];

      if (id == null ||
          id <= 0 ||
          fields[1].isEmpty ||
          fields[8].length != 2 ||
          !_validCoordinate(latitude, 90) ||
          !_validCoordinate(longitude, 180) ||
          !timeZones.contains(timeZone)) {
        continue;
      }
      cities.putIfAbsent(
        id,
        () => {
          'id': id,
          'name': fields[1],
          'countryCode': fields[8],
          'administrativeCode': fields[10],
          'latitude': latitude!,
          'longitude': longitude!,
          'timeZoneId': timeZone,
          'names': [
            for (final name in {fields[1], fields[2], ...fields[3].split(',')})
              if (name.isNotEmpty) name,
          ],
        },
      );
    }
  }

  addRows(world, uzbekSeatsOnly: false);
  addRows(uzbekistan, uzbekSeatsOnly: true);
  final ids = cities.keys.toList()..sort();
  return [for (final id in ids) cities[id]!];
}

bool _validCoordinate(double? value, double limit) =>
    value != null && value.isFinite && value.abs() <= limit;
