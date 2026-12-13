import 'package:material_ui/material_ui.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../domain/models/prayer_civil_time.dart';
import '../../../domain/models/prayer_timetable.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_theme.dart';
import '../../core/theme/vasl_tokens.dart';

class PrayerAdditionalTimesSection extends StatelessWidget {
  const PrayerAdditionalTimesSection({super.key, required this.timetable});

  final PrayerTimetable timetable;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dates = MaterialLocalizations.of(context);
    final zone = prayerTimeZone(timetable.city.timeZoneId);
    final theme = Theme.of(context).textTheme;
    final muted = VaslColors.of(context).muted;
    final additional = timetable.additionalTimes;
    final rows = [
      (l10n.prayerAdditionalDuha, additional?.duha),
      (l10n.prayerAdditionalMiddleOfNight, additional?.middleOfNight),
      (l10n.prayerAdditionalLastThird, additional?.lastThird),
    ];

    String formatTime(DateTime? instant) {
      if (instant == null) return l10n.prayerTimetableUnavailable;
      final local = tz.TZDateTime.from(instant, zone);
      final clockTime = dates.formatTimeOfDay(
        TimeOfDay.fromDateTime(local),
        alwaysUse24HourFormat: true,
      );
      final civilDay = DateTime.utc(local.year, local.month, local.day);
      if (civilDay == timetable.date) return clockTime;
      return l10n.prayerAdditionalTimeOnDate(
        clockTime,
        dates.formatMediumDate(local),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          container: true,
          header: true,
          child: Text(
            l10n.prayerAdditionalTimesTitle,
            style: theme.titleMedium,
          ),
        ),
        const SizedBox(height: VaslSpace.s8),
        for (final (label, instant) in rows) ...[
          const Divider(height: VaslSize.hairline),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: VaslSpace.s12),
            child: MergeSemantics(
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: VaslSpace.s12,
                runSpacing: VaslSpace.s4,
                children: [
                  Text(label, style: theme.bodyLarge),
                  Text(
                    formatTime(instant),
                    style: theme.bodyLarge?.copyWith(color: muted),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
