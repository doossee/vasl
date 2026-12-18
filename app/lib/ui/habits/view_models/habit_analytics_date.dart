import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../config/dependencies.dart';
import '../../../domain/models/prayer_civil_time.dart';
import '../../prayer/view_models/prayer_location_view_model.dart';

Future<DateTime> lastClosedHabitDate(Ref ref) async {
  final clock = ref.watch(clockProvider);
  final city = await ref.watch(prayerCityProvider.future);
  final now = clock();
  final local = city == null
      ? now.toLocal()
      : tz.TZDateTime.from(now, prayerTimeZone(city.timeZoneId));
  return DateTime.utc(local.year, local.month, local.day - 1);
}
