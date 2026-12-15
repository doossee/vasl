import '../../../domain/models/prayer_timetable.dart';
import '../../../l10n/app_localizations.dart';

String prayerName(AppLocalizations l10n, PrayerTime prayer) => switch (prayer) {
  PrayerTime.fajr => l10n.prayerReminderFajr,
  PrayerTime.sunrise => l10n.prayerSunrise,
  PrayerTime.dhuhr => l10n.prayerReminderDhuhr,
  PrayerTime.asr => l10n.prayerReminderAsr,
  PrayerTime.maghrib => l10n.prayerReminderMaghrib,
  PrayerTime.isha => l10n.prayerReminderIsha,
};
