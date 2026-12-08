import 'package:drift/drift.dart';

import 'app_database.steps.dart';

part 'app_database.g.dart';

@DataClassName('ZikrSessionRecord')
class ZikrSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get sequenceId => text()();
  TextColumn get sequenceJson => text()();
  IntColumn get startedAtUtcMs => integer()();
  IntColumn get endedAtUtcMs => integer().nullable()();
}

@TableIndex(name: 'zikr_taps_session', columns: {#sessionId})
@TableIndex(name: 'zikr_taps_day', columns: {#day})
class ZikrTaps extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sessionId => integer().references(ZikrSessions, #id)();
  IntColumn get atUtcMs => integer()();
  TextColumn get day => text()();
  TextColumn get source => text()();
}

class CustomSequences extends Table {
  TextColumn get id => text()();
  TextColumn get json => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The journal payload is sealed before it reaches SQLite.
class PrayerJournalVaults extends Table {
  IntColumn get id => integer().check(const CustomExpression<bool>('id = 1'))();
  BlobColumn get payload => blob()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('PlannerActivityRecord')
@TableIndex(name: 'planner_activities_date', columns: {#localDateMs})
@TableIndex(name: 'planner_activities_completion', columns: {#completedStartUs})
class PlannerActivities extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get categoryKey => text()();
  IntColumn get durationUs => integer()();
  IntColumn get localDateMs => integer()();
  IntColumn get startMinute => integer().nullable()();
  TextColumn get prayer => text().nullable()();
  IntColumn get offsetUs => integer().nullable()();
  IntColumn get completedStartUs => integer().nullable()();
}

@DataClassName('PlannerSeriesRecord')
class PlannerSeries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get scheduleJson => text()();
}

@DataClassName('ReadingBookRecord')
class ReadingBooks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  IntColumn get totalPages =>
      integer().check(const CustomExpression<bool>('total_pages > 0'))();
  TextColumn get categoryKey => text()();
  IntColumn get currentPage => integer()
      .withDefault(const Constant(0))
      .check(
        const CustomExpression<bool>('current_page BETWEEN 0 AND total_pages'),
      )();
}

@DriftDatabase(
  tables: [
    ZikrSessions,
    ZikrTaps,
    CustomSequences,
    PrayerJournalVaults,
    PlannerActivities,
    PlannerSeries,
    ReadingBooks,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: stepByStep(
      from1To2: (migrator, schema) =>
          migrator.createTable(schema.prayerJournalVaults),
      from2To3: (migrator, schema) async {
        await migrator.createTable(schema.plannerActivities);
        await migrator.createIndex(schema.plannerActivitiesDate);
        await migrator.createIndex(schema.plannerActivitiesCompletion);
      },
      from3To4: (migrator, schema) =>
          migrator.createTable(schema.plannerSeries),
      from4To5: (migrator, schema) => migrator.createTable(schema.readingBooks),
    ),
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
