// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Uzbek (`uz`).
class AppLocalizationsUz extends AppLocalizations {
  AppLocalizationsUz([String locale = 'uz']) : super(locale);

  @override
  String get appName => 'vasl';

  @override
  String get tabHome => 'Bosh sahifa';

  @override
  String get tabZikr => 'Zikr';

  @override
  String get tabSettings => 'Sozlamalar';

  @override
  String get zikrToday => 'bugungi zikr';

  @override
  String get ringNotConnected => 'uzuk ulanmagan';

  @override
  String ofTarget(int n) {
    return '$n dan';
  }

  @override
  String totalCount(int n) {
    return 'jami $n';
  }

  @override
  String get sourceScreen => 'ekran';

  @override
  String get customZikr => 'O‘z zikrim';

  @override
  String get phrase => 'Ibora';

  @override
  String get target => 'Maqsad';

  @override
  String get phraseRequired => 'Iborani kiriting';

  @override
  String get targetRange => '1 dan 99999 gacha son';

  @override
  String get save => 'Saqlash';

  @override
  String get history => 'Tarix';

  @override
  String get day => 'Kun';

  @override
  String get week => 'Hafta';

  @override
  String get month => 'Oy';

  @override
  String get saveFailed => 'Hisob saqlanmadi. Bo‘sh joyni tekshiring.';

  @override
  String get theme => 'Mavzu';

  @override
  String get themeSystem => 'Tizim';

  @override
  String get themeLight => 'Yorug‘';

  @override
  String get themeDark => 'Tungi';

  @override
  String get language => 'Til';

  @override
  String get languageSystem => 'Telefondagidek';

  @override
  String get undo => '−1';

  @override
  String countOfTarget(int count, int target) {
    return '$target dan $count';
  }

  @override
  String deleteCustomTitle(String name) {
    return '«$name» o‘chirilsinmi?';
  }

  @override
  String get delete => 'O‘chirish';

  @override
  String get cancel => 'Bekor qilish';

  @override
  String get readyZikrs => 'Tayyor zikrlar';

  @override
  String get myZikrs => 'Mening zikrlarim';

  @override
  String get zikrDone => 'Zikr yakunlandi';

  @override
  String get prayerRemindersTitle => 'Namoz eslatmalari';

  @override
  String get prayerReminderFajr => 'Bomdod';

  @override
  String get prayerReminderDhuhr => 'Peshin';

  @override
  String get prayerReminderAsr => 'Asr';

  @override
  String get prayerReminderMaghrib => 'Shom';

  @override
  String get prayerReminderIsha => 'Xufton';
}

/// The translations for Uzbek, using the Cyrillic script (`uz_Cyrl`).
class AppLocalizationsUzCyrl extends AppLocalizationsUz {
  AppLocalizationsUzCyrl() : super('uz_Cyrl');

  @override
  String get appName => 'vasl';

  @override
  String get tabHome => 'Бош саҳифа';

  @override
  String get tabZikr => 'Зикр';

  @override
  String get tabSettings => 'Созламалар';

  @override
  String get zikrToday => 'бугунги зикр';

  @override
  String get ringNotConnected => 'узук уланмаган';

  @override
  String ofTarget(int n) {
    return '$n дан';
  }

  @override
  String totalCount(int n) {
    return 'жами $n';
  }

  @override
  String get sourceScreen => 'экран';

  @override
  String get customZikr => 'Ўз зикрим';

  @override
  String get phrase => 'Ибора';

  @override
  String get target => 'Мақсад';

  @override
  String get phraseRequired => 'Иборани киритинг';

  @override
  String get targetRange => '1 дан 99999 гача сон';

  @override
  String get save => 'Сақлаш';

  @override
  String get history => 'Тарих';

  @override
  String get day => 'Кун';

  @override
  String get week => 'Ҳафта';

  @override
  String get month => 'Ой';

  @override
  String get saveFailed => 'Ҳисоб сақланмади. Бўш жойни текширинг.';

  @override
  String get theme => 'Мавзу';

  @override
  String get themeSystem => 'Тизим';

  @override
  String get themeLight => 'Ёруғ';

  @override
  String get themeDark => 'Тунги';

  @override
  String get language => 'Тил';

  @override
  String get languageSystem => 'Телефондагидек';

  @override
  String get undo => '−1';

  @override
  String countOfTarget(int count, int target) {
    return '$target дан $count';
  }

  @override
  String deleteCustomTitle(String name) {
    return '«$name» ўчирилсинми?';
  }

  @override
  String get delete => 'Ўчириш';

  @override
  String get cancel => 'Бекор қилиш';

  @override
  String get readyZikrs => 'Тайёр зикрлар';

  @override
  String get myZikrs => 'Менинг зикрларим';

  @override
  String get zikrDone => 'Зикр якунланди';

  @override
  String get prayerRemindersTitle => 'Намоз эслатмалари';

  @override
  String get prayerReminderFajr => 'Бомдод';

  @override
  String get prayerReminderDhuhr => 'Пешин';

  @override
  String get prayerReminderAsr => 'Аср';

  @override
  String get prayerReminderMaghrib => 'Шом';

  @override
  String get prayerReminderIsha => 'Хуфтон';
}
