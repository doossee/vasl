enum FajrAlarmBlock { unsupported, notifications, exactAlarms }

class FajrAlarmPreference {
  const FajrAlarmPreference({this.enabled = false, this.offsetMinutes = 10});

  final bool enabled;
  final int offsetMinutes;
}

typedef FajrAlarmPreview = ({DateTime fajr, DateTime sunrise, DateTime at});
typedef FajrAlarmWindow = ({DateTime? fajr, DateTime? sunrise});
typedef FajrAlarmState = ({
  FajrAlarmPreference preference,
  int? maximumOffsetMinutes,
  FajrAlarmPreview? next,
  FajrAlarmBlock? block,
});

int? maxFajrAlarmOffset(DateTime? fajr, DateTime? sunrise) {
  if (fajr == null || sunrise == null) return null;
  final latest = sunrise.subtract(const Duration(minutes: 1));
  if (latest.isBefore(fajr)) return null;
  return latest.difference(fajr).inMinutes;
}

FajrAlarmPreview? previewFajrAlarm({
  required DateTime? fajr,
  required DateTime? sunrise,
  required DateTime now,
  required int offsetMinutes,
}) {
  if (fajr == null || sunrise == null || offsetMinutes < 0) return null;
  final maximum = maxFajrAlarmOffset(fajr, sunrise);
  if (maximum == null || offsetMinutes > maximum) return null;
  final at = fajr.add(Duration(minutes: offsetMinutes));
  return at.isAfter(now)
      ? (fajr: fajr.toUtc(), sunrise: sunrise.toUtc(), at: at.toUtc())
      : null;
}
