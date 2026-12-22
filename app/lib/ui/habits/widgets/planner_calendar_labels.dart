import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';

// Material's Uzbek dates fall back to Latin. Keep the app's script-sensitive
// labels for Cyrillic while preserving the platform formats in other locales.
String plannerMonthLabel(BuildContext context, DateTime date) {
  final l10n = AppLocalizations.of(context);
  if (l10n.localeName != 'uz_Cyrl') {
    return MaterialLocalizations.of(context).formatMonthYear(date);
  }
  return l10n.plannerMonthHeading(
    l10n.plannerMonthName('m${date.month}'),
    date.year.toString(),
  );
}

String plannerFullDateLabel(BuildContext context, DateTime date) {
  final l10n = AppLocalizations.of(context);
  if (l10n.localeName != 'uz_Cyrl') {
    return MaterialLocalizations.of(context).formatFullDate(date);
  }
  return l10n.plannerFullDate(
    date.day.toString(),
    l10n.plannerMonthName('m${date.month}'),
    l10n.plannerWeekdayName('d${date.weekday}'),
    date.year.toString(),
  );
}

String plannerNarrowWeekday(BuildContext context, int weekday) {
  final l10n = AppLocalizations.of(context);
  if (l10n.localeName == 'uz_Cyrl') {
    return l10n.plannerWeekdayName('d$weekday').substring(0, 1).toUpperCase();
  }
  return MaterialLocalizations.of(context)
      .narrowWeekdays[weekday % DateTime.daysPerWeek];
}
