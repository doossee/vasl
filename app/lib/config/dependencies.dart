import 'dart:async';

import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vasl/data/database/app_database.dart';
import 'package:vasl/data/repositories/planner_recurrence_repository.dart';
import 'package:vasl/data/repositories/planner_recurrence_repository_drift.dart';
import 'package:vasl/data/repositories/planner_recurrence_repository_local.dart';
import 'package:vasl/data/repositories/planner_repository.dart';
import 'package:vasl/data/repositories/planner_repository_drift.dart';
import 'package:vasl/data/repositories/prayer_city_asset.dart';
import 'package:vasl/data/repositories/prayer_journal_repository.dart';
import 'package:vasl/data/repositories/prayer_journal_repository_drift.dart';
import 'package:vasl/data/repositories/prayer_location_repository.dart';
import 'package:vasl/data/repositories/prayer_location_repository_local.dart';
import 'package:vasl/data/repositories/prayer_repository.dart';
import 'package:vasl/data/repositories/prayer_repository_local.dart';
import 'package:vasl/data/repositories/prayer_timetable_asset.dart';
import 'package:vasl/data/repositories/reading_repository.dart';
import 'package:vasl/data/repositories/reading_repository_drift.dart';
import 'package:vasl/data/repositories/settings_repository.dart';
import 'package:vasl/data/repositories/settings_repository_prefs.dart';
import 'package:vasl/data/repositories/zikr_repository.dart';
import 'package:vasl/data/repositories/zikr_repository_drift.dart';
import 'package:vasl/data/repositories/zikr_repository_memory.dart';
import 'package:vasl/data/services/compass/compass_channel.dart';
import 'package:vasl/data/services/compass/qibla.dart';
import 'package:vasl/data/services/compass/qibla_local.dart';
import 'package:vasl/data/services/habit_analytics.dart';
import 'package:vasl/data/services/habit_analytics_local.dart';
import 'package:vasl/data/services/haptics.dart';
import 'package:vasl/data/services/haptics_vibration.dart';
import 'package:vasl/data/services/location/foreground_location_geolocator.dart';
import 'package:vasl/data/services/notifications/fajr_alarm.dart';
import 'package:vasl/data/services/notifications/fajr_alarm_local.dart';
import 'package:vasl/data/services/notifications/prayer_reminder_channel.dart';
import 'package:vasl/data/services/notifications/prayer_reminders.dart';
import 'package:vasl/data/services/notifications/prayer_reminders_local.dart';
import 'package:vasl/data/services/planner_recurrence_day.dart';
import 'package:vasl/data/services/planner_recurrence_day_local.dart';
import 'package:vasl/data/services/planner_timeline.dart';
import 'package:vasl/data/services/planner_timeline_local.dart';
import 'package:vasl/data/services/prayer_journal_protection.dart';
import 'package:vasl/data/services/widgets/prayer_widget_launch.dart';
import 'package:vasl/data/services/widgets/prayer_widget_launch_channel.dart';
import 'package:vasl/data/services/widgets/prayer_widget_snapshot_channel.dart';
import 'package:vasl/data/services/widgets/prayer_widget_snapshots.dart';
import 'package:vasl/data/services/widgets/prayer_widget_snapshots_local.dart';
import 'package:vasl/domain/catalog/zikr_catalog.dart';
import 'package:vasl/domain/models/calendar.dart';
import 'package:vasl/domain/models/zikr.dart';

import 'prayer_reminder_labels.dart';

/// The browser is only for looking at screens while developing: drift has no
/// database there, and the app is released for Android and iOS.
const _browserDevelopment = kIsWeb && kDebugMode;

final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final sharedPreferencesProvider = Provider<SharedPreferencesAsync>(
  (ref) => SharedPreferencesAsync(),
);

final qiblaProvider = Provider<Qibla>((ref) {
  final loadCity = ref.watch(prayerLocationRepositoryProvider).loadSelectedCity;
  final clock = ref.watch(clockProvider);
  final compass = CompassChannel(
    supported:
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS),
  );
  return LocalQibla(
    loadCity: loadCity,
    watchHeading: (city) => compass.watch(city, clock()),
  );
});
final readingRepositoryProvider = Provider<ReadingRepository>(
  (ref) => DriftReadingRepository(ref.watch(appDatabaseProvider)),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepositoryPrefs(),
);

final prayerLocationRepositoryProvider = Provider<PrayerLocationRepository>(
  (ref) => LocalPrayerLocationRepository(
    loadCatalog: () => loadPrayerCityCatalog(rootBundle),
    preferences: ref.watch(sharedPreferencesProvider),
    location: GeolocatorForegroundLocation(),
    onChanged: () => _refreshPrayerServices(ref),
  ),
);

final habitAnalyticsProvider = Provider<HabitAnalytics>(
  (ref) => LocalHabitAnalytics(
    ref.watch(plannerRepositoryProvider),
    ref.watch(_plannerScheduleStoreProvider),
  ),
);

final _plannerScheduleStoreProvider = Provider<PlannerScheduleStore>(
  (ref) => DriftPlannerScheduleStore(ref.watch(appDatabaseProvider)),
);

final plannerRecurrenceRepositoryProvider =
    Provider<PlannerRecurrenceRepository>(
      (ref) => LocalPlannerRecurrenceRepository(
        ref.watch(_plannerScheduleStoreProvider),
      ),
    );

final plannerRecurrenceDayProvider = Provider<PlannerRecurrenceDay>(
  (ref) => LocalPlannerRecurrenceDay(
    ref.watch(_plannerScheduleStoreProvider),
    ref.watch(plannerTimelineProvider),
  ),
);

