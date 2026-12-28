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
  String get arabicName => 'Arabic name';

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
  String prayerReminderTiming(String timing) {
    return 'Timing: $timing';
  }

  @override
  String prayerReminderTimingFor(String prayer) {
    return '$prayer reminder timing';
  }

  @override
  String get prayerReminderTimingOnTime => 'On time';

  @override
  String prayerReminderTimingMinutesBefore(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes before',
      one: '1 minute before',
    );
    return '$_temp0';
  }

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

  @override
  String get prayerReminderPreferences => 'Reminder modes';

  @override
  String get prayerReminderModeOff => 'Off';

  @override
  String get prayerReminderModeVibration => 'Vibration';

  @override
  String get prayerReminderModeShortAdhan => 'Short adhan';

  @override
  String get prayerReminderModeFullAdhan => 'Full adhan';

  @override
  String get prayerReminderModeUnconfirmed => 'Saved mode not confirmed';

  @override
  String get prayerReminderDelivery => 'Delivery status';

  @override
  String get prayerReminderNoTimetable => 'Prayer times are not available yet.';

  @override
  String get prayerReminderUnsupported =>
      'Reminder delivery is not supported on this device.';

  @override
  String get prayerReminderDeliveryDisabled => 'Reminder delivery is disabled.';

  @override
  String get prayerReminderNotificationsAllowed => 'Notifications allowed';

  @override
  String get prayerReminderNotificationsDenied => 'Notifications not allowed';

  @override
  String get prayerReminderExactAlarmsAllowed => 'Exact alarms allowed';

  @override
  String get prayerReminderExactAlarmsDenied => 'Exact alarms not allowed';

  @override
  String get prayerReminderBatteryRestricted => 'Battery restrictions active';

  @override
  String get prayerReminderBatteryUnrestricted => 'No battery restrictions';

  @override
  String get prayerReminderOpenNotificationSettings =>
      'Open notification settings';

  @override
  String get prayerReminderOpenExactAlarmSettings =>
      'Open exact alarm settings';

  @override
  String get prayerReminderOpenBatterySettings => 'Open battery settings';

  @override
  String get prayerReminderCheckingDelivery => 'Checking reminder delivery…';

  @override
  String get prayerReminderLoadingPreferences =>
      'Loading reminder preferences…';

  @override
  String get prayerReminderSaving => 'Saving reminder…';

  @override
  String get prayerReminderOpeningSettings => 'Opening device settings…';

  @override
  String get prayerReminderPreferencesError =>
      'Could not load reminder preferences.';

  @override
  String get prayerReminderStatusError => 'Could not check reminder delivery.';

  @override
  String get prayerReminderSaveError => 'Could not save the reminder.';

  @override
  String prayerReminderRetrySave(String prayer) {
    return 'Retry saving the $prayer reminder';
  }

  @override
  String get prayerReminderSettingsError => 'Could not open device settings.';

  @override
  String get prayerTrendsTitle => 'Prayer trends';

  @override
  String get prayerTrendsExemptNote => 'Exempt days are not counted.';

  @override
  String get prayerTrendNoTrackedDays => 'No tracked days';

  @override
  String get prayerTrendFastingBalance => 'Fasting balance';

  @override
  String get prayerWeekTitle => 'Seven-day overview';

  @override
  String prayerWeekStreak(String days) {
    return 'Day streak: $days';
  }

  @override
  String get prayerWeekLoading => 'Loading the seven-day overview…';

  @override
  String get prayerWeekLoadError => 'Could not load the seven-day overview.';

  @override
  String prayerWeekDayDetail(
    int completed,
    int total,
    int missed,
    int unrecorded,
    int future,
  ) {
    return '$completed of $total completed, $missed missed, $unrecorded not recorded, $future not yet due';
  }

  @override
  String get fastingTitle => 'Fasting ledger';

  @override
  String fastingBalance(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fasts to make up',
      one: '1 fast to make up',
      zero: 'No fasts to make up',
    );
    return '$_temp0';
  }

  @override
  String get fastingEmpty => 'No missed fasts recorded.';

  @override
  String get fastingAddMissed => 'Add missed fast';

  @override
  String fastingMissedDate(String date) {
    return 'Missed date: $date';
  }

  @override
  String fastingMakeUpDate(String date) {
    return 'Make-up date: $date';
  }

  @override
  String get fastingReason => 'Reason (optional)';

  @override
  String fastingMadeUpOn(String date) {
    return 'Made up on $date';
  }

  @override
  String get fastingOutstanding => 'Not made up yet';

  @override
  String get fastingRecordMakeUp => 'Record make-up';

  @override
  String get fastingUndoMakeUp => 'Undo make-up';

  @override
  String get fastingLoading => 'Loading the fasting ledger.';

  @override
  String get fastingLoadError => 'Could not load the fasting ledger.';

  @override
  String get fastingSaving => 'Saving the fasting record.';

  @override
  String get fastingSaveError => 'Could not save the fasting record.';

  @override
  String get prayerJournalPause => 'Pause tracking';

  @override
  String prayerJournalPausedSince(String date) {
    return 'Paused since $date';
  }

  @override
  String get prayerJournalResume => 'Resume tracking';

  @override
  String get prayerJournalResumeToday => 'Resume from today';

  @override
  String get prayerJournalResumeTomorrow => 'Resume from tomorrow';

  @override
  String get prayerJournalPauseSaving => 'Saving the pause.';

  @override
  String get prayerJournalPauseError => 'Could not save the pause.';

  @override
  String get prayerJournalTitle => 'Prayer journal';

  @override
  String get prayerJournalPreviousDay => 'Previous day';

  @override
  String get prayerJournalNextDay => 'Next day';

  @override
  String get prayerJournalLoading => 'Loading prayer journal…';

  @override
  String get prayerJournalLoadError => 'Could not load the prayer journal.';

  @override
  String get prayerJournalMarkOnTime => 'On time';

  @override
  String get prayerJournalMarkLate => 'Late';

  @override
  String get prayerJournalMarkMissed => 'Missed';

  @override
  String get prayerJournalStatusUnrecorded => 'Not recorded';

  @override
  String get prayerJournalStatusFuture => 'Not yet due';

  @override
  String get prayerJournalStatusExempt => 'Exempt';

  @override
  String get prayerJournalPaused => 'Prayer tracking is paused for this day.';

  @override
  String get prayerJournalSaving => 'Saving prayer status…';

  @override
  String get prayerJournalSaveError => 'Could not save the prayer status.';

  @override
  String prayerJournalRetrySave(String prayer) {
    return 'Retry saving the $prayer status';
  }

  @override
  String get prayerCityTitle => 'Prayer city';

  @override
  String get prayerCityChoose => 'Choose a city';

  @override
  String get prayerCitySearch => 'Search cities';

  @override
  String get prayerCityUseLocation => 'Use my location';

  @override
  String get prayerCityLocationDenied =>
      'Location access is off. You can search by city.';

  @override
  String get prayerCityLocationBlocked =>
      'Allow location in system settings or search by city.';

  @override
  String get prayerCityLocationDisabled =>
      'Turn on device location or search by city.';

  @override
  String get prayerCityLocationAvailable => 'Location is available.';

  @override
  String get prayerCityLocationError =>
      'Could not check location. You can search by city.';

  @override
  String get prayerCityNoResults => 'No cities found.';

  @override
  String get prayerCitySearchError => 'Could not search for cities.';

  @override
  String get prayerCityLoadError => 'Could not load the prayer city.';

  @override
  String get prayerCitySaveError => 'Could not save the prayer city.';

  @override
  String prayerCitySuggestion(String city) {
    return 'Use $city for prayer times?';
  }

  @override
  String prayerCityCurrent(String city) {
    return 'Current city: $city';
  }

  @override
  String get prayerCityConfirm => 'Use this city';

  @override
  String get tabPrayer => 'Prayer';

  @override
  String get prayerSunrise => 'Sunrise';

  @override
  String get prayerNext => 'Next prayer';

  @override
  String get prayerToday => 'Today';

  @override
  String get prayerPreviousDate => 'Previous date';

  @override
  String get prayerNextDate => 'Next date';

  @override
  String get prayerTimetableNoCity => 'Choose a city to see prayer times.';

  @override
  String get prayerTimetableLoadError => 'Could not load the prayer timetable.';

  @override
  String get prayerTimetableRetry => 'Retry';

  @override
  String get prayerTimetableUnavailable => 'Unavailable';

  @override
  String get prayerHijriUnavailable => 'Hijri date unavailable';

  @override
  String prayerHijriDate(String day, String month, String year) {
    return 'Hijri $day/$month/$year';
  }

  @override
  String get prayerHijriCorrection => 'Hijri correction';

  @override
  String get prayerHijriMinus => '−1 day';

  @override
  String get prayerHijriZero => '0 days';

  @override
  String get prayerHijriPlus => '+1 day';

  @override
  String get prayerHijriSaveError =>
      'Could not finish updating the Hijri correction.';

  @override
  String prayerCountdownSpoken(int hours, int minutes, int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours',
      one: '1 hour',
    );
    String _temp1 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    String _temp2 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds seconds',
      one: '1 second',
    );
    return '$_temp0, $_temp1, $_temp2 remaining';
  }

  @override
  String get prayerAdditionalTimesTitle => 'Additional worship times';

  @override
  String get prayerAdditionalDuha => 'Approximate Duha start';

  @override
  String get prayerAdditionalMiddleOfNight => 'Middle of the night';

  @override
  String get prayerAdditionalLastThird => 'Start of the last third';

  @override
  String prayerAdditionalTimeOnDate(String time, String date) {
    return '$time · $date';
  }

  @override
  String get prayerCalculationSettings => 'Calculation settings';

  @override
  String get prayerCalculationMethod => 'Method';

  @override
  String get prayerCalculationLocal => 'Local default';

  @override
  String get prayerCalculationMwl => 'Muslim World League';

  @override
  String get prayerCalculationKarachi => 'Karachi';

  @override
  String get prayerCalculationCustom => 'Custom';

  @override
  String get prayerCalculationAsrRule => 'Asr rule';

  @override
  String get prayerCalculationHanafi => 'Hanafi';

  @override
  String get prayerCalculationStandard => 'Standard';

  @override
  String get prayerCalculationHighLatitude => 'High-latitude rule';

  @override
  String get prayerCalculationRuleDefault => 'Use method default';

  @override
  String get prayerCalculationSeventh => 'One seventh of the night';

  @override
  String get prayerCalculationAngleRule => 'Twilight angle';

  @override
  String get prayerCalculationAngles => 'Twilight angles';

  @override
  String get prayerCalculationFajrAngle => 'Fajr angle';

  @override
  String get prayerCalculationIshaAngle => 'Isha angle';

  @override
  String get prayerCalculationAngleDefault => 'Method default';

  @override
  String get prayerCalculationDegrees => '°';

  @override
  String get prayerCalculationOffsets => 'Time offsets';

  @override
  String get prayerCalculationMinutes => 'min';

  @override
  String get prayerCalculationInvalid => 'Check the highlighted values.';

  @override
  String prayerCalculationAngleError(int minimum, int maximum) {
    return 'Enter an angle from $minimum° to $maximum°.';
  }

  @override
  String prayerCalculationOffsetError(String minimum, String maximum) {
    return 'Enter whole minutes from $minimum to $maximum.';
  }

  @override
  String get prayerCalculationSaveError =>
      'Could not finish updating the calculation settings.';

  @override
  String get habitConsistencyLongestStreak => 'Longest streak';

  @override
  String habitConsistencyStreakDays(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString days',
      one: '$countString day',
    );
    return '$_temp0';
  }

  @override
  String get habitConsistencyCompletion => 'Completion';

  @override
  String get habitConsistencyNoScheduledDays => 'No scheduled days';

  @override
  String get habitConsistencyActiveHabits => 'Active habits';

  @override
  String habitConsistencyMetricLabel(String label, String value) {
    return '$label, $value';
  }

  @override
  String get habitCalendarTitle => 'Habits';

  @override
  String get plannerTimelineTitle => 'Day planner';

  @override
  String get plannerBrowseDates => 'Browse planner dates';

  @override
  String get plannerPreviousMonth => 'Previous month';

  @override
  String get plannerNextMonth => 'Next month';

  @override
  String plannerMonthName(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      'm1': 'January',
      'm2': 'February',
      'm3': 'March',
      'm4': 'April',
      'm5': 'May',
      'm6': 'June',
      'm7': 'July',
      'm8': 'August',
      'm9': 'September',
      'm10': 'October',
      'm11': 'November',
      'other': 'December',
    });
    return '$_temp0';
  }

  @override
  String plannerWeekdayName(String weekday) {
    String _temp0 = intl.Intl.selectLogic(weekday, {
      'd1': 'Monday',
      'd2': 'Tuesday',
      'd3': 'Wednesday',
      'd4': 'Thursday',
      'd5': 'Friday',
      'd6': 'Saturday',
      'other': 'Sunday',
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
    return '$weekday, $month $day, $year';
  }

  @override
  String get plannerChooseCivilDate => 'Choose the activity date';

  @override
  String get plannerStartOutsideDay =>
      'Choose a start within this planner day.';

  @override
  String get plannerTimelineLoading => 'Loading the planner…';

  @override
  String get plannerTimelineError => 'Could not load the planner.';

  @override
  String get plannerTimelineUnavailable =>
      'Prayer times for this planner day are unavailable.';

  @override
  String get plannerTimelineEmpty => 'No activities planned for this day.';

  @override
  String get plannerTimelineCurrent => 'Current interval';

  @override
  String get plannerTimelineUnresolved => 'Activities without a start time';

  @override
  String get plannerTimelineOtherArea => 'Other life area';

  @override
  String plannerQuickAdd(String prayer) {
    return 'Add activity: $prayer';
  }

  @override
  String get plannerQuickDetails => 'Set activity details';

  @override
  String get plannerEditActivity => 'Edit activity';

  @override
  String get plannerFixedTime => 'Fixed time';

  @override
  String get plannerPrayerRelative => 'Relative to prayer';

  @override
  String get plannerPrayerRequired => 'Choose a prayer.';

  @override
  String get plannerPrayerOffset => 'Minutes from prayer (− before, + after)';

  @override
  String get plannerOffsetError => 'Enter a whole number of minutes.';

  @override
  String plannerPrayerOffsetValue(String prayer, int minutes) {
    final intl.NumberFormat minutesNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    return '$prayer: offset $minutesString min';
  }

  @override
  String get plannerActivityDetails => 'Activity details';

  @override
  String get plannerActivityLoadError => 'Could not load the activity.';

  @override
  String get plannerActivityMissing => 'This activity is no longer available.';

  @override
  String get plannerActivityNoStart => 'Start time unavailable';

  @override
  String get plannerActivityCompleted => 'Completed';

  @override
  String get plannerActivityPending => 'Not completed';

  @override
  String get plannerActivityActionError =>
      'Could not change the activity. Try again.';

  @override
  String get plannerReopenActivity => 'Reopen activity';

  @override
  String get plannerCompleteActivity => 'Mark complete';

  @override
  String get plannerRemoveActivity => 'Remove activity';

  @override
  String get plannerRemoveConfirmation =>
      'This removes the activity from your planner.';

  @override
  String habitCalendarGridDays(int days) {
    return 'Last $days closed days';
  }

  @override
  String habitCalendarStreakDays(int days) {
    return '$days-day streak period';
  }

  @override
  String habitCalendarDateRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get habitCalendarCompleted => 'Completed';

  @override
  String get habitCalendarMissed => 'Missed';

  @override
  String get habitCalendarUnscheduled => 'Unscheduled';

  @override
  String get habitCalendarLoading => 'Loading habits…';

  @override
  String get habitCalendarEmpty => 'No habit history yet.';

  @override
  String get habitCalendarError => 'Could not load habits.';

  @override
  String get habitCalendarRetry => 'Retry';

  @override
  String habitCalendarDayLabel(String habit, String date, String state) {
    return '$habit, $date, $state';
  }

  @override
  String get habitAnalysisTitle => 'Analysis';

  @override
  String habitAnalysisDays(int days) {
    return '$days days';
  }

  @override
  String get habitAnalysisCurrentPeriod => 'Current period';

  @override
  String get habitAnalysisPreviousPeriod => 'Previous period';

  @override
  String habitAnalysisCompletedCount(String count) {
    return 'Completed activities: $count';
  }

  @override
  String habitAnalysisTotalDuration(String duration) {
    return 'Total duration: $duration';
  }

  @override
  String habitAnalysisDailyAverage(String duration) {
    return 'Daily average: $duration';
  }

  @override
  String get habitAnalysisNoPrevious => 'No records in the previous period.';

  @override
  String habitAnalysisCurrentValue(String duration) {
    return 'Current: $duration';
  }

  @override
  String habitAnalysisPreviousValue(String duration) {
    return 'Previous: $duration';
  }

  @override
  String habitAnalysisChangeValue(String duration) {
    return 'Change: $duration';
  }

  @override
  String get habitAnalysisCompletedTime => 'Completed activity';

  @override
  String get habitAnalysisLoading => 'Loading analysis…';

  @override
  String get habitAnalysisError => 'Could not load analysis.';

  @override
  String get habitAnalysisEmpty => 'No completed activity in these five areas.';

  @override
  String get habitCalendarExample =>
      'Example only: A scheduled habit such as reading can show which days you completed it.';

  @override
  String get habitAnalysisExample =>
      'Example only: 14 minutes of reflection would count toward Spiritual time.';

  @override
  String get activityAdd => 'Add activity';

  @override
  String get activityAdded => 'Activity added.';

  @override
  String get activityName => 'Activity name';

  @override
  String get activityNameError => 'Enter an activity name.';

  @override
  String get activityTime => 'Start time (HH:mm)';

  @override
  String get activityTimeError => 'Enter a time between 00:00 and 23:59.';

  @override
  String get activityDuration => 'Duration in minutes';

  @override
  String get activityDurationError =>
      'Enter a positive whole number of minutes.';

  @override
  String get activityArea => 'Life area';

  @override
  String get activityAreaError => 'Choose a life area.';

  @override
  String get activitySaving => 'Saving…';

  @override
  String get activitySaveError => 'Could not save the activity. Try again.';

  @override
  String get activityLoadingDate => 'Loading date…';

  @override
  String get activityDateError => 'Could not load the date.';

  @override
  String get habitAnalysisPhysical => 'Physical';

  @override
  String get habitAnalysisSocial => 'Social';

  @override
  String get habitAnalysisFinancial => 'Financial';

  @override
  String get habitAnalysisEducational => 'Educational';

  @override
  String get habitAnalysisSpiritual => 'Spiritual';

  @override
  String get habitAnalysisOther => 'Other time';

  @override
  String habitAnalysisMinutes(String value) {
    return '$value min';
  }

  @override
  String habitAnalysisLessThan(String duration) {
    return 'Less than $duration';
  }

  @override
  String habitAnalysisValueLabel(String area, String duration) {
    return '$area, $duration';
  }

  @override
  String get fajrAlarmTitle => 'Fajr alarm';

  @override
  String get fajrAlarmEnable => 'Wake-up alarm';

  @override
  String get fajrAlarmLoading => 'Loading the wake-up alarm…';

  @override
  String get fajrAlarmLoadError => 'Could not load the wake-up alarm.';

  @override
  String get fajrAlarmSaving => 'Saving wake-up alarm…';

  @override
  String get fajrAlarmSaveError => 'Could not save the wake-up alarm.';

  @override
  String get fajrAlarmUnconfirmed =>
      'Saved alarm not confirmed. Reload to continue.';

  @override
  String get fajrAlarmReload => 'Reload the wake-up alarm';

  @override
  String get fajrAlarmRetrySave => 'Retry saving the wake-up alarm';

  @override
  String get fajrAlarmNext => 'Next alarm';

  @override
  String get fajrAlarmOffset => 'Time after Fajr';

  @override
  String get fajrAlarmOffsetAtFajr => 'At Fajr';

  @override
  String fajrAlarmOffsetMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes after Fajr',
      one: '1 minute after Fajr',
    );
    return '$_temp0';
  }

  @override
  String fajrAlarmTodayWindow(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Today\'s window: up to $minutes minutes after Fajr.',
      one: 'Today\'s window: up to 1 minute after Fajr.',
      zero: 'Today\'s window: Fajr only.',
    );
    return '$_temp0';
  }

  @override
  String get fajrAlarmNoneForOffset => 'No upcoming alarm for this offset.';

  @override
  String get fajrAlarmUnsupported =>
      'Wake-up alarm is not supported on this device.';

  @override
  String get fajrAlarmNotificationsBlocked =>
      'Notifications are not allowed, so the wake-up alarm cannot be scheduled.';

  @override
  String get fajrAlarmExactAlarmsBlocked =>
      'Exact alarms are not allowed, so the wake-up alarm cannot be scheduled.';

  @override
  String get plannerRepeat => 'Repeat';

  @override
  String get plannerRepeatOnce => 'Does not repeat';

  @override
  String get plannerRepeatDaily => 'Daily';

  @override
  String get plannerRepeatWeekdays => 'Weekdays (Mon–Fri)';

  @override
  String get plannerRepeatWeekly => 'Weekly';

  @override
  String plannerRepeatWeeklyOn(String weekday) {
    return 'Weekly on $weekday';
  }

  @override
  String get plannerRepeatLoading => 'Loading repeat…';

  @override
  String get plannerRepeatLoadError => 'Could not load the repeat rule.';

  @override
  String get plannerEditRecurringTitle => 'Edit recurring activity';

  @override
  String get plannerEditRecurringExplain =>
      'Choose what to change. Earlier occurrences stay as they were.';

  @override
  String get plannerEditOccurrenceOnly => 'This occurrence only';

  @override
  String get plannerEditOccurrenceAndFuture => 'This and future occurrences';

  @override
  String get plannerRepeatMonthly => 'Monthly';

  @override
  String get plannerRepeatCustom => 'Custom weekdays';

  @override
  String get plannerCustomDaysError => 'Choose at least one weekday.';

  @override
  String get plannerPreviewTitle => 'Schedule preview';

  @override
  String get plannerPreviewLoading => 'Loading preview…';

  @override
  String get plannerPreviewError => 'Could not load the preview.';

  @override
  String get plannerPreviewIncomplete =>
      'Complete the activity to see its preview.';

  @override
  String get plannerPreviewChooseDate =>
      'Choose the activity date when saving to see the preview.';

  @override
  String plannerPreviewNext(String date) {
    return 'Next occurrence: $date';
  }

  @override
  String plannerPreviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count occurrences this month',
      one: '1 occurrence this month',
      zero: 'No occurrences this month',
    );
    return '$_temp0';
  }

  @override
  String plannerPreviewDuration(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes each',
      one: '1 minute each',
    );
    return '$_temp0';
  }

  @override
  String get tabQibla => 'Qibla';

  @override
  String get close => 'Close';

  @override
  String qiblaCity(String city) {
    return 'Qibla for $city';
  }

  @override
  String get qiblaLoading => 'Finding the qibla direction…';

  @override
  String get qiblaLoadError => 'Could not load the qibla direction.';

  @override
  String get qiblaBearingLabel => 'Qibla bearing';

  @override
  String qiblaDegrees(String degrees) {
    return '$degrees°';
  }

  @override
  String get qiblaCompassLabel => 'Qibla compass';

  @override
  String get qiblaAligned => 'You are facing the qibla.';

  @override
  String qiblaTurnClockwise(String degrees) {
    return 'Turn $degrees° clockwise';
  }

  @override
  String qiblaTurnCounterclockwise(String degrees) {
    return 'Turn $degrees° counterclockwise';
  }

  @override
  String get qiblaCalibrationHint =>
      'Calibrate the compass: move the phone in a figure-eight motion.';

  @override
  String get qiblaHeadingUnavailable =>
      'Compass unavailable. The numeric bearing still shows the qibla direction.';

  @override
  String get qiblaLocationUnavailable =>
      'Choose a city to calculate the qibla direction.';

  @override
  String get qiblaInfoTitle => 'Qibla tips';

  @override
  String get qiblaTipFlat => 'Hold the phone flat, screen up.';

  @override
  String get qiblaTipLocation =>
      'Refresh the confirmed city if you are travelling.';

  @override
  String get qiblaTipInterference =>
      'Move away from metal and electronics to avoid magnetic interference.';

  @override
  String get readingJournalTitle => 'Reading journal';

  @override
  String get readingEmptyTitle => 'Start a reading journal';

  @override
  String get readingEmptyBody => 'Add a book to keep track of your reading.';

  @override
  String get readingAddBook => 'Add book';

  @override
  String get readingBookTitle => 'Book title';

  @override
  String get readingTotalPages => 'Total pages';

  @override
  String get readingCategory => 'Category';

  @override
  String get readingCategoryIslamic => 'Islamic';

  @override
  String get readingCategoryGeneral => 'General';

  @override
  String get readingCategoryFiction => 'Fiction';

  @override
  String get readingTitleRequired => 'Enter a book title';

  @override
  String get readingPagesInvalid => 'Enter a positive number of pages';

  @override
  String readingPagesValue(int pages) {
    return 'Pages: $pages';
  }

  @override
  String get readingLoadError => 'Could not load the reading journal.';

  @override
  String get readingSaveFailed => 'Could not save the book.';

  @override
  String readingPageOfTotal(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String readingProgressPercent(int percent) {
    return '$percent%';
  }

  @override
  String readingProgressSpoken(int current, int total, int percent) {
    return 'Page $current of $total, $percent% complete.';
  }

  @override
  String get readingCompleted => 'Completed';

  @override
  String readingAdvancePages(int pages) {
    return '+$pages';
  }

  @override
  String get readingCorrectPage => 'Current page';

  @override
  String get readingCorrectSave => 'Save page';

  @override
  String readingCorrectionInvalid(int total) {
    return 'Enter a page from 0 to $total';
  }

  @override
  String get readingProgressLoadError => 'Could not load the book.';

  @override
  String get readingProgressSaveFailed => 'Could not save your progress.';

  @override
  String get homeNextPrayerLoading => 'Loading prayer times…';
}
