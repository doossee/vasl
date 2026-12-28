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
  String get arabicName => 'Arabcha nomi';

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
  String prayerReminderTiming(String timing) {
    return 'Vaqti: $timing';
  }

  @override
  String prayerReminderTimingFor(String prayer) {
    return '$prayer: eslatma vaqti';
  }

  @override
  String get prayerReminderTimingOnTime => 'O‘z vaqtida';

  @override
  String prayerReminderTimingMinutesBefore(int minutes) {
    return '$minutes daqiqa oldin';
  }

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

  @override
  String get prayerReminderPreferences => 'Eslatma rejimlari';

  @override
  String get prayerReminderModeOff => 'O‘chiq';

  @override
  String get prayerReminderModeVibration => 'Tebranish';

  @override
  String get prayerReminderModeShortAdhan => 'Qisqa azon';

  @override
  String get prayerReminderModeFullAdhan => 'To‘liq azon';

  @override
  String get prayerReminderModeUnconfirmed => 'Saqlangan rejim tasdiqlanmadi';

  @override
  String get prayerReminderDelivery => 'Eslatmalarni yetkazish holati';

  @override
  String get prayerReminderNoTimetable =>
      'Namoz vaqtlari hozircha mavjud emas.';

  @override
  String get prayerReminderUnsupported =>
      'Bu qurilmada eslatmalarni yetkazish imkoniyati yo‘q.';

  @override
  String get prayerReminderDeliveryDisabled =>
      'Eslatmalarni yetkazish o‘chirilgan.';

  @override
  String get prayerReminderNotificationsAllowed =>
      'Bildirishnomalarga ruxsat berilgan';

  @override
  String get prayerReminderNotificationsDenied =>
      'Bildirishnomalarga ruxsat berilmagan';

  @override
  String get prayerReminderExactAlarmsAllowed =>
      'Aniq signallarga ruxsat berilgan';

  @override
  String get prayerReminderExactAlarmsDenied =>
      'Aniq signallarga ruxsat berilmagan';

  @override
  String get prayerReminderBatteryRestricted => 'Batareya cheklovlari faol';

  @override
  String get prayerReminderBatteryUnrestricted => 'Batareya cheklovlari yo‘q';

  @override
  String get prayerReminderOpenNotificationSettings =>
      'Bildirishnoma sozlamalarini ochish';

  @override
  String get prayerReminderOpenExactAlarmSettings =>
      'Aniq signal sozlamalarini ochish';

  @override
  String get prayerReminderOpenBatterySettings =>
      'Batareya sozlamalarini ochish';

  @override
  String get prayerReminderCheckingDelivery =>
      'Eslatmalarni yetkazish tekshirilmoqda…';

  @override
  String get prayerReminderLoadingPreferences =>
      'Eslatma sozlamalari yuklanmoqda…';

  @override
  String get prayerReminderSaving => 'Eslatma saqlanmoqda…';

  @override
  String get prayerReminderOpeningSettings => 'Qurilma sozlamalari ochilmoqda…';

  @override
  String get prayerReminderPreferencesError =>
      'Eslatma sozlamalarini yuklab bo‘lmadi.';

  @override
  String get prayerReminderStatusError =>
      'Eslatmalarni yetkazishni tekshirib bo‘lmadi.';

  @override
  String get prayerReminderSaveError => 'Eslatmani saqlab bo‘lmadi.';

  @override
  String prayerReminderRetrySave(String prayer) {
    return '$prayer namoz eslatmasini saqlashni qayta urinish';
  }

  @override
  String get prayerReminderSettingsError =>
      'Qurilma sozlamalarini ochib bo‘lmadi.';

  @override
  String get prayerTrendsTitle => 'Namozlar tendensiyasi';

  @override
  String get prayerTrendsExemptNote =>
      'Hisobdan chiqarilgan kunlar sanalmaydi.';

  @override
  String get prayerTrendNoTrackedDays => 'Kuzatilgan kunlar yo‘q';

  @override
  String get prayerTrendFastingBalance => 'Qazo ro‘zalar balansi';

  @override
  String get prayerWeekTitle => 'Yetti kunlik ko‘rinish';

  @override
  String prayerWeekStreak(String days) {
    return 'Kunlar ketma-ketligi: $days';
  }

  @override
  String get prayerWeekLoading => 'Yetti kunlik ko‘rinish yuklanmoqda…';

  @override
  String get prayerWeekLoadError => 'Yetti kunlik ko‘rinishni yuklab bo‘lmadi.';

  @override
  String prayerWeekDayDetail(
    int completed,
    int total,
    int missed,
    int unrecorded,
    int future,
  ) {
    return '$completed dan $total bajarildi, $missed o‘tkazib yuborilgan, $unrecorded belgilanmagan, $future hali kelmagan';
  }

  @override
  String get fastingTitle => 'Ro‘za kundaligi';

  @override
  String fastingBalance(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kun qazo ro‘za bor',
      one: '1 kun qazo ro‘za bor',
      zero: 'Qazo ro‘zalar yo‘q',
    );
    return '$_temp0';
  }

  @override
  String get fastingEmpty => 'O‘tkazib yuborilgan ro‘zalar yozilmagan.';

  @override
  String get fastingAddMissed => 'O‘tkazib yuborilgan ro‘zani qo‘shish';

  @override
  String fastingMissedDate(String date) {
    return 'O‘tkazib yuborilgan sana: $date';
  }

  @override
  String fastingMakeUpDate(String date) {
    return 'Qazo sanasi: $date';
  }

  @override
  String get fastingReason => 'Sabab (majburiy emas)';

  @override
  String fastingMadeUpOn(String date) {
    return '$date da qazo qilingan';
  }

  @override
  String get fastingOutstanding => 'Hali qazo qilinmagan';

  @override
  String get fastingRecordMakeUp => 'Qazosini belgilash';

  @override
  String get fastingUndoMakeUp => 'Qazosini bekor qilish';

  @override
  String get fastingLoading => 'Ro‘za kundaligi yuklanmoqda.';

  @override
  String get fastingLoadError => 'Ro‘za kundaligini yuklab bo‘lmadi.';

  @override
  String get fastingSaving => 'Ro‘za yozuvi saqlanmoqda.';

  @override
  String get fastingSaveError => 'Ro‘za yozuvini saqlab bo‘lmadi.';

  @override
  String get prayerJournalPause => 'Hisobni to‘xtatish';

  @override
  String prayerJournalPausedSince(String date) {
    return '$date dan to‘xtatilgan';
  }

  @override
  String get prayerJournalResume => 'Hisobni davom ettirish';

  @override
  String get prayerJournalResumeToday => 'Bugundan davom ettirish';

  @override
  String get prayerJournalResumeTomorrow => 'Ertadan davom ettirish';

  @override
  String get prayerJournalPauseSaving => 'To‘xtatish saqlanmoqda.';

  @override
  String get prayerJournalPauseError => 'To‘xtatishni saqlab bo‘lmadi.';

  @override
  String get prayerJournalTitle => 'Namoz kundaligi';

  @override
  String get prayerJournalPreviousDay => 'Oldingi kun';

  @override
  String get prayerJournalNextDay => 'Keyingi kun';

  @override
  String get prayerJournalLoading => 'Namoz kundaligi yuklanmoqda…';

  @override
  String get prayerJournalLoadError => 'Namoz kundaligini yuklab bo‘lmadi.';

  @override
  String get prayerJournalMarkOnTime => 'O‘z vaqtida';

  @override
  String get prayerJournalMarkLate => 'Kechikib';

  @override
  String get prayerJournalMarkMissed => 'O‘tkazib yuborilgan';

  @override
  String get prayerJournalStatusUnrecorded => 'Belgilanmagan';

  @override
  String get prayerJournalStatusFuture => 'Hali kelmagan';

  @override
  String get prayerJournalStatusExempt => 'Hisobga olinmaydi';

  @override
  String get prayerJournalPaused => 'Namoz hisobi bu kun uchun to‘xtatilgan.';

  @override
  String get prayerJournalSaving => 'Namoz holati saqlanmoqda…';

  @override
  String get prayerJournalSaveError => 'Namoz holatini saqlab bo‘lmadi.';

  @override
  String prayerJournalRetrySave(String prayer) {
    return '$prayer namozi holatini saqlashni qayta urinish';
  }

  @override
  String get prayerCityTitle => 'Namoz uchun shahar';

  @override
  String get prayerCityChoose => 'Shaharni tanlang';

  @override
  String get prayerCitySearch => 'Shahar qidirish';

  @override
  String get prayerCityUseLocation => 'Joylashuvimdan foydalanish';

  @override
  String get prayerCityLocationDenied =>
      'Joylashuvga ruxsat berilmagan. Shaharni qidirishingiz mumkin.';

  @override
  String get prayerCityLocationBlocked =>
      'Qurilma sozlamalarida joylashuvga ruxsat bering yoki shaharni qidiring.';

  @override
  String get prayerCityLocationDisabled =>
      'Qurilmada joylashuvni yoqing yoki shaharni qidiring.';

  @override
  String get prayerCityLocationAvailable => 'Joylashuvdan foydalanish mumkin.';

  @override
  String get prayerCityLocationError =>
      'Joylashuvni tekshirib bo‘lmadi. Shaharni qidirishingiz mumkin.';

  @override
  String get prayerCityNoResults => 'Shaharlar topilmadi.';

  @override
  String get prayerCitySearchError => 'Shaharlarni qidirib bo‘lmadi.';

  @override
  String get prayerCityLoadError => 'Namoz uchun shaharni yuklab bo‘lmadi.';

  @override
  String get prayerCitySaveError => 'Namoz uchun shaharni saqlab bo‘lmadi.';

  @override
  String prayerCitySuggestion(String city) {
    return 'Namoz vaqtlari uchun $city shahri tanlansinmi?';
  }

  @override
  String prayerCityCurrent(String city) {
    return 'Joriy shahar: $city';
  }

  @override
  String get prayerCityConfirm => 'Shu shaharni tanlash';

  @override
  String get tabPrayer => 'Namoz';

  @override
  String get prayerSunrise => 'Quyosh chiqishi';

  @override
  String get prayerNext => 'Keyingi namoz';

  @override
  String get prayerToday => 'Bugun';

  @override
  String get prayerPreviousDate => 'Oldingi sana';

  @override
  String get prayerNextDate => 'Keyingi sana';

  @override
  String get prayerTimetableNoCity =>
      'Namoz vaqtlarini ko‘rish uchun shaharni tanlang.';

  @override
  String get prayerTimetableLoadError => 'Namoz jadvalini yuklab bo‘lmadi.';

  @override
  String get prayerTimetableRetry => 'Qayta urinish';

  @override
  String get prayerTimetableUnavailable => 'Mavjud emas';

  @override
  String get prayerHijriUnavailable => 'Hijriy sana mavjud emas';

  @override
  String prayerHijriDate(String day, String month, String year) {
    return 'Hijriy $day/$month/$year';
  }

  @override
  String get prayerHijriCorrection => 'Hijriy sanani tuzatish';

  @override
  String get prayerHijriMinus => '−1 kun';

  @override
  String get prayerHijriZero => '0 kun';

  @override
  String get prayerHijriPlus => '+1 kun';

  @override
  String get prayerHijriSaveError =>
      'Hijriy sana tuzatishini yangilash yakunlanmadi.';

  @override
  String prayerCountdownSpoken(int hours, int minutes, int seconds) {
    return '$hours soat, $minutes daqiqa, $seconds soniya qoldi';
  }

  @override
  String get prayerAdditionalTimesTitle => 'Qo‘shimcha ibodat vaqtlari';

  @override
  String get prayerAdditionalDuha => 'Zuho boshlanishining taxminiy vaqti';

  @override
  String get prayerAdditionalMiddleOfNight => 'Tunning o‘rtasi';

  @override
  String get prayerAdditionalLastThird =>
      'Tunning oxirgi uchdan bir qismi boshlanishi';

  @override
  String prayerAdditionalTimeOnDate(String time, String date) {
    return '$time · $date';
  }

  @override
  String get prayerCalculationSettings => 'Hisoblash sozlamalari';

  @override
  String get prayerCalculationMethod => 'Usul';

  @override
  String get prayerCalculationLocal => 'Mahalliy usul';

  @override
  String get prayerCalculationMwl => 'Musulmonlar jahon ligasi';

  @override
  String get prayerCalculationKarachi => 'Karochi';

  @override
  String get prayerCalculationCustom => 'Maxsus usul';

  @override
  String get prayerCalculationAsrRule => 'Asr qoidasi';

  @override
  String get prayerCalculationHanafi => 'Hanafiy';

  @override
  String get prayerCalculationStandard => 'Standart';

  @override
  String get prayerCalculationHighLatitude => 'Yuqori kenglik qoidasi';

  @override
  String get prayerCalculationRuleDefault => 'Usuldagi qoida';

  @override
  String get prayerCalculationSeventh => 'Tunning yettidan biri';

  @override
  String get prayerCalculationAngleRule => 'Shafaq burchagi';

  @override
  String get prayerCalculationAngles => 'Shafaq burchaklari';

  @override
  String get prayerCalculationFajrAngle => 'Bomdod burchagi';

  @override
  String get prayerCalculationIshaAngle => 'Xufton burchagi';

  @override
  String get prayerCalculationAngleDefault => 'Usul bo‘yicha';

  @override
  String get prayerCalculationDegrees => '°';

  @override
  String get prayerCalculationOffsets => 'Vaqt tuzatishlari';

  @override
  String get prayerCalculationMinutes => 'daq';

  @override
  String get prayerCalculationInvalid => 'Belgilangan qiymatlarni tekshiring.';

  @override
  String prayerCalculationAngleError(int minimum, int maximum) {
    return '$minimum° dan $maximum° gacha burchak kiriting.';
  }

  @override
  String prayerCalculationOffsetError(String minimum, String maximum) {
    return '$minimum dan $maximum gacha butun daqiqa kiriting.';
  }

  @override
  String get prayerCalculationSaveError =>
      'Hisoblash sozlamalarini yangilab bo‘lmadi.';

  @override
  String get habitConsistencyLongestStreak => 'Eng uzun ketma-ketlik';

  @override
  String habitConsistencyStreakDays(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString kun';
  }

  @override
  String get habitConsistencyCompletion => 'Bajarilish';

  @override
  String get habitConsistencyNoScheduledDays => 'Rejalashtirilgan kunlar yo‘q';

  @override
  String get habitConsistencyActiveHabits => 'Faol odatlar';

  @override
  String habitConsistencyMetricLabel(String label, String value) {
    return '$label, $value';
  }

  @override
  String get habitCalendarTitle => 'Odatlar';

  @override
  String get plannerTimelineTitle => 'Kun rejasi';

  @override
  String get plannerBrowseDates => 'Reja sanasini tanlash';

  @override
  String get plannerPreviousMonth => 'Oldingi oy';

  @override
  String get plannerNextMonth => 'Keyingi oy';

  @override
  String plannerMonthName(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      'm1': 'yanvar',
      'm2': 'fevral',
      'm3': 'mart',
      'm4': 'aprel',
      'm5': 'may',
      'm6': 'iyun',
      'm7': 'iyul',
      'm8': 'avgust',
      'm9': 'sentabr',
      'm10': 'oktabr',
      'm11': 'noyabr',
      'other': 'dekabr',
    });
    return '$_temp0';
  }

  @override
  String plannerWeekdayName(String weekday) {
    String _temp0 = intl.Intl.selectLogic(weekday, {
      'd1': 'dushanba',
      'd2': 'seshanba',
      'd3': 'chorshanba',
      'd4': 'payshanba',
      'd5': 'juma',
      'd6': 'shanba',
      'other': 'yakshanba',
    });
    return '$_temp0';
  }

  @override
  String plannerMonthHeading(Object month, Object year) {
    return '$year-yil $month';
  }

  @override
  String plannerFullDate(
    Object day,
    Object month,
    Object weekday,
    Object year,
  ) {
    return '$weekday, $year-yil $day-$month';
  }

  @override
  String get plannerChooseCivilDate => 'Mashg‘ulot sanasini tanlang';

  @override
  String get plannerStartOutsideDay =>
      'Rejaning shu kuni ichida boshlanish vaqtini tanlang.';

  @override
  String get plannerTimelineLoading => 'Kun rejasi yuklanmoqda…';

  @override
  String get plannerTimelineError => 'Kun rejasini yuklab bo‘lmadi.';

  @override
  String get plannerTimelineUnavailable =>
      'Bu reja kuni uchun namoz vaqtlari mavjud emas.';

  @override
  String get plannerTimelineEmpty =>
      'Bu kunga hech qanday mashg‘ulot rejalashtirilmagan.';

  @override
  String get plannerTimelineCurrent => 'Joriy oraliq';

  @override
  String get plannerTimelineUnresolved =>
      'Boshlanish vaqti belgilanmagan mashg‘ulotlar';

  @override
  String get plannerTimelineOtherArea => 'Hayotning boshqa sohasi';

  @override
  String plannerQuickAdd(String prayer) {
    return 'Mashg‘ulot qo‘shish: $prayer';
  }

  @override
  String get plannerQuickDetails => 'Mashg‘ulotni sozlash';

  @override
  String get plannerEditActivity => 'Mashg‘ulotni tahrirlash';

  @override
  String get plannerFixedTime => 'Aniq vaqt';

  @override
  String get plannerPrayerRelative => 'Namozga nisbatan';

  @override
  String get plannerPrayerRequired => 'Namozni tanlang.';

  @override
  String get plannerPrayerOffset =>
      'Namozdan farqi, daqiqada (− oldin, + keyin)';

  @override
  String get plannerOffsetError => 'Daqiqalarni butun son bilan kiriting.';

  @override
  String plannerPrayerOffsetValue(String prayer, int minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return '$prayer: $minutesString daq farq';
  }

  @override
  String get plannerActivityDetails => 'Mashg‘ulot tafsilotlari';

  @override
  String get plannerActivityLoadError => 'Mashg‘ulotni yuklab bo‘lmadi.';

  @override
  String get plannerActivityMissing => 'Bu mashg‘ulot endi mavjud emas.';

  @override
  String get plannerActivityNoStart => 'Boshlanish vaqti mavjud emas';

  @override
  String get plannerActivityCompleted => 'Bajarilgan';

  @override
  String get plannerActivityPending => 'Bajarilmagan';

  @override
  String get plannerActivityActionError =>
      'Mashg‘ulotni o‘zgartirib bo‘lmadi. Qayta urinib ko‘ring.';

  @override
  String get plannerReopenActivity => 'Rejaga qaytarish';

  @override
  String get plannerCompleteActivity => 'Bajarildi deb belgilash';

  @override
  String get plannerRemoveActivity => 'Mashg‘ulotni o‘chirish';

  @override
  String get plannerRemoveConfirmation => 'Mashg‘ulot rejangizdan o‘chiriladi.';

  @override
  String habitCalendarGridDays(int days) {
    return 'Oxirgi $days yakunlangan kun';
  }

  @override
  String habitCalendarStreakDays(int days) {
    return 'Ketma-ketlik davri ($days kun)';
  }

  @override
  String habitCalendarDateRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get habitCalendarCompleted => 'Bajarilgan';

  @override
  String get habitCalendarMissed => 'O‘tkazib yuborilgan';

  @override
  String get habitCalendarUnscheduled => 'Rejalashtirilmagan';

  @override
  String get habitCalendarLoading => 'Odatlar yuklanmoqda…';

  @override
  String get habitCalendarEmpty => 'Odatlar tarixi hali yo‘q.';

  @override
  String get habitCalendarError => 'Odatlarni yuklab bo‘lmadi.';

  @override
  String get habitCalendarRetry => 'Qayta urinish';

  @override
  String habitCalendarDayLabel(String habit, String date, String state) {
    return '$habit, $date, $state';
  }

  @override
  String get habitAnalysisTitle => 'Tahlil';

  @override
  String habitAnalysisDays(int days) {
    return '$days kun';
  }

  @override
  String get habitAnalysisCurrentPeriod => 'Joriy davr';

  @override
  String get habitAnalysisPreviousPeriod => 'Oldingi davr';

  @override
  String habitAnalysisCompletedCount(String count) {
    return 'Bajarilgan mashg‘ulotlar: $count';
  }

  @override
  String habitAnalysisTotalDuration(String duration) {
    return 'Umumiy davomiylik: $duration';
  }

  @override
  String habitAnalysisDailyAverage(String duration) {
    return 'Kunlik o‘rtacha: $duration';
  }

  @override
  String get habitAnalysisNoPrevious => 'Oldingi davrda yozuvlar yo‘q.';

  @override
  String habitAnalysisCurrentValue(String duration) {
    return 'Joriy: $duration';
  }

  @override
  String habitAnalysisPreviousValue(String duration) {
    return 'Oldingi: $duration';
  }

  @override
  String habitAnalysisChangeValue(String duration) {
    return 'Farq: $duration';
  }

  @override
  String get habitAnalysisCompletedTime => 'Bajarilgan ishlar';

  @override
  String get habitAnalysisLoading => 'Tahlil yuklanmoqda…';

  @override
  String get habitAnalysisError => 'Tahlilni yuklab bo‘lmadi.';

  @override
  String get habitAnalysisEmpty => 'Bu besh sohada bajarilgan ishlar yo‘q.';

  @override
  String get habitCalendarExample =>
      'Faqat misol: kitob o‘qishni rejalashtirsangiz, qaysi kunlari o‘qiganingiz bu yerda ko‘rinadi.';

  @override
  String get habitAnalysisExample =>
      'Faqat misol: 14 daqiqa tafakkur ma’naviy sohaga qo‘shiladi.';

  @override
  String get activityAdd => 'Mashg‘ulot qo‘shish';

  @override
  String get activityAdded => 'Mashg‘ulot qo‘shildi.';

  @override
  String get activityName => 'Mashg‘ulot nomi';

  @override
  String get activityNameError => 'Mashg‘ulot nomini kiriting.';

  @override
  String get activityTime => 'Boshlanish vaqti (SS:dd)';

  @override
  String get activityTimeError =>
      '00:00 dan 23:59 gacha bo‘lgan vaqtni kiriting.';

  @override
  String get activityDuration => 'Davomiyligi (daqiqa)';

  @override
  String get activityDurationError =>
      'Daqiqalar sonini noldan katta butun son bilan kiriting.';

  @override
  String get activityArea => 'Hayot sohasi';

  @override
  String get activityAreaError => 'Hayot sohasini tanlang.';

  @override
  String get activitySaving => 'Saqlanmoqda…';

  @override
  String get activitySaveError =>
      'Mashg‘ulotni saqlab bo‘lmadi. Qayta urinib ko‘ring.';

  @override
  String get activityLoadingDate => 'Sana yuklanmoqda…';

  @override
  String get activityDateError => 'Sanani yuklab bo‘lmadi.';

  @override
  String get habitAnalysisPhysical => 'Jismoniy';

  @override
  String get habitAnalysisSocial => 'Ijtimoiy';

  @override
  String get habitAnalysisFinancial => 'Moliyaviy';

  @override
  String get habitAnalysisEducational => 'Ta’lim';

  @override
  String get habitAnalysisSpiritual => 'Ma’naviy';

  @override
  String get habitAnalysisOther => 'Boshqa sohalardagi vaqt';

  @override
  String habitAnalysisMinutes(String value) {
    return '$value daq';
  }

  @override
  String habitAnalysisLessThan(String duration) {
    return '${duration}dan kam';
  }

  @override
  String habitAnalysisValueLabel(String area, String duration) {
    return '$area, $duration';
  }

  @override
  String get fajrAlarmTitle => 'Bomdod budilnigi';

  @override
  String get fajrAlarmEnable => 'Budilnik';

  @override
  String get fajrAlarmLoading => 'Budilnik yuklanmoqda…';

  @override
  String get fajrAlarmLoadError => 'Budilnikni yuklab bo‘lmadi.';

  @override
  String get fajrAlarmSaving => 'Budilnik saqlanmoqda…';

  @override
  String get fajrAlarmSaveError => 'Budilnikni saqlab bo‘lmadi.';

  @override
  String get fajrAlarmUnconfirmed =>
      'Saqlangan budilnik tasdiqlanmadi. Davom etish uchun qayta yuklang.';

  @override
  String get fajrAlarmReload => 'Budilnikni qayta yuklash';

  @override
  String get fajrAlarmRetrySave => 'Budilnikni saqlashni qayta urinish';

  @override
  String get fajrAlarmNext => 'Keyingi budilnik';

  @override
  String get fajrAlarmOffset => 'Bomdoddan keyingi vaqt';

  @override
  String get fajrAlarmOffsetAtFajr => 'Bomdod vaqtida';

  @override
  String fajrAlarmOffsetMinutes(int minutes) {
    return 'Bomdoddan $minutes daqiqa keyin';
  }

  @override
  String fajrAlarmTodayWindow(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Bugun Bomdoddan keyin ko‘pi bilan $minutes daqiqa.',
      zero: 'Bugun faqat Bomdod vaqtida.',
    );
    return '$_temp0';
  }

  @override
  String get fajrAlarmNoneForOffset => 'Bu vaqt uchun keyingi budilnik yo‘q.';

  @override
  String get fajrAlarmUnsupported =>
      'Bu qurilmada budilnik qo‘llab-quvvatlanmaydi.';

  @override
  String get fajrAlarmNotificationsBlocked =>
      'Bildirishnomalarga ruxsat berilmagan, shuning uchun budilnikni rejalashtirib bo‘lmaydi.';

  @override
  String get fajrAlarmExactAlarmsBlocked =>
      'Aniq signallarga ruxsat berilmagan, shuning uchun budilnikni rejalashtirib bo‘lmaydi.';

  @override
  String get plannerRepeat => 'Takrorlash';

  @override
  String get plannerRepeatOnce => 'Takrorlanmaydi';

  @override
  String get plannerRepeatDaily => 'Har kuni';

  @override
  String get plannerRepeatWeekdays => 'Ish kunlari (du–ju)';

  @override
  String get plannerRepeatWeekly => 'Har hafta';

  @override
  String plannerRepeatWeeklyOn(String weekday) {
    return 'Har hafta: $weekday';
  }

  @override
  String get plannerRepeatLoading => 'Takror yuklanmoqda…';

  @override
  String get plannerRepeatLoadError => 'Takror qoidasini yuklab bo‘lmadi.';

  @override
  String get plannerEditRecurringTitle =>
      'Takrorlanuvchi mashg‘ulotni tahrirlash';

  @override
  String get plannerEditRecurringExplain =>
      'Nimani o‘zgartirishni tanlang. Avvalgi takrorlar avvalgidek qoladi.';

  @override
  String get plannerEditOccurrenceOnly => 'Faqat shu takror';

  @override
  String get plannerEditOccurrenceAndFuture => 'Shu va keyingi takrorlar';

  @override
  String get plannerRepeatMonthly => 'Har oy';

  @override
  String get plannerRepeatCustom => 'Tanlangan hafta kunlari';

  @override
  String get plannerCustomDaysError => 'Kamida bitta hafta kunini tanlang.';

  @override
  String get plannerPreviewTitle => 'Jadval ko‘rinishi';

  @override
  String get plannerPreviewLoading => 'Ko‘rinish yuklanmoqda…';

  @override
  String get plannerPreviewError => 'Ko‘rinishni yuklab bo‘lmadi.';

  @override
  String get plannerPreviewIncomplete =>
      'Ko‘rinishni ko‘rish uchun mashg‘ulotni to‘ldiring.';

  @override
  String get plannerPreviewChooseDate =>
      'Ko‘rinishni ko‘rish uchun saqlashda mashg‘ulot sanasini tanlang.';

  @override
  String plannerPreviewNext(String date) {
    return 'Keyingi takror: $date';
  }

  @override
  String plannerPreviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bu oyda $count ta takror',
      zero: 'Bu oyda takror yo‘q',
    );
    return '$_temp0';
  }

  @override
  String plannerPreviewDuration(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Har biri $minutes daqiqa',
    );
    return '$_temp0';
  }

  @override
  String get tabQibla => 'Qibla';

  @override
  String get close => 'Yopish';

  @override
  String qiblaCity(String city) {
    return '$city uchun qibla';
  }

  @override
  String get qiblaLoading => 'Qibla yo‘nalishi aniqlanmoqda…';

  @override
  String get qiblaLoadError => 'Qibla yo‘nalishini yuklab bo‘lmadi.';

  @override
  String get qiblaBearingLabel => 'Qibla azimuti';

  @override
  String qiblaDegrees(String degrees) {
    return '$degrees°';
  }

  @override
  String get qiblaCompassLabel => 'Qibla kompasi';

  @override
  String get qiblaAligned => 'Siz qiblaga qarab turibsiz.';

  @override
  String qiblaTurnClockwise(String degrees) {
    return 'Soat yo‘nalishi bo‘yicha $degrees° buring';
  }

  @override
  String qiblaTurnCounterclockwise(String degrees) {
    return 'Soat yo‘nalishiga teskari $degrees° buring';
  }

  @override
  String get qiblaCalibrationHint =>
      'Kompasni kalibrlang: telefonni sakkiz shaklida harakatlantiring.';

  @override
  String get qiblaHeadingUnavailable =>
      'Kompas mavjud emas. Raqamli azimut baribir qibla yo‘nalishini ko‘rsatadi.';

  @override
  String get qiblaLocationUnavailable =>
      'Qibla yo‘nalishini hisoblash uchun shaharni tanlang.';

  @override
  String get qiblaInfoTitle => 'Qibla bo‘yicha maslahatlar';

  @override
  String get qiblaTipFlat =>
      'Telefonni yassi, ekrani yuqoriga qaratib ushlang.';

  @override
  String get qiblaTipLocation =>
      'Sayohatda bo‘lsangiz, tasdiqlangan shaharni yangilang.';

  @override
  String get qiblaTipInterference =>
      'Magnit shovqinidan saqlanish uchun metall va elektronikadan uzoqlashing.';

  @override
  String get readingJournalTitle => 'O‘qish kundaligi';

  @override
  String get readingEmptyTitle => 'O‘qish kundaligini boshlang';

  @override
  String get readingEmptyBody => 'O‘qishingizni kuzatish uchun kitob qo‘shing.';

  @override
  String get readingAddBook => 'Kitob qo‘shish';

  @override
  String get readingBookTitle => 'Kitob nomi';

  @override
  String get readingTotalPages => 'Jami sahifalar';

  @override
  String get readingCategory => 'Turkum';

  @override
  String get readingCategoryIslamic => 'Islomiy';

  @override
  String get readingCategoryGeneral => 'Umumiy';

  @override
  String get readingCategoryFiction => 'Badiiy';

  @override
  String get readingTitleRequired => 'Kitob nomini kiriting';

  @override
  String get readingPagesInvalid => 'Musbat sahifalar sonini kiriting';

  @override
  String readingPagesValue(int pages) {
    return 'Sahifalar: $pages';
  }

  @override
  String get readingLoadError => 'O‘qish kundaligini yuklab bo‘lmadi.';

  @override
  String get readingSaveFailed => 'Kitobni saqlab bo‘lmadi.';

  @override
  String readingPageOfTotal(int current, int total) {
    return '$total sahifadan $current-sahifa';
  }

  @override
  String readingProgressPercent(int percent) {
    return '$percent%';
  }

  @override
  String readingProgressSpoken(int current, int total, int percent) {
    return '$total sahifadan $current-sahifa, $percent% o‘qilgan.';
  }

  @override
  String get readingCompleted => 'O‘qib bo‘lindi';

  @override
  String readingAdvancePages(int pages) {
    return '+$pages';
  }

  @override
  String get readingCorrectPage => 'Joriy sahifa';

  @override
  String get readingCorrectSave => 'Sahifani saqlash';

  @override
  String readingCorrectionInvalid(int total) {
    return '0 dan $total gacha sahifa kiriting';
  }

  @override
  String get readingProgressLoadError => 'Kitobni yuklab bo‘lmadi.';

  @override
  String get readingProgressSaveFailed => 'O‘qish jarayonini saqlab bo‘lmadi.';

  @override
  String get homeNextPrayerLoading => 'Namoz vaqtlari yuklanmoqda…';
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
  String get arabicName => 'Арабча номи';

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
  String prayerReminderTiming(String timing) {
    return 'Вақти: $timing';
  }

  @override
  String prayerReminderTimingFor(String prayer) {
    return '$prayer: эслатма вақти';
  }

  @override
  String get prayerReminderTimingOnTime => 'Ўз вақтида';

  @override
  String prayerReminderTimingMinutesBefore(int minutes) {
    return '$minutes дақиқа олдин';
  }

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

  @override
  String get prayerReminderPreferences => 'Эслатма режимлари';

  @override
  String get prayerReminderModeOff => 'Ўчиқ';

  @override
  String get prayerReminderModeVibration => 'Тебраниш';

  @override
  String get prayerReminderModeShortAdhan => 'Қисқа азон';

  @override
  String get prayerReminderModeFullAdhan => 'Тўлиқ азон';

  @override
  String get prayerReminderModeUnconfirmed => 'Сақланган режим тасдиқланмади';

  @override
  String get prayerReminderDelivery => 'Эслатмаларни етказиш ҳолати';

  @override
  String get prayerReminderNoTimetable => 'Намоз вақтлари ҳозирча мавжуд эмас.';

  @override
  String get prayerReminderUnsupported =>
      'Бу қурилмада эслатмаларни етказиш имконияти йўқ.';

  @override
  String get prayerReminderDeliveryDisabled =>
      'Эслатмаларни етказиш ўчирилган.';

  @override
  String get prayerReminderNotificationsAllowed =>
      'Билдиришномаларга рухсат берилган';

  @override
  String get prayerReminderNotificationsDenied =>
      'Билдиришномаларга рухсат берилмаган';

  @override
  String get prayerReminderExactAlarmsAllowed =>
      'Аниқ сигналларга рухсат берилган';

  @override
  String get prayerReminderExactAlarmsDenied =>
      'Аниқ сигналларга рухсат берилмаган';

  @override
  String get prayerReminderBatteryRestricted => 'Батарея чекловлари фаол';

  @override
  String get prayerReminderBatteryUnrestricted => 'Батарея чекловлари йўқ';

  @override
  String get prayerReminderOpenNotificationSettings =>
      'Билдиришнома созламаларини очиш';

  @override
  String get prayerReminderOpenExactAlarmSettings =>
      'Аниқ сигнал созламаларини очиш';

  @override
  String get prayerReminderOpenBatterySettings => 'Батарея созламаларини очиш';

  @override
  String get prayerReminderCheckingDelivery =>
      'Эслатмаларни етказиш текширилмоқда…';

  @override
  String get prayerReminderLoadingPreferences =>
      'Эслатма созламалари юкланмоқда…';

  @override
  String get prayerReminderSaving => 'Эслатма сақланмоқда…';

  @override
  String get prayerReminderOpeningSettings => 'Қурилма созламалари очилмоқда…';

  @override
  String get prayerReminderPreferencesError =>
      'Эслатма созламаларини юклаб бўлмади.';

  @override
  String get prayerReminderStatusError =>
      'Эслатмаларни етказишни текшириб бўлмади.';

  @override
  String get prayerReminderSaveError => 'Эслатмани сақлаб бўлмади.';

  @override
  String prayerReminderRetrySave(String prayer) {
    return '$prayer намози эслатмасини сақлашни қайта уриниш';
  }

  @override
  String get prayerReminderSettingsError =>
      'Қурилма созламаларини очиб бўлмади.';

  @override
  String get prayerTrendsTitle => 'Намозлар тенденцияси';

  @override
  String get prayerTrendsExemptNote => 'Ҳисобдан чиқарилган кунлар саналмайди.';

  @override
  String get prayerTrendNoTrackedDays => 'Кузатилган кунлар йўқ';

  @override
  String get prayerTrendFastingBalance => 'Қазо рўзалар баланси';

  @override
  String get prayerWeekTitle => 'Етти кунлик кўриниш';

  @override
  String prayerWeekStreak(String days) {
    return 'Кунлар кетма-кетлиги: $days';
  }

  @override
  String get prayerWeekLoading => 'Етти кунлик кўриниш юкланмоқда…';

  @override
  String get prayerWeekLoadError => 'Етти кунлик кўринишни юклаб бўлмади.';

  @override
  String prayerWeekDayDetail(
    int completed,
    int total,
    int missed,
    int unrecorded,
    int future,
  ) {
    return '$completed дан $total бажарилди, $missed ўтказиб юборилган, $unrecorded белгиланмаган, $future ҳали келмаган';
  }

  @override
  String get fastingTitle => 'Рўза кундалиги';

  @override
  String fastingBalance(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count кун қазо рўза бор',
      one: '1 кун қазо рўза бор',
      zero: 'Қазо рўзалар йўқ',
    );
    return '$_temp0';
  }

  @override
  String get fastingEmpty => 'Ўтказиб юборилган рўзалар ёзилмаган.';

  @override
  String get fastingAddMissed => 'Ўтказиб юборилган рўзани қўшиш';

  @override
  String fastingMissedDate(String date) {
    return 'Ўтказиб юборилган сана: $date';
  }

  @override
  String fastingMakeUpDate(String date) {
    return 'Қазо санаси: $date';
  }

  @override
  String get fastingReason => 'Сабаб (мажбурий эмас)';

  @override
  String fastingMadeUpOn(String date) {
    return '$date да қазо қилинган';
  }

  @override
  String get fastingOutstanding => 'Ҳали қазо қилинмаган';

  @override
  String get fastingRecordMakeUp => 'Қазосини белгилаш';

  @override
  String get fastingUndoMakeUp => 'Қазосини бекор қилиш';

  @override
  String get fastingLoading => 'Рўза кундалиги юкланмоқда.';

  @override
  String get fastingLoadError => 'Рўза кундалигини юклаб бўлмади.';

  @override
  String get fastingSaving => 'Рўза ёзуви сақланмоқда.';

  @override
  String get fastingSaveError => 'Рўза ёзувини сақлаб бўлмади.';

  @override
  String get prayerJournalPause => 'Ҳисобни тўхтатиш';

  @override
  String prayerJournalPausedSince(String date) {
    return '$date дан тўхтатилган';
  }

  @override
  String get prayerJournalResume => 'Ҳисобни давом эттириш';

  @override
  String get prayerJournalResumeToday => 'Бугундан давом эттириш';

  @override
  String get prayerJournalResumeTomorrow => 'Эртадан давом эттириш';

  @override
  String get prayerJournalPauseSaving => 'Тўхтатиш сақланмоқда.';

  @override
  String get prayerJournalPauseError => 'Тўхтатишни сақлаб бўлмади.';

  @override
  String get prayerJournalTitle => 'Намоз кундалиги';

  @override
  String get prayerJournalPreviousDay => 'Олдинги кун';

  @override
  String get prayerJournalNextDay => 'Кейинги кун';

  @override
  String get prayerJournalLoading => 'Намоз кундалиги юкланмоқда…';

  @override
  String get prayerJournalLoadError => 'Намоз кундалигини юклаб бўлмади.';

  @override
  String get prayerJournalMarkOnTime => 'Ўз вақтида';

  @override
  String get prayerJournalMarkLate => 'Кечикиб';

  @override
  String get prayerJournalMarkMissed => 'Ўтказиб юборилган';

  @override
  String get prayerJournalStatusUnrecorded => 'Белгиланмаган';

  @override
  String get prayerJournalStatusFuture => 'Ҳали келмаган';

  @override
  String get prayerJournalStatusExempt => 'Ҳисобга олинмайди';

  @override
  String get prayerJournalPaused => 'Намоз ҳисоби бу кун учун тўхтатилган.';

  @override
  String get prayerJournalSaving => 'Намоз ҳолати сақланмоқда…';

  @override
  String get prayerJournalSaveError => 'Намоз ҳолатини сақлаб бўлмади.';

  @override
  String prayerJournalRetrySave(String prayer) {
    return '$prayer намози ҳолатини сақлашни қайта уриниш';
  }

  @override
  String get prayerCityTitle => 'Намоз учун шаҳар';

  @override
  String get prayerCityChoose => 'Шаҳарни танланг';

  @override
  String get prayerCitySearch => 'Шаҳар қидириш';

  @override
  String get prayerCityUseLocation => 'Жойлашувимдан фойдаланиш';

  @override
  String get prayerCityLocationDenied =>
      'Жойлашувга рухсат берилмаган. Шаҳарни қидиришингиз мумкин.';

  @override
  String get prayerCityLocationBlocked =>
      'Қурилма созламаларида жойлашувга рухсат беринг ёки шаҳарни қидиринг.';

  @override
  String get prayerCityLocationDisabled =>
      'Қурилмада жойлашувни ёқинг ёки шаҳарни қидиринг.';

  @override
  String get prayerCityLocationAvailable => 'Жойлашувдан фойдаланиш мумкин.';

  @override
  String get prayerCityLocationError =>
      'Жойлашувни текшириб бўлмади. Шаҳарни қидиришингиз мумкин.';

  @override
  String get prayerCityNoResults => 'Шаҳарлар топилмади.';

  @override
  String get prayerCitySearchError => 'Шаҳарларни қидириб бўлмади.';

  @override
  String get prayerCityLoadError => 'Намоз учун шаҳарни юклаб бўлмади.';

  @override
  String get prayerCitySaveError => 'Намоз учун шаҳарни сақлаб бўлмади.';

  @override
  String prayerCitySuggestion(String city) {
    return 'Намоз вақтлари учун $city шаҳри танлансинми?';
  }

  @override
  String prayerCityCurrent(String city) {
    return 'Жорий шаҳар: $city';
  }

  @override
  String get prayerCityConfirm => 'Шу шаҳарни танлаш';

  @override
  String get tabPrayer => 'Намоз';

  @override
  String get prayerSunrise => 'Қуёш чиқиши';

  @override
  String get prayerNext => 'Кейинги намоз';

  @override
  String get prayerToday => 'Бугун';

  @override
  String get prayerPreviousDate => 'Олдинги сана';

  @override
  String get prayerNextDate => 'Кейинги сана';

  @override
  String get prayerTimetableNoCity =>
      'Намоз вақтларини кўриш учун шаҳарни танланг.';

  @override
  String get prayerTimetableLoadError => 'Намоз жадвалини юклаб бўлмади.';

  @override
  String get prayerTimetableRetry => 'Қайта уриниш';

  @override
  String get prayerTimetableUnavailable => 'Мавжуд эмас';

  @override
  String get prayerHijriUnavailable => 'Ҳижрий сана мавжуд эмас';

  @override
  String prayerHijriDate(String day, String month, String year) {
    return 'Ҳижрий $day/$month/$year';
  }

  @override
  String get prayerHijriCorrection => 'Ҳижрий санани тузатиш';

  @override
  String get prayerHijriMinus => '−1 кун';

  @override
  String get prayerHijriZero => '0 кун';

  @override
  String get prayerHijriPlus => '+1 кун';

  @override
  String get prayerHijriSaveError =>
      'Ҳижрий сана тузатишини янгилаш якунланмади.';

  @override
  String prayerCountdownSpoken(int hours, int minutes, int seconds) {
    return '$hours соат, $minutes дақиқа, $seconds сония қолди';
  }

  @override
  String get prayerAdditionalTimesTitle => 'Қўшимча ибодат вақтлари';

  @override
  String get prayerAdditionalDuha => 'Зуҳо бошланишининг тахминий вақти';

  @override
  String get prayerAdditionalMiddleOfNight => 'Туннинг ўртаси';

  @override
  String get prayerAdditionalLastThird =>
      'Туннинг охирги учдан бир қисми бошланиши';

  @override
  String prayerAdditionalTimeOnDate(String time, String date) {
    return '$time · $date';
  }

  @override
  String get prayerCalculationSettings => 'Ҳисоблаш созламалари';

  @override
  String get prayerCalculationMethod => 'Усул';

  @override
  String get prayerCalculationLocal => 'Маҳаллий усул';

  @override
  String get prayerCalculationMwl => 'Мусулмонлар жаҳон лигаси';

  @override
  String get prayerCalculationKarachi => 'Карочи';

  @override
  String get prayerCalculationCustom => 'Махсус усул';

  @override
  String get prayerCalculationAsrRule => 'Аср қоидаси';

  @override
  String get prayerCalculationHanafi => 'Ҳанафий';

  @override
  String get prayerCalculationStandard => 'Стандарт';

  @override
  String get prayerCalculationHighLatitude => 'Юқори кенглик қоидаси';

  @override
  String get prayerCalculationRuleDefault => 'Усулдаги қоида';

  @override
  String get prayerCalculationSeventh => 'Туннинг еттидан бири';

  @override
  String get prayerCalculationAngleRule => 'Шафақ бурчаги';

  @override
  String get prayerCalculationAngles => 'Шафақ бурчаклари';

  @override
  String get prayerCalculationFajrAngle => 'Бомдод бурчаги';

  @override
  String get prayerCalculationIshaAngle => 'Хуфтон бурчаги';

  @override
  String get prayerCalculationAngleDefault => 'Усул бўйича';

  @override
  String get prayerCalculationDegrees => '°';

  @override
  String get prayerCalculationOffsets => 'Вақт тузатишлари';

  @override
  String get prayerCalculationMinutes => 'дақ';

  @override
  String get prayerCalculationInvalid => 'Белгиланган қийматларни текширинг.';

  @override
  String prayerCalculationAngleError(int minimum, int maximum) {
    return '$minimum° дан $maximum° гача бурчак киритинг.';
  }

  @override
  String prayerCalculationOffsetError(String minimum, String maximum) {
    return '$minimum дан $maximum гача бутун дақиқа киритинг.';
  }

  @override
  String get prayerCalculationSaveError =>
      'Ҳисоблаш созламаларини янгилаб бўлмади.';

  @override
  String get habitConsistencyLongestStreak => 'Энг узун кетма-кетлик';

  @override
  String habitConsistencyStreakDays(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString кун';
  }

  @override
  String get habitConsistencyCompletion => 'Бажарилиш';

  @override
  String get habitConsistencyNoScheduledDays => 'Режалаштирилган кунлар йўқ';

  @override
  String get habitConsistencyActiveHabits => 'Фаол одатлар';

  @override
  String habitConsistencyMetricLabel(String label, String value) {
    return '$label, $value';
  }

  @override
  String get habitCalendarTitle => 'Одатлар';

  @override
  String get plannerTimelineTitle => 'Кун режаси';

  @override
  String get plannerBrowseDates => 'Режа санасини танлаш';

  @override
  String get plannerPreviousMonth => 'Олдинги ой';

  @override
  String get plannerNextMonth => 'Кейинги ой';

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
      'd1': 'душанба',
      'd2': 'сешанба',
      'd3': 'чоршанба',
      'd4': 'пайшанба',
      'd5': 'жума',
      'd6': 'шанба',
      'other': 'якшанба',
    });
    return '$_temp0';
  }

  @override
  String plannerMonthHeading(Object month, Object year) {
    return '$year йил $month';
  }

  @override
  String plannerFullDate(
    Object day,
    Object month,
    Object weekday,
    Object year,
  ) {
    return '$weekday, $year йил $day $month';
  }

  @override
  String get plannerChooseCivilDate => 'Машғулот санасини танланг';

  @override
  String get plannerStartOutsideDay =>
      'Режанинг шу куни ичида бошланиш вақтини танланг.';

  @override
  String get plannerTimelineLoading => 'Кун режаси юкланмоқда…';

  @override
  String get plannerTimelineError => 'Кун режасини юклаб бўлмади.';

  @override
  String get plannerTimelineUnavailable =>
      'Бу режа куни учун намоз вақтлари мавжуд эмас.';

  @override
  String get plannerTimelineEmpty =>
      'Бу кунга ҳеч қандай машғулот режалаштирилмаган.';

  @override
  String get plannerTimelineCurrent => 'Жорий оралиқ';

  @override
  String get plannerTimelineUnresolved =>
      'Бошланиш вақти белгиланмаган машғулотлар';

  @override
  String get plannerTimelineOtherArea => 'Ҳаётнинг бошқа соҳаси';

  @override
  String plannerQuickAdd(String prayer) {
    return 'Машғулот қўшиш: $prayer';
  }

  @override
  String get plannerQuickDetails => 'Машғулотни созлаш';

  @override
  String get plannerEditActivity => 'Машғулотни таҳрирлаш';

  @override
  String get plannerFixedTime => 'Аниқ вақт';

  @override
  String get plannerPrayerRelative => 'Намозга нисбатан';

  @override
  String get plannerPrayerRequired => 'Намозни танланг.';

  @override
  String get plannerPrayerOffset =>
      'Намоздан фарқи, дақиқада (− олдин, + кейин)';

  @override
  String get plannerOffsetError => 'Дақиқаларни бутун сон билан киритинг.';

  @override
  String plannerPrayerOffsetValue(String prayer, int minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return '$prayer: $minutesString дақ фарқ';
  }

  @override
  String get plannerActivityDetails => 'Машғулот тафсилотлари';

  @override
  String get plannerActivityLoadError => 'Машғулотни юклаб бўлмади.';

  @override
  String get plannerActivityMissing => 'Бу машғулот энди мавжуд эмас.';

  @override
  String get plannerActivityNoStart => 'Бошланиш вақти мавжуд эмас';

  @override
  String get plannerActivityCompleted => 'Бажарилган';

  @override
  String get plannerActivityPending => 'Бажарилмаган';

  @override
  String get plannerActivityActionError =>
      'Машғулотни ўзгартириб бўлмади. Қайта уриниб кўринг.';

  @override
  String get plannerReopenActivity => 'Режага қайтариш';

  @override
  String get plannerCompleteActivity => 'Бажарилди деб белгилаш';

  @override
  String get plannerRemoveActivity => 'Машғулотни ўчириш';

  @override
  String get plannerRemoveConfirmation => 'Машғулот режангиздан ўчирилади.';

  @override
  String habitCalendarGridDays(int days) {
    return 'Охирги $days якунланган кун';
  }

  @override
  String habitCalendarStreakDays(int days) {
    return 'Кетма-кетлик даври ($days кун)';
  }

  @override
  String habitCalendarDateRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get habitCalendarCompleted => 'Бажарилган';

  @override
  String get habitCalendarMissed => 'Ўтказиб юборилган';

  @override
  String get habitCalendarUnscheduled => 'Режалаштирилмаган';

  @override
  String get habitCalendarLoading => 'Одатлар юкланмоқда…';

  @override
  String get habitCalendarEmpty => 'Одатлар тарихи ҳали йўқ.';

  @override
  String get habitCalendarError => 'Одатларни юклаб бўлмади.';

  @override
  String get habitCalendarRetry => 'Қайта уриниш';

  @override
  String habitCalendarDayLabel(String habit, String date, String state) {
    return '$habit, $date, $state';
  }

  @override
  String get habitAnalysisTitle => 'Таҳлил';

  @override
  String habitAnalysisDays(int days) {
    return '$days кун';
  }

  @override
  String get habitAnalysisCurrentPeriod => 'Жорий давр';

  @override
  String get habitAnalysisPreviousPeriod => 'Олдинги давр';

  @override
  String habitAnalysisCompletedCount(String count) {
    return 'Бажарилган машғулотлар: $count';
  }

  @override
  String habitAnalysisTotalDuration(String duration) {
    return 'Умумий давомийлик: $duration';
  }

  @override
  String habitAnalysisDailyAverage(String duration) {
    return 'Кунлик ўртача: $duration';
  }

  @override
  String get habitAnalysisNoPrevious => 'Олдинги даврда ёзувлар йўқ.';

  @override
  String habitAnalysisCurrentValue(String duration) {
    return 'Жорий: $duration';
  }

  @override
  String habitAnalysisPreviousValue(String duration) {
    return 'Олдинги: $duration';
  }

  @override
  String habitAnalysisChangeValue(String duration) {
    return 'Фарқ: $duration';
  }

  @override
  String get habitAnalysisCompletedTime => 'Бажарилган ишлар';

  @override
  String get habitAnalysisLoading => 'Таҳлил юкланмоқда…';

  @override
  String get habitAnalysisError => 'Таҳлилни юклаб бўлмади.';

  @override
  String get habitAnalysisEmpty => 'Бу беш соҳада бажарилган ишлар йўқ.';

  @override
  String get habitCalendarExample =>
      'Фақат мисол: китоб ўқишни режалаштирсангиз, қайси кунлари ўқиганингиз бу ерда кўринади.';

  @override
  String get habitAnalysisExample =>
      'Фақат мисол: 14 дақиқа тафаккур маънавий соҳага қўшилади.';

  @override
  String get activityAdd => 'Машғулот қўшиш';

  @override
  String get activityAdded => 'Машғулот қўшилди.';

  @override
  String get activityName => 'Машғулот номи';

  @override
  String get activityNameError => 'Машғулот номини киритинг.';

  @override
  String get activityTime => 'Бошланиш вақти (СС:дд)';

  @override
  String get activityTimeError =>
      '00:00 дан 23:59 гача бўлган вақтни киритинг.';

  @override
  String get activityDuration => 'Давомийлиги (дақиқа)';

  @override
  String get activityDurationError =>
      'Дақиқалар сонини нолдан катта бутун сон билан киритинг.';

  @override
  String get activityArea => 'Ҳаёт соҳаси';

  @override
  String get activityAreaError => 'Ҳаёт соҳасини танланг.';

  @override
  String get activitySaving => 'Сақланмоқда…';

  @override
  String get activitySaveError =>
      'Машғулотни сақлаб бўлмади. Қайта уриниб кўринг.';

  @override
  String get activityLoadingDate => 'Сана юкланмоқда…';

  @override
  String get activityDateError => 'Санани юклаб бўлмади.';

  @override
  String get habitAnalysisPhysical => 'Жисмоний';

  @override
  String get habitAnalysisSocial => 'Ижтимоий';

  @override
  String get habitAnalysisFinancial => 'Молиявий';

  @override
  String get habitAnalysisEducational => 'Таълим';

  @override
  String get habitAnalysisSpiritual => 'Маънавий';

  @override
  String get habitAnalysisOther => 'Бошқа соҳалардаги вақт';

  @override
  String habitAnalysisMinutes(String value) {
    return '$value дақ';
  }

  @override
  String habitAnalysisLessThan(String duration) {
    return '$durationдан кам';
  }

  @override
  String habitAnalysisValueLabel(String area, String duration) {
    return '$area, $duration';
  }

  @override
  String get fajrAlarmTitle => 'Бомдод будильниги';

  @override
  String get fajrAlarmEnable => 'Будильник';

  @override
  String get fajrAlarmLoading => 'Будильник юкланмоқда…';

  @override
  String get fajrAlarmLoadError => 'Будильникни юклаб бўлмади.';

  @override
  String get fajrAlarmSaving => 'Будильник сақланмоқда…';

  @override
  String get fajrAlarmSaveError => 'Будильникни сақлаб бўлмади.';

  @override
  String get fajrAlarmUnconfirmed =>
      'Сақланган будильник тасдиқланмади. Давом этиш учун қайта юкланг.';

  @override
  String get fajrAlarmReload => 'Будильникни қайта юклаш';

  @override
  String get fajrAlarmRetrySave => 'Будильникни сақлашни қайта уриниш';

  @override
  String get fajrAlarmNext => 'Кейинги будильник';

  @override
  String get fajrAlarmOffset => 'Бомдоддан кейинги вақт';

  @override
  String get fajrAlarmOffsetAtFajr => 'Бомдод вақтида';

  @override
  String fajrAlarmOffsetMinutes(int minutes) {
    return 'Бомдоддан $minutes дақиқа кейин';
  }

  @override
  String fajrAlarmTodayWindow(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Бугун Бомдоддан кейин кўпи билан $minutes дақиқа.',
      zero: 'Бугун фақат Бомдод вақтида.',
    );
    return '$_temp0';
  }

  @override
  String get fajrAlarmNoneForOffset => 'Бу вақт учун кейинги будильник йўқ.';

  @override
  String get fajrAlarmUnsupported =>
      'Бу қурилмада будильник қўллаб-қувватланмайди.';

  @override
  String get fajrAlarmNotificationsBlocked =>
      'Билдиришномаларга рухсат берилмаган, шунинг учун будильникни режалаштириб бўлмайди.';

  @override
  String get fajrAlarmExactAlarmsBlocked =>
      'Аниқ сигналларга рухсат берилмаган, шунинг учун будильникни режалаштириб бўлмайди.';

  @override
  String get plannerRepeat => 'Такрорлаш';

  @override
  String get plannerRepeatOnce => 'Такрорланмайди';

  @override
  String get plannerRepeatDaily => 'Ҳар куни';

  @override
  String get plannerRepeatWeekdays => 'Иш кунлари (ду–жу)';

  @override
  String get plannerRepeatWeekly => 'Ҳар ҳафта';

  @override
  String plannerRepeatWeeklyOn(String weekday) {
    return 'Ҳар ҳафта: $weekday';
  }

  @override
  String get plannerRepeatLoading => 'Такрор юкланмоқда…';

  @override
  String get plannerRepeatLoadError => 'Такрор қоидасини юклаб бўлмади.';

  @override
  String get plannerEditRecurringTitle => 'Такрорланувчи машғулотни таҳрирлаш';

  @override
  String get plannerEditRecurringExplain =>
      'Нимани ўзгартиришни танланг. Аввалги такрорлар аввалгидек қолади.';

  @override
  String get plannerEditOccurrenceOnly => 'Фақат шу такрор';

  @override
  String get plannerEditOccurrenceAndFuture => 'Шу ва кейинги такрорлар';

  @override
  String get plannerRepeatMonthly => 'Ҳар ой';

  @override
  String get plannerRepeatCustom => 'Танланган ҳафта кунлари';

  @override
  String get plannerCustomDaysError => 'Камида битта ҳафта кунини танланг.';

  @override
  String get plannerPreviewTitle => 'Жадвал кўриниши';

  @override
  String get plannerPreviewLoading => 'Кўриниш юкланмоқда…';

  @override
  String get plannerPreviewError => 'Кўринишни юклаб бўлмади.';

  @override
  String get plannerPreviewIncomplete =>
      'Кўринишни кўриш учун машғулотни тўлдиринг.';

  @override
  String get plannerPreviewChooseDate =>
      'Кўринишни кўриш учун сақлашда машғулот санасини танланг.';

  @override
  String plannerPreviewNext(String date) {
    return 'Кейинги такрор: $date';
  }

  @override
  String plannerPreviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Бу ойда $count та такрор',
      zero: 'Бу ойда такрор йўқ',
    );
    return '$_temp0';
  }

  @override
  String plannerPreviewDuration(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Ҳар бири $minutes дақиқа',
    );
    return '$_temp0';
  }

  @override
  String get tabQibla => 'Қибла';

  @override
  String get close => 'Ёпиш';

  @override
  String qiblaCity(String city) {
    return '$city учун қибла';
  }

  @override
  String get qiblaLoading => 'Қибла йўналиши аниқланмоқда…';

  @override
  String get qiblaLoadError => 'Қибла йўналишини юклаб бўлмади.';

  @override
  String get qiblaBearingLabel => 'Қибла азимути';

  @override
  String qiblaDegrees(String degrees) {
    return '$degrees°';
  }

  @override
  String get qiblaCompassLabel => 'Қибла компаси';

  @override
  String get qiblaAligned => 'Сиз қиблага қараб турибсиз.';

  @override
  String qiblaTurnClockwise(String degrees) {
    return 'Соат йўналиши бўйича $degrees° буринг';
  }

  @override
  String qiblaTurnCounterclockwise(String degrees) {
    return 'Соат йўналишига тескари $degrees° буринг';
  }

  @override
  String get qiblaCalibrationHint =>
      'Компасни калибрланг: телефонни саккиз шаклида ҳаракатлантиринг.';

  @override
  String get qiblaHeadingUnavailable =>
      'Компас мавжуд эмас. Рақамли азимут барибир қибла йўналишини кўрсатади.';

  @override
  String get qiblaLocationUnavailable =>
      'Қибла йўналишини ҳисоблаш учун шаҳарни танланг.';

  @override
  String get qiblaInfoTitle => 'Қибла бўйича маслаҳатлар';

  @override
  String get qiblaTipFlat => 'Телефонни ясси, экрани юқорига қаратиб ушланг.';

  @override
  String get qiblaTipLocation =>
      'Саёҳатда бўлсангиз, тасдиқланган шаҳарни янгиланг.';

  @override
  String get qiblaTipInterference =>
      'Магнит шовқинидан сақланиш учун металл ва электроникадан узоқлашинг.';

  @override
  String get readingJournalTitle => 'Ўқиш кундалиги';

  @override
  String get readingEmptyTitle => 'Ўқиш кундалигини бошланг';

  @override
  String get readingEmptyBody => 'Ўқишингизни кузатиш учун китоб қўшинг.';

  @override
  String get readingAddBook => 'Китоб қўшиш';

  @override
  String get readingBookTitle => 'Китоб номи';

  @override
  String get readingTotalPages => 'Жами саҳифалар';

  @override
  String get readingCategory => 'Туркум';

  @override
  String get readingCategoryIslamic => 'Исломий';

  @override
  String get readingCategoryGeneral => 'Умумий';

  @override
  String get readingCategoryFiction => 'Бадиий';

  @override
  String get readingTitleRequired => 'Китоб номини киритинг';

  @override
  String get readingPagesInvalid => 'Мусбат саҳифалар сонини киритинг';

  @override
  String readingPagesValue(int pages) {
    return 'Саҳифалар: $pages';
  }

  @override
  String get readingLoadError => 'Ўқиш кундалигини юклаб бўлмади.';

  @override
  String get readingSaveFailed => 'Китобни сақлаб бўлмади.';

  @override
  String readingPageOfTotal(int current, int total) {
    return '$total саҳифадан $current-саҳифа';
  }

  @override
  String readingProgressPercent(int percent) {
    return '$percent%';
  }

  @override
  String readingProgressSpoken(int current, int total, int percent) {
    return '$total саҳифадан $current-саҳифа, $percent% ўқилган.';
  }

  @override
  String get readingCompleted => 'Ўқиб бўлинди';

  @override
  String readingAdvancePages(int pages) {
    return '+$pages';
  }

  @override
  String get readingCorrectPage => 'Жорий саҳифа';

  @override
  String get readingCorrectSave => 'Саҳифани сақлаш';

  @override
  String readingCorrectionInvalid(int total) {
    return '0 дан $total гача саҳифа киритинг';
  }

  @override
  String get readingProgressLoadError => 'Китобни юклаб бўлмади.';

  @override
  String get readingProgressSaveFailed => 'Ўқиш жараёнини сақлаб бўлмади.';

  @override
  String get homeNextPrayerLoading => 'Намоз вақтлари юкланмоқда…';
}
