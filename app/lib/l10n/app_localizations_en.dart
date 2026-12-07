// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'vasl';

  @override
  String get tabHome => 'Home';

  @override
  String get tabZikr => 'Zikr';

  @override
  String get tabSettings => 'Settings';

  @override
  String get zikrToday => 'zikr today';

  @override
  String get ringNotConnected => 'ring not connected';

  @override
  String ofTarget(int n) {
    return 'of $n';
  }

  @override
  String totalCount(int n) {
    return 'total $n';
  }

  @override
  String get sourceScreen => 'screen';

  @override
  String get customZikr => 'Custom zikr';

  @override
  String get phrase => 'Phrase';

  @override
  String get target => 'Target';

  @override
  String get phraseRequired => 'Enter a phrase';

  @override
  String get targetRange => 'A number from 1 to 99999';

  @override
  String get save => 'Save';

  @override
  String get history => 'History';

  @override
  String get day => 'Day';

  @override
  String get week => 'Week';

  @override
  String get month => 'Month';

  @override
  String get saveFailed => 'Couldn\'t save the count. Check free space.';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'Phone language';

  @override
  String get undo => '−1';

  @override
  String countOfTarget(int count, int target) {
    return '$count of $target';
  }

  @override
  String deleteCustomTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get readyZikrs => 'Ready-made zikrs';

  @override
  String get myZikrs => 'My zikrs';

  @override
  String get zikrDone => 'Zikr complete';

  @override
  String get prayerRemindersTitle => 'Prayer reminders';

  @override
  String get prayerReminderFajr => 'Fajr';

  @override
  String get prayerReminderDhuhr => 'Dhuhr';

  @override
  String get prayerReminderAsr => 'Asr';

  @override
  String get prayerReminderMaghrib => 'Maghrib';

  @override
  String get prayerReminderIsha => 'Isha';
}
