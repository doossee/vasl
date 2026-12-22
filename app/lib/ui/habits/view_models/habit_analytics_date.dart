import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../config/dependencies.dart';
import '../../../domain/models/prayer_city.dart';
import '../../../domain/models/prayer_civil_time.dart';
import '../../prayer/view_models/prayer_location_view_model.dart';

Future<DateTime> lastClosedHabitDate(Ref ref) async {
  final clock = ref.watch(clockProvider);
  final city = await ref.watch(prayerCityProvider.future);
  final local = habitCivilTime(clock(), city);
  return DateTime.utc(local.year, local.month, local.day - 1);
}

DateTime habitCivilTime(DateTime now, PrayerCity? city) => city == null
    ? now.toLocal()
    : tz.TZDateTime.from(now, prayerTimeZone(city.timeZoneId));
