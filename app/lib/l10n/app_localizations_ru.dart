// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'vasl';

  @override
  String get tabHome => 'Главная';

  @override
  String get tabZikr => 'Зикр';

  @override
  String get tabSettings => 'Настройки';

  @override
  String get zikrToday => 'зикр сегодня';

  @override
  String get ringNotConnected => 'кольцо не подключено';

  @override
  String ofTarget(int n) {
    return 'из $n';
  }

  @override
  String totalCount(int n) {
    return 'всего $n';
  }

  @override
  String get sourceScreen => 'экран';

  @override
  String get customZikr => 'Свой зикр';

  @override
  String get phrase => 'Фраза';

  @override
  String get target => 'Цель';

  @override
  String get phraseRequired => 'Введите фразу';

  @override
  String get targetRange => 'Число от 1 до 99999';

  @override
  String get save => 'Сохранить';

  @override
  String get history => 'История';

  @override
  String get day => 'День';

  @override
  String get week => 'Неделя';

  @override
  String get month => 'Месяц';

  @override
  String get saveFailed =>
      'Не удалось сохранить счёт. Проверьте свободное место.';

  @override
  String get theme => 'Тема';

  @override
  String get themeSystem => 'Системная';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get language => 'Язык';

  @override
  String get languageSystem => 'Как в телефоне';

  @override
  String get undo => '−1';

  @override
  String countOfTarget(int count, int target) {
    return '$count из $target';
  }

  @override
  String deleteCustomTitle(String name) {
    return 'Удалить «$name»?';
  }

  @override
  String get delete => 'Удалить';

  @override
  String get cancel => 'Отмена';

  @override
  String get readyZikrs => 'Готовые зикры';

  @override
  String get myZikrs => 'Мои зикры';

  @override
  String get zikrDone => 'Зикр завершён';

  @override
  String get prayerRemindersTitle => 'Напоминания о намазе';

  @override
  String get prayerReminderFajr => 'Фаджр';

  @override
  String get prayerReminderDhuhr => 'Зухр';

  @override
  String get prayerReminderAsr => 'Аср';

  @override
  String get prayerReminderMaghrib => 'Магриб';

  @override
  String get prayerReminderIsha => 'Иша';

  @override
  String get prayerCityTitle => 'Город для намаза';

  @override
  String get prayerCityChoose => 'Выберите город';

  @override
  String get prayerCitySearch => 'Поиск города';

  @override
  String get prayerCityUseLocation => 'Использовать моё местоположение';

  @override
  String get prayerCityLocationDenied =>
      'Нет доступа к местоположению. Найдите город вручную.';

  @override
  String get prayerCityLocationBlocked =>
      'Разрешите доступ в настройках устройства или найдите город вручную.';

  @override
  String get prayerCityLocationDisabled =>
      'Включите геолокацию на устройстве или найдите город вручную.';

  @override
  String get prayerCityLocationAvailable => 'Местоположение доступно.';

  @override
  String get prayerCityLocationError =>
      'Не удалось проверить местоположение. Найдите город вручную.';

  @override
  String get prayerCityNoResults => 'Города не найдены.';

  @override
  String get prayerCitySearchError => 'Не удалось найти города.';

  @override
  String get prayerCityLoadError => 'Не удалось загрузить город для намаза.';

  @override
  String get prayerCitySaveError => 'Не удалось сохранить город для намаза.';

  @override
  String prayerCitySuggestion(String city) {
    return 'Использовать город $city для расчёта времени намаза?';
  }

  @override
  String prayerCityCurrent(String city) {
    return 'Текущий город: $city';
  }

  @override
  String get prayerCityConfirm => 'Выбрать этот город';
}