final plannerRepositoryProvider = Provider<PlannerRepository>(
  (ref) => DriftPlannerRepository(ref.watch(appDatabaseProvider)),
);

final plannerTimelineProvider = Provider<PlannerTimeline>(
  (ref) => LocalPlannerTimeline(
    ref.watch(plannerRepositoryProvider),
    ref.watch(prayerRepositoryProvider),
    clock: ref.watch(clockProvider),
  ),
);

final prayerJournalRepositoryProvider = Provider<PrayerJournalRepository>((
  ref,
) {
  final protection = PrayerJournalProtection();
  return DriftPrayerJournalRepository(
    ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
    timetable: ref.watch(prayerRepositoryProvider),
    protect: protection.seal,
    unprotect: protection.open,
  );
});

final prayerRepositoryProvider = Provider<PrayerRepository>((ref) {
  late final timetable = rootBundle
      .loadString(regionalPrayerTimetableAsset)
      .then(RegionalPrayerTable.decode);
  return LocalPrayerRepository(
    loadCity: ref.watch(prayerLocationRepositoryProvider).loadSelectedCity,
    clock: ref.watch(clockProvider),
    preferences: ref.watch(sharedPreferencesProvider),
    loadRegionalTable: () => timetable,
    onChanged: () => _refreshPrayerServices(ref),
  );
});

final _prayerSchedulerProvider = Provider<MethodChannelPrayerReminderScheduler>(
  (ref) {
    final settings = ref.watch(settingsRepositoryProvider);
    return MethodChannelPrayerReminderScheduler(
      supported:
          !kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS),
      labels: (prayer) async => prayerReminderLabels(
        prayer,
        storedLocale: (await settings.load()).localeTag,
        deviceLocales: PlatformDispatcher.instance.locales,
      ),
    );
  },
);

final Provider<PrayerReminders> prayerRemindersProvider =
    Provider<PrayerReminders>(
      (ref) => LocalPrayerReminders(
        timetable: ref.watch(prayerRepositoryProvider),
        clock: ref.watch(clockProvider),
        preferences: ref.watch(sharedPreferencesProvider),
        scheduler: ref.watch(_prayerSchedulerProvider),
      ),
    );

final fajrAlarmProvider = Provider<FajrAlarm>(
  (ref) => ref.watch(localFajrAlarmProvider),
);

final localFajrAlarmProvider = Provider<LocalFajrAlarm>((ref) {
  final alarm = LocalFajrAlarm(
    timetable: ref.watch(prayerRepositoryProvider),
    clock: ref.watch(clockProvider),
    preferences: ref.watch(sharedPreferencesProvider),
    scheduler: ref.watch(_prayerSchedulerProvider),
    reportError: (error, stack) => FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'Vasl Fajr alarm',
      ),
    ),
  );
  ref.onDispose(alarm.pause);
  return alarm;
});

final prayerWidgetLaunchesProvider = Provider<PrayerWidgetLaunches>((ref) {
  final launches = PrayerWidgetLaunchChannel(
    supported: !kIsWeb && defaultTargetPlatform == TargetPlatform.android,
  );
  ref.onDispose(launches.dispose);
  return launches;
});

final prayerWidgetSnapshotsProvider = Provider<PrayerWidgetSnapshots>(
  (ref) => ref.watch(localPrayerWidgetSnapshotsProvider),
);

final localPrayerWidgetSnapshotsProvider = Provider<LocalPrayerWidgetSnapshots>(
  (ref) {
    final timetable = ref.watch(prayerRepositoryProvider);
    final channel = PrayerWidgetSnapshotChannel(
      supported: !kIsWeb && defaultTargetPlatform == TargetPlatform.android,
    );
    final snapshots = LocalPrayerWidgetSnapshots(
      clock: ref.watch(clockProvider),
      load: () => loadPrayerWidgetSnapshot(timetable),
      readPayload: channel.read,
      publish: channel.publish,
      reportError: (error, stack) => FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'Vasl prayer widget snapshots',
        ),
      ),
    );
    ref.onDispose(snapshots.pause);
    return snapshots;
  },
);

Future<void> _refreshPrayerServices(Ref ref) async {
  // These services depend on the prayer repositories, so read them from the
  // container without recording a dependency cycle on the calling provider.
  final container = ref.container;
  await Future.wait([
    container.read(prayerRemindersProvider).reconcile(),
    container.read(prayerWidgetSnapshotsProvider).refresh(),
    container.read(fajrAlarmProvider).reconcile(),
  ]);
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase(driftDatabase(name: 'vasl'));
  ref.onDispose(() => unawaited(database.close()));
  return database;
});

final zikrRepositoryProvider = Provider<ZikrRepository>(
  (ref) => _browserDevelopment
      ? MemoryZikrRepository()
      : DriftZikrRepository(ref.watch(appDatabaseProvider)),
);

/// The ready-made zikrs this build offers.
final zikrCatalogProvider = Provider<List<ZikrSequence>>(
  (ref) => visibleCatalog(showDrafts: showDrafts || _browserDevelopment),
);

final hapticsProvider = Provider<ZikrHaptics>(
  (ref) => const VibrationHaptics(),
);

/// The local day, emitted again at every midnight.
final todayProvider = StreamProvider.autoDispose<String>((ref) {
  final clock = ref.watch(clockProvider);
  final days = StreamController<String>();
  Timer? timer;
  void emit() {
    final now = clock().toLocal();
    days.add(dayKey(now));
    final midnight = DateTime(now.year, now.month, now.day + 1);
    timer = Timer(midnight.difference(now), emit);
  }

  emit();
  ref.onDispose(() {
    timer?.cancel();
    unawaited(days.close());
  });
  return days.stream;
});
