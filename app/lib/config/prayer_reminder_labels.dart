import 'dart:ui';

import 'package:flutter/widgets.dart' show basicLocaleListResolution;
import 'package:vasl/domain/models/prayer_timetable.dart';
import 'package:vasl/l10n/app_localizations.dart';

({String title, String channel}) prayerReminderLabels(
  PrayerTime prayer, {
  required String? storedLocale,
  required List<Locale> deviceLocales,
}) {
  final supported = AppLocalizations.supportedLocales;
  final chosenTag = storedLocale?.replaceAll('_', '-');
  final locale =
      supported
          .where((locale) => locale.toLanguageTag() == chosenTag)
          .firstOrNull ??
      basicLocaleListResolution(deviceLocales, supported);
  final strings = lookupAppLocalizations(locale);
  final title = switch (prayer) {
    PrayerTime.fajr => strings.prayerReminderFajr,
    PrayerTime.dhuhr => strings.prayerReminderDhuhr,
    PrayerTime.asr => strings.prayerReminderAsr,
    PrayerTime.maghrib => strings.prayerReminderMaghrib,
    PrayerTime.isha => strings.prayerReminderIsha,
    PrayerTime.sunrise => throw ArgumentError.value(prayer, 'prayer'),
  };
  return (title: title, channel: strings.prayerRemindersTitle);
}
