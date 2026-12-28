import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_uz.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
    Locale('uz'),
    Locale.fromSubtags(languageCode: 'uz', scriptCode: 'Cyrl'),
  ];

  /// The wordmark; always lowercase.
  ///
  /// In en, this message translates to:
  /// **'vasl'**
  String get appName;

  /// Label of the Home tab.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// Label of the Zikr tab.
  ///
  /// In en, this message translates to:
  /// **'Zikr'**
  String get tabZikr;

  /// Label of the Settings tab and title of the Settings screen.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// Caption under today's zikr total on Home.
  ///
  /// In en, this message translates to:
  /// **'zikr today'**
  String get zikrToday;

  /// Ring status line on Home while no ring is connected.
  ///
  /// In en, this message translates to:
  /// **'ring not connected'**
  String get ringNotConnected;

  /// Under the counter: the target of the current stage.
  ///
  /// In en, this message translates to:
  /// **'of {n}'**
  String ofTarget(int n);

  /// Total of all touches in the round or the history range.
  ///
  /// In en, this message translates to:
  /// **'total {n}'**
  String totalCount(int n);

  /// Where the count comes from: touching the screen.
  ///
  /// In en, this message translates to:
  /// **'screen'**
  String get sourceScreen;

  /// Picker entry and form title for the person's own zikr.
  ///
  /// In en, this message translates to:
  /// **'Custom zikr'**
  String get customZikr;

  /// Label of the phrase field in the custom zikr form.
  ///
  /// In en, this message translates to:
  /// **'Phrase'**
  String get phrase;

  /// Optional label of the Arabic name field in the custom zikr form.
  ///
  /// In en, this message translates to:
  /// **'Arabic name'**
  String get arabicName;

  /// Label of the target field in the custom zikr form.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get target;

  /// Field error: the phrase is empty.
  ///
  /// In en, this message translates to:
  /// **'Enter a phrase'**
  String get phraseRequired;

  /// Field error: the target is not a number from 1 to 99999.
  ///
  /// In en, this message translates to:
  /// **'A number from 1 to 99999'**
  String get targetRange;

  /// Button that saves a custom zikr.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Title of the History screen.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// History range: one day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get day;

  /// History range: the week from Monday.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get week;

  /// History range: the calendar month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// Shown when a touch could not be written to storage.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the count. Check free space.'**
  String get saveFailed;

  /// Settings section: the color theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// Theme option: follow the phone.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// Theme option: light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// Theme option: dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Settings section: the interface language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Language option: follow the phone's language.
  ///
  /// In en, this message translates to:
  /// **'Phone language'**
  String get languageSystem;

  /// Button that removes the last counted touch.
  ///
  /// In en, this message translates to:
  /// **'−1'**
  String get undo;

  /// Screen reader label of the counter.
  ///
  /// In en, this message translates to:
  /// **'{count} of {target}'**
  String countOfTarget(int count, int target);

  /// Confirmation title before deleting a custom zikr.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String deleteCustomTitle(String name);

  /// Confirms deleting a custom zikr.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// Closes a dialog without changes.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Header of the ready-made zikrs in the list.
  ///
  /// In en, this message translates to:
  /// **'Ready-made zikrs'**
  String get readyZikrs;

  /// Header of the person's own zikrs in the list.
  ///
  /// In en, this message translates to:
  /// **'My zikrs'**
  String get myZikrs;

  /// Shown on the count screen when the sequence is complete.
  ///
  /// In en, this message translates to:
  /// **'Zikr complete'**
  String get zikrDone;

  /// Timing control for one prayer reminder.
  ///
  /// In en, this message translates to:
  /// **'Timing: {timing}'**
  String prayerReminderTiming(String timing);

  /// Accessible label for the timing control of one prayer reminder.
  ///
  /// In en, this message translates to:
  /// **'{prayer} reminder timing'**
  String prayerReminderTimingFor(String prayer);

  /// No description provided for @prayerReminderTimingOnTime.
  ///
  /// In en, this message translates to:
  /// **'On time'**
  String get prayerReminderTimingOnTime;

  /// Reminder lead time before a prayer.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, one{1 minute before} other{{minutes} minutes before}}'**
  String prayerReminderTimingMinutesBefore(int minutes);

  /// No description provided for @prayerRemindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer reminders'**
  String get prayerRemindersTitle;

  /// No description provided for @prayerReminderFajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get prayerReminderFajr;

  /// No description provided for @prayerReminderDhuhr.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get prayerReminderDhuhr;

  /// No description provided for @prayerReminderAsr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get prayerReminderAsr;

  /// No description provided for @prayerReminderMaghrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get prayerReminderMaghrib;

  /// No description provided for @prayerReminderIsha.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get prayerReminderIsha;

  /// No description provided for @prayerReminderPreferences.
  ///
  /// In en, this message translates to:
  /// **'Reminder modes'**
  String get prayerReminderPreferences;

  /// No description provided for @prayerReminderModeOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get prayerReminderModeOff;

  /// No description provided for @prayerReminderModeVibration.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get prayerReminderModeVibration;

  /// No description provided for @prayerReminderModeShortAdhan.
  ///
  /// In en, this message translates to:
  /// **'Short adhan'**
  String get prayerReminderModeShortAdhan;

  /// No description provided for @prayerReminderModeFullAdhan.
  ///
  /// In en, this message translates to:
  /// **'Full adhan'**
  String get prayerReminderModeFullAdhan;

  /// No description provided for @prayerReminderModeUnconfirmed.
  ///
  /// In en, this message translates to:
  /// **'Saved mode not confirmed'**
  String get prayerReminderModeUnconfirmed;

  /// No description provided for @prayerReminderDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery status'**
  String get prayerReminderDelivery;

  /// No description provided for @prayerReminderNoTimetable.
  ///
  /// In en, this message translates to:
  /// **'Prayer times are not available yet.'**
  String get prayerReminderNoTimetable;

  /// No description provided for @prayerReminderUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Reminder delivery is not supported on this device.'**
  String get prayerReminderUnsupported;

  /// No description provided for @prayerReminderDeliveryDisabled.
  ///
  /// In en, this message translates to:
  /// **'Reminder delivery is disabled.'**
  String get prayerReminderDeliveryDisabled;

  /// No description provided for @prayerReminderNotificationsAllowed.
  ///
  /// In en, this message translates to:
  /// **'Notifications allowed'**
  String get prayerReminderNotificationsAllowed;

  /// No description provided for @prayerReminderNotificationsDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications not allowed'**
  String get prayerReminderNotificationsDenied;

  /// No description provided for @prayerReminderExactAlarmsAllowed.
  ///
  /// In en, this message translates to:
  /// **'Exact alarms allowed'**
  String get prayerReminderExactAlarmsAllowed;

  /// No description provided for @prayerReminderExactAlarmsDenied.
  ///
  /// In en, this message translates to:
  /// **'Exact alarms not allowed'**
  String get prayerReminderExactAlarmsDenied;

  /// No description provided for @prayerReminderBatteryRestricted.
  ///
  /// In en, this message translates to:
  /// **'Battery restrictions active'**
  String get prayerReminderBatteryRestricted;

  /// No description provided for @prayerReminderBatteryUnrestricted.
  ///
  /// In en, this message translates to:
  /// **'No battery restrictions'**
  String get prayerReminderBatteryUnrestricted;

  /// No description provided for @prayerReminderOpenNotificationSettings.
  ///
  /// In en, this message translates to:
  /// **'Open notification settings'**
  String get prayerReminderOpenNotificationSettings;

  /// No description provided for @prayerReminderOpenExactAlarmSettings.
  ///
  /// In en, this message translates to:
  /// **'Open exact alarm settings'**
  String get prayerReminderOpenExactAlarmSettings;

  /// No description provided for @prayerReminderOpenBatterySettings.
  ///
  /// In en, this message translates to:
  /// **'Open battery settings'**
  String get prayerReminderOpenBatterySettings;

  /// No description provided for @prayerReminderCheckingDelivery.
  ///
  /// In en, this message translates to:
  /// **'Checking reminder delivery…'**
  String get prayerReminderCheckingDelivery;

  /// No description provided for @prayerReminderLoadingPreferences.
  ///
  /// In en, this message translates to:
  /// **'Loading reminder preferences…'**
  String get prayerReminderLoadingPreferences;

  /// No description provided for @prayerReminderSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving reminder…'**
  String get prayerReminderSaving;

  /// No description provided for @prayerReminderOpeningSettings.
  ///
  /// In en, this message translates to:
  /// **'Opening device settings…'**
  String get prayerReminderOpeningSettings;

  /// No description provided for @prayerReminderPreferencesError.
  ///
  /// In en, this message translates to:
  /// **'Could not load reminder preferences.'**
  String get prayerReminderPreferencesError;

  /// No description provided for @prayerReminderStatusError.
  ///
  /// In en, this message translates to:
  /// **'Could not check reminder delivery.'**
  String get prayerReminderStatusError;

  /// No description provided for @prayerReminderSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the reminder.'**
  String get prayerReminderSaveError;

  /// Accessible label for retrying a reminder save for a specific prayer.
  ///
  /// In en, this message translates to:
  /// **'Retry saving the {prayer} reminder'**
  String prayerReminderRetrySave(String prayer);

  /// No description provided for @prayerReminderSettingsError.
  ///
  /// In en, this message translates to:
  /// **'Could not open device settings.'**
  String get prayerReminderSettingsError;

  /// No description provided for @prayerTrendsTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer trends'**
  String get prayerTrendsTitle;

  /// No description provided for @prayerTrendsExemptNote.
  ///
  /// In en, this message translates to:
  /// **'Exempt days are not counted.'**
  String get prayerTrendsExemptNote;

  /// No description provided for @prayerTrendNoTrackedDays.
  ///
  /// In en, this message translates to:
  /// **'No tracked days'**
  String get prayerTrendNoTrackedDays;

  /// No description provided for @prayerTrendFastingBalance.
  ///
  /// In en, this message translates to:
  /// **'Fasting balance'**
  String get prayerTrendFastingBalance;

  /// No description provided for @prayerWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'Seven-day overview'**
  String get prayerWeekTitle;

  /// Screen reader label of the day streak in the seven-day prayer overview.
  ///
  /// In en, this message translates to:
  /// **'Day streak: {days}'**
  String prayerWeekStreak(String days);

  /// No description provided for @prayerWeekLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading the seven-day overview…'**
  String get prayerWeekLoading;

  /// No description provided for @prayerWeekLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the seven-day overview.'**
  String get prayerWeekLoadError;

  /// Screen reader value of one day in the seven-day prayer overview.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {total} completed, {missed} missed, {unrecorded} not recorded, {future} not yet due'**
  String prayerWeekDayDetail(
    int completed,
    int total,
    int missed,
    int unrecorded,
    int future,
  );

  /// No description provided for @fastingTitle.
  ///
  /// In en, this message translates to:
  /// **'Fasting ledger'**
  String get fastingTitle;

  /// Outstanding missed fasts in the fasting ledger.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No fasts to make up} one{1 fast to make up} other{{count} fasts to make up}}'**
  String fastingBalance(int count);

  /// No description provided for @fastingEmpty.
  ///
  /// In en, this message translates to:
  /// **'No missed fasts recorded.'**
  String get fastingEmpty;

  /// No description provided for @fastingAddMissed.
  ///
  /// In en, this message translates to:
  /// **'Add missed fast'**
  String get fastingAddMissed;

  /// Selected missed-fast date in the add dialog.
  ///
  /// In en, this message translates to:
  /// **'Missed date: {date}'**
  String fastingMissedDate(String date);

  /// Selected make-up date in the make-up dialog.
  ///
  /// In en, this message translates to:
  /// **'Make-up date: {date}'**
  String fastingMakeUpDate(String date);

  /// No description provided for @fastingReason.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get fastingReason;

  /// A completed make-up entry in the fasting ledger.
  ///
  /// In en, this message translates to:
  /// **'Made up on {date}'**
  String fastingMadeUpOn(String date);

  /// No description provided for @fastingOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Not made up yet'**
  String get fastingOutstanding;

  /// No description provided for @fastingRecordMakeUp.
  ///
  /// In en, this message translates to:
  /// **'Record make-up'**
  String get fastingRecordMakeUp;

  /// No description provided for @fastingUndoMakeUp.
  ///
  /// In en, this message translates to:
  /// **'Undo make-up'**
  String get fastingUndoMakeUp;

  /// No description provided for @fastingLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading the fasting ledger.'**
  String get fastingLoading;

  /// No description provided for @fastingLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the fasting ledger.'**
  String get fastingLoadError;

  /// No description provided for @fastingSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving the fasting record.'**
  String get fastingSaving;

  /// No description provided for @fastingSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the fasting record.'**
  String get fastingSaveError;

  /// No description provided for @prayerJournalPause.
  ///
  /// In en, this message translates to:
  /// **'Pause tracking'**
  String get prayerJournalPause;

  /// Banner shown in the prayer journal while tracking is paused.
  ///
  /// In en, this message translates to:
  /// **'Paused since {date}'**
  String prayerJournalPausedSince(String date);

  /// No description provided for @prayerJournalResume.
  ///
  /// In en, this message translates to:
  /// **'Resume tracking'**
  String get prayerJournalResume;

  /// No description provided for @prayerJournalResumeToday.
  ///
  /// In en, this message translates to:
  /// **'Resume from today'**
  String get prayerJournalResumeToday;

  /// No description provided for @prayerJournalResumeTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Resume from tomorrow'**
  String get prayerJournalResumeTomorrow;

  /// No description provided for @prayerJournalPauseSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving the pause.'**
  String get prayerJournalPauseSaving;

  /// No description provided for @prayerJournalPauseError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the pause.'**
  String get prayerJournalPauseError;

  /// No description provided for @prayerJournalTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer journal'**
  String get prayerJournalTitle;

  /// No description provided for @prayerJournalPreviousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get prayerJournalPreviousDay;

  /// No description provided for @prayerJournalNextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get prayerJournalNextDay;

  /// No description provided for @prayerJournalLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading prayer journal…'**
  String get prayerJournalLoading;

  /// No description provided for @prayerJournalLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the prayer journal.'**
  String get prayerJournalLoadError;

  /// No description provided for @prayerJournalMarkOnTime.
  ///
  /// In en, this message translates to:
  /// **'On time'**
  String get prayerJournalMarkOnTime;

  /// No description provided for @prayerJournalMarkLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get prayerJournalMarkLate;

  /// No description provided for @prayerJournalMarkMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get prayerJournalMarkMissed;

  /// No description provided for @prayerJournalStatusUnrecorded.
  ///
  /// In en, this message translates to:
  /// **'Not recorded'**
  String get prayerJournalStatusUnrecorded;

  /// No description provided for @prayerJournalStatusFuture.
  ///
  /// In en, this message translates to:
  /// **'Not yet due'**
  String get prayerJournalStatusFuture;

  /// No description provided for @prayerJournalStatusExempt.
  ///
  /// In en, this message translates to:
  /// **'Exempt'**
  String get prayerJournalStatusExempt;

  /// No description provided for @prayerJournalPaused.
  ///
  /// In en, this message translates to:
  /// **'Prayer tracking is paused for this day.'**
  String get prayerJournalPaused;

  /// No description provided for @prayerJournalSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving prayer status…'**
  String get prayerJournalSaving;

  /// No description provided for @prayerJournalSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the prayer status.'**
  String get prayerJournalSaveError;

  /// Accessible label for retrying a prayer status save for a specific prayer.
  ///
  /// In en, this message translates to:
  /// **'Retry saving the {prayer} status'**
  String prayerJournalRetrySave(String prayer);

  /// No description provided for @prayerCityTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer city'**
  String get prayerCityTitle;

  /// No description provided for @prayerCityChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose a city'**
  String get prayerCityChoose;

  /// No description provided for @prayerCitySearch.
  ///
  /// In en, this message translates to:
  /// **'Search cities'**
  String get prayerCitySearch;

  /// No description provided for @prayerCityUseLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get prayerCityUseLocation;

  /// No description provided for @prayerCityLocationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location access is off. You can search by city.'**
  String get prayerCityLocationDenied;

  /// No description provided for @prayerCityLocationBlocked.
  ///
  /// In en, this message translates to:
  /// **'Allow location in system settings or search by city.'**
  String get prayerCityLocationBlocked;

  /// No description provided for @prayerCityLocationDisabled.
  ///
  /// In en, this message translates to:
  /// **'Turn on device location or search by city.'**
  String get prayerCityLocationDisabled;

  /// No description provided for @prayerCityLocationAvailable.
  ///
  /// In en, this message translates to:
  /// **'Location is available.'**
  String get prayerCityLocationAvailable;

  /// No description provided for @prayerCityLocationError.
  ///
  /// In en, this message translates to:
  /// **'Could not check location. You can search by city.'**
  String get prayerCityLocationError;

  /// No description provided for @prayerCityNoResults.
  ///
  /// In en, this message translates to:
  /// **'No cities found.'**
  String get prayerCityNoResults;

  /// No description provided for @prayerCitySearchError.
  ///
  /// In en, this message translates to:
  /// **'Could not search for cities.'**
  String get prayerCitySearchError;

  /// No description provided for @prayerCityLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the prayer city.'**
  String get prayerCityLoadError;

  /// No description provided for @prayerCitySaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the prayer city.'**
  String get prayerCitySaveError;

  /// No description provided for @prayerCitySuggestion.
  ///
  /// In en, this message translates to:
  /// **'Use {city} for prayer times?'**
  String prayerCitySuggestion(String city);

  /// No description provided for @prayerCityCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current city: {city}'**
  String prayerCityCurrent(String city);

  /// No description provided for @prayerCityConfirm.
  ///
  /// In en, this message translates to:
  /// **'Use this city'**
  String get prayerCityConfirm;

  /// No description provided for @tabPrayer.
  ///
  /// In en, this message translates to:
  /// **'Prayer'**
  String get tabPrayer;

  /// No description provided for @prayerSunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get prayerSunrise;

  /// No description provided for @prayerNext.
  ///
  /// In en, this message translates to:
  /// **'Next prayer'**
  String get prayerNext;

  /// No description provided for @prayerToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get prayerToday;

  /// No description provided for @prayerPreviousDate.
  ///
  /// In en, this message translates to:
  /// **'Previous date'**
  String get prayerPreviousDate;

  /// No description provided for @prayerNextDate.
  ///
  /// In en, this message translates to:
  /// **'Next date'**
  String get prayerNextDate;

  /// No description provided for @prayerTimetableNoCity.
  ///
  /// In en, this message translates to:
  /// **'Choose a city to see prayer times.'**
  String get prayerTimetableNoCity;

  /// No description provided for @prayerTimetableLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the prayer timetable.'**
  String get prayerTimetableLoadError;

  /// No description provided for @prayerTimetableRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get prayerTimetableRetry;

  /// No description provided for @prayerTimetableUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get prayerTimetableUnavailable;

  /// No description provided for @prayerHijriUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Hijri date unavailable'**
  String get prayerHijriUnavailable;

  /// No description provided for @prayerHijriDate.
  ///
  /// In en, this message translates to:
  /// **'Hijri {day}/{month}/{year}'**
  String prayerHijriDate(String day, String month, String year);

  /// No description provided for @prayerHijriCorrection.
  ///
  /// In en, this message translates to:
  /// **'Hijri correction'**
  String get prayerHijriCorrection;

  /// No description provided for @prayerHijriMinus.
  ///
  /// In en, this message translates to:
  /// **'−1 day'**
  String get prayerHijriMinus;

  /// No description provided for @prayerHijriZero.
  ///
  /// In en, this message translates to:
  /// **'0 days'**
  String get prayerHijriZero;

  /// No description provided for @prayerHijriPlus.
  ///
  /// In en, this message translates to:
  /// **'+1 day'**
  String get prayerHijriPlus;

  /// No description provided for @prayerHijriSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not finish updating the Hijri correction.'**
  String get prayerHijriSaveError;

  /// No description provided for @prayerCountdownSpoken.
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, one{1 hour} other{{hours} hours}}, {minutes, plural, one{1 minute} other{{minutes} minutes}}, {seconds, plural, one{1 second} other{{seconds} seconds}} remaining'**
  String prayerCountdownSpoken(int hours, int minutes, int seconds);

  /// No description provided for @prayerAdditionalTimesTitle.
  ///
  /// In en, this message translates to:
  /// **'Additional worship times'**
  String get prayerAdditionalTimesTitle;

  /// No description provided for @prayerAdditionalDuha.
  ///
  /// In en, this message translates to:
  /// **'Approximate Duha start'**
  String get prayerAdditionalDuha;

  /// No description provided for @prayerAdditionalMiddleOfNight.
  ///
  /// In en, this message translates to:
  /// **'Middle of the night'**
  String get prayerAdditionalMiddleOfNight;

  /// No description provided for @prayerAdditionalLastThird.
  ///
  /// In en, this message translates to:
  /// **'Start of the last third'**
  String get prayerAdditionalLastThird;

  /// A time and its localized date when a night event occurs after midnight.
  ///
  /// In en, this message translates to:
  /// **'{time} · {date}'**
  String prayerAdditionalTimeOnDate(String time, String date);

  /// No description provided for @prayerCalculationSettings.
  ///
  /// In en, this message translates to:
  /// **'Calculation settings'**
  String get prayerCalculationSettings;

  /// No description provided for @prayerCalculationMethod.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get prayerCalculationMethod;

  /// No description provided for @prayerCalculationLocal.
  ///
  /// In en, this message translates to:
  /// **'Local default'**
  String get prayerCalculationLocal;

  /// No description provided for @prayerCalculationMwl.
  ///
  /// In en, this message translates to:
  /// **'Muslim World League'**
  String get prayerCalculationMwl;

  /// No description provided for @prayerCalculationKarachi.
  ///
  /// In en, this message translates to:
  /// **'Karachi'**
  String get prayerCalculationKarachi;

  /// No description provided for @prayerCalculationCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get prayerCalculationCustom;

  /// No description provided for @prayerCalculationAsrRule.
  ///
  /// In en, this message translates to:
  /// **'Asr rule'**
  String get prayerCalculationAsrRule;

  /// No description provided for @prayerCalculationHanafi.
  ///
  /// In en, this message translates to:
  /// **'Hanafi'**
  String get prayerCalculationHanafi;

  /// No description provided for @prayerCalculationStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get prayerCalculationStandard;

  /// No description provided for @prayerCalculationHighLatitude.
  ///
  /// In en, this message translates to:
  /// **'High-latitude rule'**
  String get prayerCalculationHighLatitude;

  /// No description provided for @prayerCalculationRuleDefault.
  ///
  /// In en, this message translates to:
  /// **'Use method default'**
  String get prayerCalculationRuleDefault;

  /// No description provided for @prayerCalculationSeventh.
  ///
  /// In en, this message translates to:
  /// **'One seventh of the night'**
  String get prayerCalculationSeventh;

  /// No description provided for @prayerCalculationAngleRule.
  ///
  /// In en, this message translates to:
  /// **'Twilight angle'**
  String get prayerCalculationAngleRule;

  /// No description provided for @prayerCalculationAngles.
  ///
  /// In en, this message translates to:
  /// **'Twilight angles'**
  String get prayerCalculationAngles;

  /// No description provided for @prayerCalculationFajrAngle.
  ///
  /// In en, this message translates to:
  /// **'Fajr angle'**
  String get prayerCalculationFajrAngle;

  /// No description provided for @prayerCalculationIshaAngle.
  ///
  /// In en, this message translates to:
  /// **'Isha angle'**
  String get prayerCalculationIshaAngle;

  /// No description provided for @prayerCalculationAngleDefault.
  ///
  /// In en, this message translates to:
  /// **'Method default'**
  String get prayerCalculationAngleDefault;

  /// No description provided for @prayerCalculationDegrees.
  ///
  /// In en, this message translates to:
  /// **'°'**
  String get prayerCalculationDegrees;

  /// No description provided for @prayerCalculationOffsets.
  ///
  /// In en, this message translates to:
  /// **'Time offsets'**
  String get prayerCalculationOffsets;

  /// No description provided for @prayerCalculationMinutes.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get prayerCalculationMinutes;

  /// No description provided for @prayerCalculationInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the highlighted values.'**
  String get prayerCalculationInvalid;

  /// Validation message for a Fajr or Isha angle outside the supported range.
  ///
  /// In en, this message translates to:
  /// **'Enter an angle from {minimum}° to {maximum}°.'**
  String prayerCalculationAngleError(int minimum, int maximum);

  /// Validation message for an invalid signed whole-minute timetable offset.
  ///
  /// In en, this message translates to:
  /// **'Enter whole minutes from {minimum} to {maximum}.'**
  String prayerCalculationOffsetError(String minimum, String maximum);

  /// No description provided for @prayerCalculationSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not finish updating the calculation settings.'**
  String get prayerCalculationSaveError;

  /// No description provided for @habitConsistencyLongestStreak.
  ///
  /// In en, this message translates to:
  /// **'Longest streak'**
  String get habitConsistencyLongestStreak;

  /// No description provided for @habitConsistencyStreakDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} day} other{{count} days}}'**
  String habitConsistencyStreakDays(int count);

  /// No description provided for @habitConsistencyCompletion.
  ///
  /// In en, this message translates to:
  /// **'Completion'**
  String get habitConsistencyCompletion;

  /// No description provided for @habitConsistencyNoScheduledDays.
  ///
  /// In en, this message translates to:
  /// **'No scheduled days'**
  String get habitConsistencyNoScheduledDays;

  /// No description provided for @habitConsistencyActiveHabits.
  ///
  /// In en, this message translates to:
  /// **'Active habits'**
  String get habitConsistencyActiveHabits;

  /// No description provided for @habitConsistencyMetricLabel.
  ///
  /// In en, this message translates to:
  /// **'{label}, {value}'**
  String habitConsistencyMetricLabel(String label, String value);

  /// No description provided for @habitCalendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get habitCalendarTitle;

  /// No description provided for @plannerTimelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Day planner'**
  String get plannerTimelineTitle;

  /// No description provided for @plannerBrowseDates.
  ///
  /// In en, this message translates to:
  /// **'Browse planner dates'**
  String get plannerBrowseDates;

  /// No description provided for @plannerPreviousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get plannerPreviousMonth;

  /// No description provided for @plannerNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get plannerNextMonth;

  /// No description provided for @plannerMonthName.
  ///
  /// In en, this message translates to:
  /// **'{month, select, m1{January} m2{February} m3{March} m4{April} m5{May} m6{June} m7{July} m8{August} m9{September} m10{October} m11{November} other{December}}'**
  String plannerMonthName(String month);

  /// No description provided for @plannerWeekdayName.
  ///
  /// In en, this message translates to:
  /// **'{weekday, select, d1{Monday} d2{Tuesday} d3{Wednesday} d4{Thursday} d5{Friday} d6{Saturday} other{Sunday}}'**
  String plannerWeekdayName(String weekday);

  /// No description provided for @plannerMonthHeading.
  ///
  /// In en, this message translates to:
  /// **'{month} {year}'**
  String plannerMonthHeading(Object month, Object year);

  /// No description provided for @plannerFullDate.
  ///
  /// In en, this message translates to:
  /// **'{weekday}, {month} {day}, {year}'**
  String plannerFullDate(Object day, Object month, Object weekday, Object year);

  /// No description provided for @plannerChooseCivilDate.
  ///
  /// In en, this message translates to:
  /// **'Choose the activity date'**
  String get plannerChooseCivilDate;

  /// No description provided for @plannerStartOutsideDay.
  ///
  /// In en, this message translates to:
  /// **'Choose a start within this planner day.'**
  String get plannerStartOutsideDay;

  /// No description provided for @plannerTimelineLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading the planner…'**
  String get plannerTimelineLoading;

  /// No description provided for @plannerTimelineError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the planner.'**
  String get plannerTimelineError;

  /// No description provided for @plannerTimelineUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Prayer times for this planner day are unavailable.'**
  String get plannerTimelineUnavailable;

  /// No description provided for @plannerTimelineEmpty.
  ///
  /// In en, this message translates to:
  /// **'No activities planned for this day.'**
  String get plannerTimelineEmpty;

  /// No description provided for @plannerTimelineCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current interval'**
  String get plannerTimelineCurrent;

  /// No description provided for @plannerTimelineUnresolved.
  ///
  /// In en, this message translates to:
  /// **'Activities without a start time'**
  String get plannerTimelineUnresolved;

  /// No description provided for @plannerTimelineOtherArea.
  ///
  /// In en, this message translates to:
  /// **'Other life area'**
  String get plannerTimelineOtherArea;

  /// No description provided for @plannerQuickAdd.
  ///
  /// In en, this message translates to:
  /// **'Add activity: {prayer}'**
  String plannerQuickAdd(String prayer);

  /// No description provided for @plannerQuickDetails.
  ///
  /// In en, this message translates to:
  /// **'Set activity details'**
  String get plannerQuickDetails;

  /// No description provided for @plannerEditActivity.
  ///
  /// In en, this message translates to:
  /// **'Edit activity'**
  String get plannerEditActivity;

  /// No description provided for @plannerFixedTime.
  ///
  /// In en, this message translates to:
  /// **'Fixed time'**
  String get plannerFixedTime;

  /// No description provided for @plannerPrayerRelative.
  ///
  /// In en, this message translates to:
  /// **'Relative to prayer'**
  String get plannerPrayerRelative;

  /// No description provided for @plannerPrayerRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a prayer.'**
  String get plannerPrayerRequired;

  /// No description provided for @plannerPrayerOffset.
  ///
  /// In en, this message translates to:
  /// **'Minutes from prayer (− before, + after)'**
  String get plannerPrayerOffset;

  /// No description provided for @plannerOffsetError.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number of minutes.'**
  String get plannerOffsetError;

  /// No description provided for @plannerPrayerOffsetValue.
  ///
  /// In en, this message translates to:
  /// **'{prayer}: offset {minutes} min'**
  String plannerPrayerOffsetValue(String prayer, int minutes);

  /// No description provided for @plannerActivityDetails.
  ///
  /// In en, this message translates to:
  /// **'Activity details'**
  String get plannerActivityDetails;

  /// No description provided for @plannerActivityLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the activity.'**
  String get plannerActivityLoadError;

  /// No description provided for @plannerActivityMissing.
  ///
  /// In en, this message translates to:
  /// **'This activity is no longer available.'**
  String get plannerActivityMissing;

  /// No description provided for @plannerActivityNoStart.
  ///
  /// In en, this message translates to:
  /// **'Start time unavailable'**
  String get plannerActivityNoStart;

  /// No description provided for @plannerActivityCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get plannerActivityCompleted;

  /// No description provided for @plannerActivityPending.
  ///
  /// In en, this message translates to:
  /// **'Not completed'**
  String get plannerActivityPending;

  /// No description provided for @plannerActivityActionError.
  ///
  /// In en, this message translates to:
  /// **'Could not change the activity. Try again.'**
  String get plannerActivityActionError;

  /// No description provided for @plannerReopenActivity.
  ///
  /// In en, this message translates to:
  /// **'Reopen activity'**
  String get plannerReopenActivity;

  /// No description provided for @plannerCompleteActivity.
  ///
  /// In en, this message translates to:
  /// **'Mark complete'**
  String get plannerCompleteActivity;

  /// No description provided for @plannerRemoveActivity.
  ///
  /// In en, this message translates to:
  /// **'Remove activity'**
  String get plannerRemoveActivity;

  /// No description provided for @plannerRemoveConfirmation.
  ///
  /// In en, this message translates to:
  /// **'This removes the activity from your planner.'**
  String get plannerRemoveConfirmation;

  /// No description provided for @habitCalendarGridDays.
  ///
  /// In en, this message translates to:
  /// **'Last {days} closed days'**
  String habitCalendarGridDays(int days);

  /// No description provided for @habitCalendarStreakDays.
  ///
  /// In en, this message translates to:
  /// **'{days}-day streak period'**
  String habitCalendarStreakDays(int days);

  /// No description provided for @habitCalendarDateRange.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String habitCalendarDateRange(String start, String end);

  /// No description provided for @habitCalendarCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get habitCalendarCompleted;

  /// No description provided for @habitCalendarMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get habitCalendarMissed;

  /// No description provided for @habitCalendarUnscheduled.
  ///
  /// In en, this message translates to:
  /// **'Unscheduled'**
  String get habitCalendarUnscheduled;

  /// No description provided for @habitCalendarLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading habits…'**
  String get habitCalendarLoading;

  /// No description provided for @habitCalendarEmpty.
  ///
  /// In en, this message translates to:
  /// **'No habit history yet.'**
  String get habitCalendarEmpty;

  /// No description provided for @habitCalendarError.
  ///
  /// In en, this message translates to:
  /// **'Could not load habits.'**
  String get habitCalendarError;

  /// No description provided for @habitCalendarRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get habitCalendarRetry;

  /// No description provided for @habitCalendarDayLabel.
  ///
  /// In en, this message translates to:
  /// **'{habit}, {date}, {state}'**
  String habitCalendarDayLabel(String habit, String date, String state);

  /// No description provided for @habitAnalysisTitle.
  ///
  /// In en, this message translates to:
  /// **'Analysis'**
  String get habitAnalysisTitle;

  /// No description provided for @habitAnalysisDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String habitAnalysisDays(int days);

  /// No description provided for @habitAnalysisCurrentPeriod.
  ///
  /// In en, this message translates to:
  /// **'Current period'**
  String get habitAnalysisCurrentPeriod;

  /// No description provided for @habitAnalysisPreviousPeriod.
  ///
  /// In en, this message translates to:
  /// **'Previous period'**
  String get habitAnalysisPreviousPeriod;

  /// No description provided for @habitAnalysisCompletedCount.
  ///
  /// In en, this message translates to:
  /// **'Completed activities: {count}'**
  String habitAnalysisCompletedCount(String count);

  /// No description provided for @habitAnalysisTotalDuration.
  ///
  /// In en, this message translates to:
  /// **'Total duration: {duration}'**
  String habitAnalysisTotalDuration(String duration);

  /// No description provided for @habitAnalysisDailyAverage.
  ///
  /// In en, this message translates to:
  /// **'Daily average: {duration}'**
  String habitAnalysisDailyAverage(String duration);

  /// No description provided for @habitAnalysisNoPrevious.
  ///
  /// In en, this message translates to:
  /// **'No records in the previous period.'**
  String get habitAnalysisNoPrevious;

  /// No description provided for @habitAnalysisCurrentValue.
  ///
  /// In en, this message translates to:
  /// **'Current: {duration}'**
  String habitAnalysisCurrentValue(String duration);

  /// No description provided for @habitAnalysisPreviousValue.
  ///
  /// In en, this message translates to:
  /// **'Previous: {duration}'**
  String habitAnalysisPreviousValue(String duration);

  /// No description provided for @habitAnalysisChangeValue.
  ///
  /// In en, this message translates to:
  /// **'Change: {duration}'**
  String habitAnalysisChangeValue(String duration);

  /// No description provided for @habitAnalysisCompletedTime.
  ///
  /// In en, this message translates to:
  /// **'Completed activity'**
  String get habitAnalysisCompletedTime;

  /// No description provided for @habitAnalysisLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading analysis…'**
  String get habitAnalysisLoading;

  /// No description provided for @habitAnalysisError.
  ///
  /// In en, this message translates to:
  /// **'Could not load analysis.'**
  String get habitAnalysisError;

  /// No description provided for @habitAnalysisEmpty.
  ///
  /// In en, this message translates to:
  /// **'No completed activity in these five areas.'**
  String get habitAnalysisEmpty;

  /// No description provided for @habitCalendarExample.
  ///
  /// In en, this message translates to:
  /// **'Example only: A scheduled habit such as reading can show which days you completed it.'**
  String get habitCalendarExample;

  /// No description provided for @habitAnalysisExample.
  ///
  /// In en, this message translates to:
  /// **'Example only: 14 minutes of reflection would count toward Spiritual time.'**
  String get habitAnalysisExample;

  /// No description provided for @activityAdd.
  ///
  /// In en, this message translates to:
  /// **'Add activity'**
  String get activityAdd;

  /// No description provided for @activityAdded.
  ///
  /// In en, this message translates to:
  /// **'Activity added.'**
  String get activityAdded;

  /// No description provided for @activityName.
  ///
  /// In en, this message translates to:
  /// **'Activity name'**
  String get activityName;

  /// No description provided for @activityNameError.
  ///
  /// In en, this message translates to:
  /// **'Enter an activity name.'**
  String get activityNameError;

  /// No description provided for @activityTime.
  ///
  /// In en, this message translates to:
  /// **'Start time (HH:mm)'**
  String get activityTime;

  /// No description provided for @activityTimeError.
  ///
  /// In en, this message translates to:
  /// **'Enter a time between 00:00 and 23:59.'**
  String get activityTimeError;

  /// No description provided for @activityDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration in minutes'**
  String get activityDuration;

  /// No description provided for @activityDurationError.
  ///
  /// In en, this message translates to:
  /// **'Enter a positive whole number of minutes.'**
  String get activityDurationError;

  /// No description provided for @activityArea.
  ///
  /// In en, this message translates to:
  /// **'Life area'**
  String get activityArea;

  /// No description provided for @activityAreaError.
  ///
  /// In en, this message translates to:
  /// **'Choose a life area.'**
  String get activityAreaError;

  /// No description provided for @activitySaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get activitySaving;

  /// No description provided for @activitySaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the activity. Try again.'**
  String get activitySaveError;

  /// No description provided for @activityLoadingDate.
  ///
  /// In en, this message translates to:
  /// **'Loading date…'**
  String get activityLoadingDate;

  /// No description provided for @activityDateError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the date.'**
  String get activityDateError;

  /// No description provided for @habitAnalysisPhysical.
  ///
  /// In en, this message translates to:
  /// **'Physical'**
  String get habitAnalysisPhysical;

  /// No description provided for @habitAnalysisSocial.
  ///
  /// In en, this message translates to:
  /// **'Social'**
  String get habitAnalysisSocial;

  /// No description provided for @habitAnalysisFinancial.
  ///
  /// In en, this message translates to:
  /// **'Financial'**
  String get habitAnalysisFinancial;

  /// No description provided for @habitAnalysisEducational.
  ///
  /// In en, this message translates to:
  /// **'Educational'**
  String get habitAnalysisEducational;

  /// No description provided for @habitAnalysisSpiritual.
  ///
  /// In en, this message translates to:
  /// **'Spiritual'**
  String get habitAnalysisSpiritual;

  /// No description provided for @habitAnalysisOther.
  ///
  /// In en, this message translates to:
  /// **'Other time'**
  String get habitAnalysisOther;

  /// No description provided for @habitAnalysisMinutes.
  ///
  /// In en, this message translates to:
  /// **'{value} min'**
  String habitAnalysisMinutes(String value);

  /// No description provided for @habitAnalysisLessThan.
  ///
  /// In en, this message translates to:
  /// **'Less than {duration}'**
  String habitAnalysisLessThan(String duration);

  /// No description provided for @habitAnalysisValueLabel.
  ///
  /// In en, this message translates to:
  /// **'{area}, {duration}'**
  String habitAnalysisValueLabel(String area, String duration);

  /// Title of the Fajr wake-up alarm screen and its Prayer entry button.
  ///
  /// In en, this message translates to:
  /// **'Fajr alarm'**
  String get fajrAlarmTitle;

  /// Switch that enables or disables the Fajr wake-up alarm.
  ///
  /// In en, this message translates to:
  /// **'Wake-up alarm'**
  String get fajrAlarmEnable;

  /// Loading state of the Fajr wake-up alarm screen.
  ///
  /// In en, this message translates to:
  /// **'Loading the wake-up alarm…'**
  String get fajrAlarmLoading;

  /// Error shown when the Fajr wake-up alarm state cannot be loaded.
  ///
  /// In en, this message translates to:
  /// **'Could not load the wake-up alarm.'**
  String get fajrAlarmLoadError;

  /// Shown while saving the Fajr wake-up alarm preference.
  ///
  /// In en, this message translates to:
  /// **'Saving wake-up alarm…'**
  String get fajrAlarmSaving;

  /// Error shown when saving the Fajr wake-up alarm fails.
  ///
  /// In en, this message translates to:
  /// **'Could not save the wake-up alarm.'**
  String get fajrAlarmSaveError;

  /// Shown when neither saving nor reading back the Fajr alarm state succeeded.
  ///
  /// In en, this message translates to:
  /// **'Saved alarm not confirmed. Reload to continue.'**
  String get fajrAlarmUnconfirmed;

  /// Accessible label for reloading the Fajr wake-up alarm state.
  ///
  /// In en, this message translates to:
  /// **'Reload the wake-up alarm'**
  String get fajrAlarmReload;

  /// Accessible label for retrying the Fajr wake-up alarm save.
  ///
  /// In en, this message translates to:
  /// **'Retry saving the wake-up alarm'**
  String get fajrAlarmRetrySave;

  /// Heading of the upcoming Fajr wake-up alarm preview.
  ///
  /// In en, this message translates to:
  /// **'Next alarm'**
  String get fajrAlarmNext;

  /// Label of the wake-up alarm offset control.
  ///
  /// In en, this message translates to:
  /// **'Time after Fajr'**
  String get fajrAlarmOffset;

  /// Offset value when the alarm rings at Fajr.
  ///
  /// In en, this message translates to:
  /// **'At Fajr'**
  String get fajrAlarmOffsetAtFajr;

  /// Wake-up alarm offset after Fajr.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, one{1 minute after Fajr} other{{minutes} minutes after Fajr}}'**
  String fajrAlarmOffsetMinutes(int minutes);

  /// Largest wake-up alarm offset allowed by today's Fajr window.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =0{Today\'s window: Fajr only.} one{Today\'s window: up to 1 minute after Fajr.} other{Today\'s window: up to {minutes} minutes after Fajr.}}'**
  String fajrAlarmTodayWindow(int minutes);

  /// Shown when no upcoming date fits the saved wake-up offset.
  ///
  /// In en, this message translates to:
  /// **'No upcoming alarm for this offset.'**
  String get fajrAlarmNoneForOffset;

  /// Shown when the platform cannot schedule the wake-up alarm.
  ///
  /// In en, this message translates to:
  /// **'Wake-up alarm is not supported on this device.'**
  String get fajrAlarmUnsupported;

  /// Shown when notification permission blocks the wake-up alarm.
  ///
  /// In en, this message translates to:
  /// **'Notifications are not allowed, so the wake-up alarm cannot be scheduled.'**
  String get fajrAlarmNotificationsBlocked;

  /// Shown when Android exact alarm access blocks the wake-up alarm.
  ///
  /// In en, this message translates to:
  /// **'Exact alarms are not allowed, so the wake-up alarm cannot be scheduled.'**
  String get fajrAlarmExactAlarmsBlocked;

  /// Heading of the recurrence control in the activity editor.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get plannerRepeat;

  /// Recurrence option for a one-off activity.
  ///
  /// In en, this message translates to:
  /// **'Does not repeat'**
  String get plannerRepeatOnce;

  /// Recurrence option that repeats every day.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get plannerRepeatDaily;

  /// Recurrence option that repeats Monday through Friday.
  ///
  /// In en, this message translates to:
  /// **'Weekdays (Mon–Fri)'**
  String get plannerRepeatWeekdays;

  /// Recurrence option when the anchor weekday is not resolved yet.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get plannerRepeatWeekly;

  /// Recurrence option that repeats on the selected weekday.
  ///
  /// In en, this message translates to:
  /// **'Weekly on {weekday}'**
  String plannerRepeatWeeklyOn(String weekday);

  /// Shown while loading the repeat rule for a recurring edit.
  ///
  /// In en, this message translates to:
  /// **'Loading repeat…'**
  String get plannerRepeatLoading;

  /// Shown when the repeat rule for a recurring edit cannot be loaded.
  ///
  /// In en, this message translates to:
  /// **'Could not load the repeat rule.'**
  String get plannerRepeatLoadError;

  /// Title of the dialog that explains edit scope for a recurring activity.
  ///
  /// In en, this message translates to:
  /// **'Edit recurring activity'**
  String get plannerEditRecurringTitle;

  /// Explanation shown before choosing the scope of a recurring edit.
  ///
  /// In en, this message translates to:
  /// **'Choose what to change. Earlier occurrences stay as they were.'**
  String get plannerEditRecurringExplain;

  /// Edit scope option that changes only the selected occurrence.
  ///
  /// In en, this message translates to:
  /// **'This occurrence only'**
  String get plannerEditOccurrenceOnly;

  /// Edit scope option that changes the selected occurrence and later ones.
  ///
  /// In en, this message translates to:
  /// **'This and future occurrences'**
  String get plannerEditOccurrenceAndFuture;

  /// Recurrence option that repeats on the anchor day each month.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get plannerRepeatMonthly;

  /// Recurrence option that repeats on selected weekdays.
  ///
  /// In en, this message translates to:
  /// **'Custom weekdays'**
  String get plannerRepeatCustom;

  /// Validation message when custom recurrence has no weekday selected.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one weekday.'**
  String get plannerCustomDaysError;

  /// Heading of the recurrence preview in the activity editor.
  ///
  /// In en, this message translates to:
  /// **'Schedule preview'**
  String get plannerPreviewTitle;

  /// Loading state of the recurrence preview.
  ///
  /// In en, this message translates to:
  /// **'Loading preview…'**
  String get plannerPreviewLoading;

  /// Error state of the recurrence preview.
  ///
  /// In en, this message translates to:
  /// **'Could not load the preview.'**
  String get plannerPreviewError;

  /// Placeholder until the activity has enough valid fields for preview.
  ///
  /// In en, this message translates to:
  /// **'Complete the activity to see its preview.'**
  String get plannerPreviewIncomplete;

  /// Shown when two civil dates are possible before the save dialog.
  ///
  /// In en, this message translates to:
  /// **'Choose the activity date when saving to see the preview.'**
  String get plannerPreviewChooseDate;

  /// Next occurrence date in the recurrence preview.
  ///
  /// In en, this message translates to:
  /// **'Next occurrence: {date}'**
  String plannerPreviewNext(String date);

  /// Occurrence count in the current civil month.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No occurrences this month} one{1 occurrence this month} other{{count} occurrences this month}}'**
  String plannerPreviewCount(int count);

  /// Duration of each occurrence in the recurrence preview.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, one{1 minute each} other{{minutes} minutes each}}'**
  String plannerPreviewDuration(int minutes);

  /// Label of the Qibla tab and title of the Qibla screen.
  ///
  /// In en, this message translates to:
  /// **'Qibla'**
  String get tabQibla;

  /// Closes an informational dialog.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// Confirmed city used for the qibla bearing.
  ///
  /// In en, this message translates to:
  /// **'Qibla for {city}'**
  String qiblaCity(String city);

  /// Loading state of the offline qibla screen.
  ///
  /// In en, this message translates to:
  /// **'Finding the qibla direction…'**
  String get qiblaLoading;

  /// Error shown when the qibla guidance cannot be loaded.
  ///
  /// In en, this message translates to:
  /// **'Could not load the qibla direction.'**
  String get qiblaLoadError;

  /// Label of the numeric qibla bearing in degrees from true north.
  ///
  /// In en, this message translates to:
  /// **'Qibla bearing'**
  String get qiblaBearingLabel;

  /// An angle in degrees with the degree symbol.
  ///
  /// In en, this message translates to:
  /// **'{degrees}°'**
  String qiblaDegrees(String degrees);

  /// Screen-reader label of the qibla compass.
  ///
  /// In en, this message translates to:
  /// **'Qibla compass'**
  String get qiblaCompassLabel;

  /// Guidance shown when the phone is within 5 degrees of the qibla.
  ///
  /// In en, this message translates to:
  /// **'You are facing the qibla.'**
  String get qiblaAligned;

  /// Guidance to turn the phone clockwise toward the qibla.
  ///
  /// In en, this message translates to:
  /// **'Turn {degrees}° clockwise'**
  String qiblaTurnClockwise(String degrees);

  /// Guidance to turn the phone counterclockwise toward the qibla.
  ///
  /// In en, this message translates to:
  /// **'Turn {degrees}° counterclockwise'**
  String qiblaTurnCounterclockwise(String degrees);

  /// Guidance shown when the OS marks the compass reading unreliable.
  ///
  /// In en, this message translates to:
  /// **'Calibrate the compass: move the phone in a figure-eight motion.'**
  String get qiblaCalibrationHint;

  /// Guidance shown when the device has no usable compass heading.
  ///
  /// In en, this message translates to:
  /// **'Compass unavailable. The numeric bearing still shows the qibla direction.'**
  String get qiblaHeadingUnavailable;

  /// Guidance shown when there is no confirmed city for the qibla bearing.
  ///
  /// In en, this message translates to:
  /// **'Choose a city to calculate the qibla direction.'**
  String get qiblaLocationUnavailable;

  /// Title of the qibla troubleshooting dialog and its info button tooltip.
  ///
  /// In en, this message translates to:
  /// **'Qibla tips'**
  String get qiblaInfoTitle;

  /// Qibla tip about holding the phone flat.
  ///
  /// In en, this message translates to:
  /// **'Hold the phone flat, screen up.'**
  String get qiblaTipFlat;

  /// Qibla tip about the confirmed city while travelling.
  ///
  /// In en, this message translates to:
  /// **'Refresh the confirmed city if you are travelling.'**
  String get qiblaTipLocation;

  /// Qibla tip about magnetic interference.
  ///
  /// In en, this message translates to:
  /// **'Move away from metal and electronics to avoid magnetic interference.'**
  String get qiblaTipInterference;

  /// No description provided for @readingJournalTitle.
  ///
  /// In en, this message translates to:
  /// **'Reading journal'**
  String get readingJournalTitle;

  /// No description provided for @readingEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Start a reading journal'**
  String get readingEmptyTitle;

  /// No description provided for @readingEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add a book to keep track of your reading.'**
  String get readingEmptyBody;

  /// No description provided for @readingAddBook.
  ///
  /// In en, this message translates to:
  /// **'Add book'**
  String get readingAddBook;

  /// No description provided for @readingBookTitle.
  ///
  /// In en, this message translates to:
  /// **'Book title'**
  String get readingBookTitle;

  /// No description provided for @readingTotalPages.
  ///
  /// In en, this message translates to:
  /// **'Total pages'**
  String get readingTotalPages;

  /// No description provided for @readingCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get readingCategory;

  /// No description provided for @readingCategoryIslamic.
  ///
  /// In en, this message translates to:
  /// **'Islamic'**
  String get readingCategoryIslamic;

  /// No description provided for @readingCategoryGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get readingCategoryGeneral;

  /// No description provided for @readingCategoryFiction.
  ///
  /// In en, this message translates to:
  /// **'Fiction'**
  String get readingCategoryFiction;

  /// No description provided for @readingTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a book title'**
  String get readingTitleRequired;

  /// No description provided for @readingPagesInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a positive number of pages'**
  String get readingPagesInvalid;

  /// Total pages shown under a book in the reading journal.
  ///
  /// In en, this message translates to:
  /// **'Pages: {pages}'**
  String readingPagesValue(int pages);

  /// No description provided for @readingLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the reading journal.'**
  String get readingLoadError;

  /// No description provided for @readingSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the book.'**
  String get readingSaveFailed;

  /// Current page and total pages of a book.
  ///
  /// In en, this message translates to:
  /// **'Page {current} of {total}'**
  String readingPageOfTotal(int current, int total);

  /// Reading completion percentage.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String readingProgressPercent(int percent);

  /// Screen-reader summary of reading progress.
  ///
  /// In en, this message translates to:
  /// **'Page {current} of {total}, {percent}% complete.'**
  String readingProgressSpoken(int current, int total, int percent);

  /// No description provided for @readingCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get readingCompleted;

  /// A reading shortcut that advances by a number of pages.
  ///
  /// In en, this message translates to:
  /// **'+{pages}'**
  String readingAdvancePages(int pages);

  /// No description provided for @readingCorrectPage.
  ///
  /// In en, this message translates to:
  /// **'Current page'**
  String get readingCorrectPage;

  /// No description provided for @readingCorrectSave.
  ///
  /// In en, this message translates to:
  /// **'Save page'**
  String get readingCorrectSave;

  /// Validation message for a manual page correction outside the book.
  ///
  /// In en, this message translates to:
  /// **'Enter a page from 0 to {total}'**
  String readingCorrectionInvalid(int total);

  /// No description provided for @readingProgressLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the book.'**
  String get readingProgressLoadError;

  /// No description provided for @readingProgressSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save your progress.'**
  String get readingProgressSaveFailed;

  /// No description provided for @homeNextPrayerLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading prayer times…'**
  String get homeNextPrayerLoading;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru', 'uz'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'uz':
      {
        switch (locale.scriptCode) {
          case 'Cyrl':
            return AppLocalizationsUzCyrl();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
    case 'uz':
      return AppLocalizationsUz();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
