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
  String get arabicName => 'Арабское название';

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
  String prayerReminderTiming(String timing) {
    return 'Время: $timing';
  }

  @override
  String prayerReminderTimingFor(String prayer) {
    return '$prayer: время напоминания';
  }

  @override
  String get prayerReminderTimingOnTime => 'Вовремя';

  @override
  String prayerReminderTimingMinutesBefore(int minutes) {
    return 'за $minutes мин';
  }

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
  String get prayerReminderPreferences => 'Режимы напоминаний';

  @override
  String get prayerReminderModeOff => 'Выкл.';

  @override
  String get prayerReminderModeVibration => 'Вибрация';

  @override
  String get prayerReminderModeShortAdhan => 'Короткий азан';

  @override
  String get prayerReminderModeFullAdhan => 'Полный азан';

  @override
  String get prayerReminderModeUnconfirmed =>
      'Сохранённый режим не подтверждён';

  @override
  String get prayerReminderDelivery => 'Доставка напоминаний';

  @override
  String get prayerReminderNoTimetable => 'Время намазов пока недоступно.';

  @override
  String get prayerReminderUnsupported =>
      'На этом устройстве доставка напоминаний не поддерживается.';

  @override
  String get prayerReminderDeliveryDisabled =>
      'Доставка напоминаний отключена.';

  @override
  String get prayerReminderNotificationsAllowed => 'Уведомления разрешены';

  @override
  String get prayerReminderNotificationsDenied => 'Уведомления запрещены';

  @override
  String get prayerReminderExactAlarmsAllowed => 'Точные будильники разрешены';

  @override
  String get prayerReminderExactAlarmsDenied => 'Точные будильники запрещены';

  @override
  String get prayerReminderBatteryRestricted => 'Действуют ограничения батареи';

  @override
  String get prayerReminderBatteryUnrestricted => 'Ограничений батареи нет';

  @override
  String get prayerReminderOpenNotificationSettings =>
      'Открыть настройки уведомлений';

  @override
  String get prayerReminderOpenExactAlarmSettings =>
      'Открыть настройки точных будильников';

  @override
  String get prayerReminderOpenBatterySettings => 'Открыть настройки батареи';

  @override
  String get prayerReminderCheckingDelivery =>
      'Проверяем доставку напоминаний…';

  @override
  String get prayerReminderLoadingPreferences =>
      'Загружаем настройки напоминаний…';

  @override
  String get prayerReminderSaving => 'Сохраняем напоминание…';

  @override
  String get prayerReminderOpeningSettings => 'Открываем настройки устройства…';

  @override
  String get prayerReminderPreferencesError =>
      'Не удалось загрузить настройки напоминаний.';

  @override
  String get prayerReminderStatusError =>
      'Не удалось проверить доставку напоминаний.';

  @override
  String get prayerReminderSaveError => 'Не удалось сохранить напоминание.';

  @override
  String prayerReminderRetrySave(String prayer) {
    return 'Повторить сохранение напоминания для молитвы «$prayer»';
  }

  @override
  String get prayerReminderSettingsError =>
      'Не удалось открыть настройки устройства.';

  @override
  String get prayerTrendsTitle => 'Динамика намазов';

  @override
  String get prayerTrendsExemptNote => 'Освобождённые дни не учитываются.';

  @override
  String get prayerTrendNoTrackedDays => 'Нет отслеживаемых дней';

  @override
  String get prayerTrendFastingBalance => 'Баланс поста';

  @override
  String get prayerWeekTitle => 'Обзор за семь дней';

  @override
  String prayerWeekStreak(String days) {
    return 'Серия дней: $days';
  }

  @override
  String get prayerWeekLoading => 'Загружаем обзор за семь дней…';

  @override
  String get prayerWeekLoadError => 'Не удалось загрузить обзор за семь дней.';

  @override
  String prayerWeekDayDetail(
    int completed,
    int total,
    int missed,
    int unrecorded,
    int future,
  ) {
    return '$completed из $total выполнено, $missed пропущено, $unrecorded не отмечено, $future ещё не наступило';
  }

  @override
  String get fastingTitle => 'Дневник поста';

  @override
  String fastingBalance(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count поста нужно восполнить',
      many: '$count постов нужно восполнить',
      few: '$count поста нужно восполнить',
      one: '1 пост нужно восполнить',
      zero: 'Нет пропущенных постов',
    );
    return '$_temp0';
  }

  @override
  String get fastingEmpty => 'Пропущенные посты не записаны.';

  @override
  String get fastingAddMissed => 'Добавить пропущенный пост';

  @override
  String fastingMissedDate(String date) {
    return 'Дата пропуска: $date';
  }

  @override
  String fastingMakeUpDate(String date) {
    return 'Дата восполнения: $date';
  }

  @override
  String get fastingReason => 'Причина (необязательно)';

  @override
  String fastingMadeUpOn(String date) {
    return 'Восполнен $date';
  }

  @override
  String get fastingOutstanding => 'Ещё не восполнен';

  @override
  String get fastingRecordMakeUp => 'Отметить восполнение';

  @override
  String get fastingUndoMakeUp => 'Отменить восполнение';

  @override
  String get fastingLoading => 'Загружаем дневник поста.';

  @override
  String get fastingLoadError => 'Не удалось загрузить дневник поста.';

  @override
  String get fastingSaving => 'Сохраняем запись о посте.';

  @override
  String get fastingSaveError => 'Не удалось сохранить запись о посте.';

  @override
  String get prayerJournalPause => 'Приостановить учёт';

  @override
  String prayerJournalPausedSince(String date) {
    return 'Приостановлено с $date';
  }

  @override
  String get prayerJournalResume => 'Возобновить учёт';

  @override
  String get prayerJournalResumeToday => 'Возобновить с сегодня';

  @override
  String get prayerJournalResumeTomorrow => 'Возобновить с завтра';

  @override
  String get prayerJournalPauseSaving => 'Сохраняем приостановку.';

  @override
  String get prayerJournalPauseError => 'Не удалось сохранить приостановку.';

  @override
  String get prayerJournalTitle => 'Дневник намаза';

  @override
  String get prayerJournalPreviousDay => 'Предыдущий день';

  @override
  String get prayerJournalNextDay => 'Следующий день';

  @override
  String get prayerJournalLoading => 'Загружаем дневник намаза…';

  @override
  String get prayerJournalLoadError => 'Не удалось загрузить дневник намаза.';

  @override
  String get prayerJournalMarkOnTime => 'Вовремя';

  @override
  String get prayerJournalMarkLate => 'С опозданием';

  @override
  String get prayerJournalMarkMissed => 'Пропущено';

  @override
  String get prayerJournalStatusUnrecorded => 'Не отмечено';

  @override
  String get prayerJournalStatusFuture => 'Ещё не наступило';

  @override
  String get prayerJournalStatusExempt => 'Освобождено';

  @override
  String get prayerJournalPaused =>
      'Отслеживание намазов приостановлено на этот день.';

  @override
  String get prayerJournalSaving => 'Сохраняем статус намаза…';

  @override
  String get prayerJournalSaveError => 'Не удалось сохранить статус намаза.';

  @override
  String prayerJournalRetrySave(String prayer) {
    return 'Повторить сохранение статуса для молитвы «$prayer»';
  }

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

  @override
  String get tabPrayer => 'Намаз';

  @override
  String get prayerSunrise => 'Восход солнца';

  @override
  String get prayerNext => 'Следующий намаз';

  @override
  String get prayerToday => 'Сегодня';

  @override
  String get prayerPreviousDate => 'Предыдущая дата';

  @override
  String get prayerNextDate => 'Следующая дата';

  @override
  String get prayerTimetableNoCity =>
      'Выберите город, чтобы увидеть время намаза.';

  @override
  String get prayerTimetableLoadError =>
      'Не удалось загрузить расписание намазов.';

  @override
  String get prayerTimetableRetry => 'Повторить';

  @override
  String get prayerTimetableUnavailable => 'Недоступно';

  @override
  String get prayerHijriUnavailable => 'Дата по хиджре недоступна';

  @override
  String prayerHijriDate(String day, String month, String year) {
    return 'Хиджра $day/$month/$year';
  }

  @override
  String get prayerHijriCorrection => 'Поправка даты по хиджре';

  @override
  String get prayerHijriMinus => '−1 день';

  @override
  String get prayerHijriZero => '0 дней';

  @override
  String get prayerHijriPlus => '+1 день';

  @override
  String get prayerHijriSaveError =>
      'Не удалось завершить обновление поправки даты по хиджре.';

  @override
  String prayerCountdownSpoken(int hours, int minutes, int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours часа',
      many: '$hours часов',
      few: '$hours часа',
      one: '$hours час',
    );
    String _temp1 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes минуты',
      many: '$minutes минут',
      few: '$minutes минуты',
      one: '$minutes минута',
    );
    String _temp2 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds секунды',
      many: '$seconds секунд',
      few: '$seconds секунды',
      one: '$seconds секунда',
    );
    return 'Осталось $_temp0, $_temp1 и $_temp2';
  }

  @override
  String get prayerAdditionalTimesTitle =>
      'Дополнительное время для поклонения';

  @override
  String get prayerAdditionalDuha => 'Примерное начало духа';

  @override
  String get prayerAdditionalMiddleOfNight => 'Середина ночи';

  @override
  String get prayerAdditionalLastThird => 'Начало последней трети ночи';

  @override
  String prayerAdditionalTimeOnDate(String time, String date) {
    return '$time · $date';
  }

  @override
  String get prayerCalculationSettings => 'Настройки расчёта';

  @override
  String get prayerCalculationMethod => 'Метод';

  @override
  String get prayerCalculationLocal => 'Местный метод';

  @override
  String get prayerCalculationMwl => 'Всемирная исламская лига';

  @override
  String get prayerCalculationKarachi => 'Карачи';

  @override
  String get prayerCalculationCustom => 'Свой метод';

  @override
  String get prayerCalculationAsrRule => 'Правило асра';

  @override
  String get prayerCalculationHanafi => 'Ханафитское';

  @override
  String get prayerCalculationStandard => 'Стандартное';

  @override
  String get prayerCalculationHighLatitude => 'Правило для высоких широт';

  @override
  String get prayerCalculationRuleDefault => 'По умолчанию для метода';

  @override
  String get prayerCalculationSeventh => 'Одна седьмая ночи';

  @override
  String get prayerCalculationAngleRule => 'Угол сумерек';

  @override
  String get prayerCalculationAngles => 'Углы сумерек';

  @override
  String get prayerCalculationFajrAngle => 'Угол фаджра';

  @override
  String get prayerCalculationIshaAngle => 'Угол иша';

  @override
  String get prayerCalculationAngleDefault => 'По умолчанию';

  @override
  String get prayerCalculationDegrees => '°';

  @override
  String get prayerCalculationOffsets => 'Поправки времени';

  @override
  String get prayerCalculationMinutes => 'мин';

  @override
  String get prayerCalculationInvalid => 'Проверьте выделенные значения.';

  @override
  String prayerCalculationAngleError(int minimum, int maximum) {
    return 'Введите угол от $minimum° до $maximum°.';
  }

  @override
  String prayerCalculationOffsetError(String minimum, String maximum) {
    return 'Введите целое число минут от $minimum до $maximum.';
  }

  @override
  String get prayerCalculationSaveError =>
      'Не удалось завершить обновление настроек расчёта.';

  @override
  String get habitConsistencyLongestStreak => 'Лучшая серия';

  @override
  String habitConsistencyStreakDays(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString дня',
      many: '$countString дней',
      few: '$countString дня',
      one: '$countString день',
    );
    return '$_temp0';
  }

  @override
  String get habitConsistencyCompletion => 'Выполнение';

  @override
  String get habitConsistencyNoScheduledDays => 'Нет запланированных дней';

  @override
  String get habitConsistencyActiveHabits => 'Активные привычки';

  @override
  String habitConsistencyMetricLabel(String label, String value) {
    return '$label, $value';
  }

  @override
  String get habitCalendarTitle => 'Привычки';

  @override
  String get plannerTimelineTitle => 'План дня';

  @override
  String get plannerBrowseDates => 'Выбрать дату плана';

  @override
  String get plannerPreviousMonth => 'Предыдущий месяц';

  @override
  String get plannerNextMonth => 'Следующий месяц';

  @override
  String plannerMonthName(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      'm1': 'январь',
      'm2': 'февраль',
      'm3': 'март',
      'm4': 'апрель',
      'm5': 'май',
      'm6': 'июнь',
      'm7': 'июль',
      'm8': 'август',
      'm9': 'сентябрь',
      'm10': 'октябрь',
      'm11': 'ноябрь',
      'other': 'декабрь',
    });
    return '$_temp0';
  }

  @override
  String plannerWeekdayName(String weekday) {
    String _temp0 = intl.Intl.selectLogic(weekday, {
      'd1': 'понедельник',
      'd2': 'вторник',
      'd3': 'среда',
      'd4': 'четверг',
      'd5': 'пятница',
      'd6': 'суббота',
      'other': 'воскресенье',
    });
    return '$_temp0';
  }

  @override
  String plannerMonthHeading(Object month, Object year) {
    return '$month $year';
  }

  @override
  String plannerFullDate(
    Object day,
    Object month,
    Object weekday,
    Object year,
  ) {
    return '$weekday, $day $month $year г.';
  }

  @override
  String get plannerChooseCivilDate => 'Выберите дату занятия';

  @override
  String get plannerStartOutsideDay =>
      'Выберите время начала в пределах этого дня плана.';

  @override
  String get plannerTimelineLoading => 'Загрузка плана дня…';

  @override
  String get plannerTimelineError => 'Не удалось загрузить план дня.';

  @override
  String get plannerTimelineUnavailable =>
      'Время намазов для этого дня недоступно.';

  @override
  String get plannerTimelineEmpty => 'На этот день ничего не запланировано.';

  @override
  String get plannerTimelineCurrent => 'Текущий период';

  @override
  String get plannerTimelineUnresolved => 'Занятия без времени начала';

  @override
  String get plannerTimelineOtherArea => 'Другая сфера жизни';

  @override
  String plannerQuickAdd(String prayer) {
    return 'Добавить занятие: $prayer';
  }

  @override
  String get plannerQuickDetails => 'Настроить занятие';

  @override
  String get plannerEditActivity => 'Изменить занятие';

  @override
  String get plannerFixedTime => 'Точное время';

  @override
  String get plannerPrayerRelative => 'Относительно намаза';

  @override
  String get plannerPrayerRequired => 'Выберите намаз.';

  @override
  String get plannerPrayerOffset => 'Минуты от намаза (− до, + после)';

  @override
  String get plannerOffsetError => 'Введите целое число минут.';

  @override
  String plannerPrayerOffsetValue(String prayer, int minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return '$prayer: смещение $minutesString мин';
  }

  @override
  String get plannerActivityDetails => 'Сведения о занятии';

  @override
  String get plannerActivityLoadError => 'Не удалось загрузить занятие.';

  @override
  String get plannerActivityMissing => 'Это занятие больше недоступно.';

  @override
  String get plannerActivityNoStart => 'Время начала недоступно';

  @override
  String get plannerActivityCompleted => 'Выполнено';

  @override
  String get plannerActivityPending => 'Не выполнено';

  @override
  String get plannerActivityActionError =>
      'Не удалось изменить занятие. Попробуйте ещё раз.';

  @override
  String get plannerReopenActivity => 'Вернуть в план';

  @override
  String get plannerCompleteActivity => 'Отметить выполненным';

  @override
  String get plannerRemoveActivity => 'Удалить занятие';

  @override
  String get plannerRemoveConfirmation =>
      'Занятие будет удалено из вашего плана.';

  @override
  String habitCalendarGridDays(int days) {
    return 'Последние завершённые дни ($days)';
  }

  @override
  String habitCalendarStreakDays(int days) {
    return 'Период серии ($days дней)';
  }

  @override
  String habitCalendarDateRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get habitCalendarCompleted => 'Выполнено';

  @override
  String get habitCalendarMissed => 'Пропущено';

  @override
  String get habitCalendarUnscheduled => 'Не запланировано';

  @override
  String get habitCalendarLoading => 'Загрузка привычек…';

  @override
  String get habitCalendarEmpty => 'Истории привычек пока нет.';

  @override
  String get habitCalendarError => 'Не удалось загрузить привычки.';

  @override
  String get habitCalendarRetry => 'Повторить';

  @override
  String habitCalendarDayLabel(String habit, String date, String state) {
    return '$habit, $date, $state';
  }

  @override
  String get habitAnalysisTitle => 'Анализ';

  @override
  String habitAnalysisDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дня',
      many: '$days дней',
      few: '$days дня',
      one: '$days день',
    );
    return '$_temp0';
  }

  @override
  String get habitAnalysisCurrentPeriod => 'Текущий период';

  @override
  String get habitAnalysisPreviousPeriod => 'Предыдущий период';

  @override
  String habitAnalysisCompletedCount(String count) {
    return 'Завершено занятий: $count';
  }

  @override
  String habitAnalysisTotalDuration(String duration) {
    return 'Общая длительность: $duration';
  }

  @override
  String habitAnalysisDailyAverage(String duration) {
    return 'В среднем за день: $duration';
  }

  @override
  String get habitAnalysisNoPrevious => 'В предыдущем периоде нет записей.';

  @override
  String habitAnalysisCurrentValue(String duration) {
    return 'Сейчас: $duration';
  }

  @override
  String habitAnalysisPreviousValue(String duration) {
    return 'Ранее: $duration';
  }

  @override
  String habitAnalysisChangeValue(String duration) {
    return 'Изменение: $duration';
  }

  @override
  String get habitAnalysisCompletedTime => 'Выполненные дела';

  @override
  String get habitAnalysisLoading => 'Загрузка анализа…';

  @override
  String get habitAnalysisError => 'Не удалось загрузить анализ.';

  @override
  String get habitAnalysisEmpty =>
      'В этих пяти сферах пока нет выполненных дел.';

  @override
  String get habitCalendarExample =>
      'Только пример: если запланировать чтение, здесь будет видно, в какие дни вы читали.';

  @override
  String get habitAnalysisExample =>
      'Только пример: 14 минут размышлений отобразятся в разделе «Духовная сфера».';

  @override
  String get activityAdd => 'Добавить занятие';

  @override
  String get activityAdded => 'Занятие добавлено.';

  @override
  String get activityName => 'Название занятия';

  @override
  String get activityNameError => 'Введите название занятия.';

  @override
  String get activityTime => 'Время начала (чч:мм)';

  @override
  String get activityTimeError => 'Введите время от 00:00 до 23:59.';

  @override
  String get activityDuration => 'Длительность в минутах';

  @override
  String get activityDurationError => 'Введите целое число минут больше нуля.';

  @override
  String get activityArea => 'Сфера жизни';

  @override
  String get activityAreaError => 'Выберите сферу жизни.';

  @override
  String get activitySaving => 'Сохранение…';

  @override
  String get activitySaveError =>
      'Не удалось сохранить занятие. Попробуйте ещё раз.';

  @override
  String get activityLoadingDate => 'Загрузка даты…';

  @override
  String get activityDateError => 'Не удалось загрузить дату.';

  @override
  String get habitAnalysisPhysical => 'Физическая';

  @override
  String get habitAnalysisSocial => 'Социальная';

  @override
  String get habitAnalysisFinancial => 'Финансовая';

  @override
  String get habitAnalysisEducational => 'Образовательная';

  @override
  String get habitAnalysisSpiritual => 'Духовная';

  @override
  String get habitAnalysisOther => 'Время вне этих сфер';

  @override
  String habitAnalysisMinutes(String value) {
    return '$value мин';
  }

  @override
  String habitAnalysisLessThan(String duration) {
    return 'Меньше $duration';
  }

  @override
  String habitAnalysisValueLabel(String area, String duration) {
    return '$area, $duration';
  }

  @override
  String get fajrAlarmTitle => 'Будильник на Фаджр';

  @override
  String get fajrAlarmEnable => 'Будильник';

  @override
  String get fajrAlarmLoading => 'Загрузка будильника…';

  @override
  String get fajrAlarmLoadError => 'Не удалось загрузить будильник.';

  @override
  String get fajrAlarmSaving => 'Сохранение будильника…';

  @override
  String get fajrAlarmSaveError => 'Не удалось сохранить будильник.';

  @override
  String get fajrAlarmUnconfirmed =>
      'Сохранённый будильник не подтверждён. Перезагрузите, чтобы продолжить.';

  @override
  String get fajrAlarmReload => 'Перезагрузить будильник';

  @override
  String get fajrAlarmRetrySave => 'Повторить сохранение будильника';

  @override
  String get fajrAlarmNext => 'Следующий будильник';

  @override
  String get fajrAlarmOffset => 'Время после Фаджра';

  @override
  String get fajrAlarmOffsetAtFajr => 'В момент Фаджра';

  @override
  String fajrAlarmOffsetMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes минуты после Фаджра',
      many: '$minutes минут после Фаджра',
      few: '$minutes минуты после Фаджра',
      one: '$minutes минуту после Фаджра',
    );
    return '$_temp0';
  }

  @override
  String fajrAlarmTodayWindow(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Сегодня можно до $minutes минуты после Фаджра.',
      many: 'Сегодня можно до $minutes минут после Фаджра.',
      few: 'Сегодня можно до $minutes минут после Фаджра.',
      one: 'Сегодня можно до $minutes минуты после Фаджра.',
      zero: 'Сегодня можно только в момент Фаджра.',
    );
    return '$_temp0';
  }

  @override
  String get fajrAlarmNoneForOffset =>
      'Нет ближайшего будильника для этой задержки.';

  @override
  String get fajrAlarmUnsupported =>
      'Будильник не поддерживается на этом устройстве.';

  @override
  String get fajrAlarmNotificationsBlocked =>
      'Уведомления не разрешены, поэтому будильник нельзя запланировать.';

  @override
  String get fajrAlarmExactAlarmsBlocked =>
      'Точные будильники не разрешены, поэтому будильник нельзя запланировать.';

  @override
  String get plannerRepeat => 'Повтор';

  @override
  String get plannerRepeatOnce => 'Не повторять';

  @override
  String get plannerRepeatDaily => 'Ежедневно';

  @override
  String get plannerRepeatWeekdays => 'По будням (пн–пт)';

  @override
  String get plannerRepeatWeekly => 'Еженедельно';

  @override
  String plannerRepeatWeeklyOn(String weekday) {
    return 'Еженедельно: $weekday';
  }

  @override
  String get plannerRepeatLoading => 'Загрузка повтора…';

  @override
  String get plannerRepeatLoadError => 'Не удалось загрузить правило повтора.';

  @override
  String get plannerEditRecurringTitle => 'Изменить повторяющееся занятие';

  @override
  String get plannerEditRecurringExplain =>
      'Выберите, что изменить. Прошлые повторы останутся прежними.';

  @override
  String get plannerEditOccurrenceOnly => 'Только это повторение';

  @override
  String get plannerEditOccurrenceAndFuture => 'Это и следующие повторения';

  @override
  String get plannerRepeatMonthly => 'Ежемесячно';

  @override
  String get plannerRepeatCustom => 'Дни недели';

  @override
  String get plannerCustomDaysError => 'Выберите хотя бы один день недели.';

  @override
  String get plannerPreviewTitle => 'Предпросмотр расписания';

  @override
  String get plannerPreviewLoading => 'Загрузка предпросмотра…';

  @override
  String get plannerPreviewError => 'Не удалось загрузить предпросмотр.';

  @override
  String get plannerPreviewIncomplete =>
      'Заполните занятие, чтобы увидеть предпросмотр.';

  @override
  String get plannerPreviewChooseDate =>
      'Выберите дату занятия при сохранении, чтобы увидеть предпросмотр.';

  @override
  String plannerPreviewNext(String date) {
    return 'Следующее повторение: $date';
  }

  @override
  String plannerPreviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count повторения в этом месяце',
      many: '$count повторений в этом месяце',
      few: '$count повторения в этом месяце',
      one: '$count повторение в этом месяце',
      zero: 'В этом месяце нет повторений',
    );
    return '$_temp0';
  }

  @override
  String plannerPreviewDuration(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes минуты каждое',
      many: '$minutes минут каждое',
      few: '$minutes минуты каждое',
      one: '$minutes минута каждое',
    );
    return '$_temp0';
  }

  @override
  String get tabQibla => 'Кибла';

  @override
  String get close => 'Закрыть';

  @override
  String qiblaCity(String city) {
    return 'Кибла для $city';
  }

  @override
  String get qiblaLoading => 'Определяем направление киблы…';

  @override
  String get qiblaLoadError => 'Не удалось загрузить направление киблы.';

  @override
  String get qiblaBearingLabel => 'Азимут киблы';

  @override
  String qiblaDegrees(String degrees) {
    return '$degrees°';
  }

  @override
  String get qiblaCompassLabel => 'Компас киблы';

  @override
  String get qiblaAligned => 'Вы обращены к кибле.';

  @override
  String qiblaTurnClockwise(String degrees) {
    return 'Поверните на $degrees° по часовой стрелке';
  }

  @override
  String qiblaTurnCounterclockwise(String degrees) {
    return 'Поверните на $degrees° против часовой стрелки';
  }

  @override
  String get qiblaCalibrationHint =>
      'Откалибруйте компас: опишите телефоном восьмёрку.';

  @override
  String get qiblaHeadingUnavailable =>
      'Компас недоступен. Числовой азимут по-прежнему показывает направление киблы.';

  @override
  String get qiblaLocationUnavailable =>
      'Выберите город, чтобы рассчитать направление киблы.';

  @override
  String get qiblaInfoTitle => 'Подсказки по кибле';

  @override
  String get qiblaTipFlat => 'Держите телефон плашмя, экраном вверх.';

  @override
  String get qiblaTipLocation =>
      'Обновите подтверждённый город, если вы в пути.';

  @override
  String get qiblaTipInterference =>
      'Отойдите от металла и электроники, чтобы избежать магнитных помех.';

  @override
  String get readingJournalTitle => 'Дневник чтения';

  @override
  String get readingEmptyTitle => 'Начните дневник чтения';

  @override
  String get readingEmptyBody => 'Добавьте книгу, чтобы следить за чтением.';

  @override
  String get readingAddBook => 'Добавить книгу';

  @override
  String get readingBookTitle => 'Название книги';

  @override
  String get readingTotalPages => 'Всего страниц';

  @override
  String get readingCategory => 'Категория';

  @override
  String get readingCategoryIslamic => 'Исламская';

  @override
  String get readingCategoryGeneral => 'Общая';

  @override
  String get readingCategoryFiction => 'Художественная';

  @override
  String get readingTitleRequired => 'Введите название книги';

  @override
  String get readingPagesInvalid => 'Введите положительное число страниц';

  @override
  String readingPagesValue(int pages) {
    return 'Страниц: $pages';
  }

  @override
  String get readingLoadError => 'Не удалось загрузить дневник чтения.';

  @override
  String get readingSaveFailed => 'Не удалось сохранить книгу.';

  @override
  String readingPageOfTotal(int current, int total) {
    return 'Страница $current из $total';
  }

  @override
  String readingProgressPercent(int percent) {
    return '$percent%';
  }

  @override
  String readingProgressSpoken(int current, int total, int percent) {
    return 'Страница $current из $total, выполнено $percent%.';
  }

  @override
  String get readingCompleted => 'Прочитано';

  @override
  String readingAdvancePages(int pages) {
    return '+$pages';
  }

  @override
  String get readingCorrectPage => 'Текущая страница';

  @override
  String get readingCorrectSave => 'Сохранить страницу';

  @override
  String readingCorrectionInvalid(int total) {
    return 'Введите страницу от 0 до $total';
  }

  @override
  String get readingProgressLoadError => 'Не удалось загрузить книгу.';

  @override
  String get readingProgressSaveFailed => 'Не удалось сохранить прогресс.';

  @override
  String get homeNextPrayerLoading => 'Загрузка времени намаза…';
}
