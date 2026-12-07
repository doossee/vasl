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

@DriftDatabase(
  tables: [ZikrSessions, ZikrTaps, CustomSequences, PrayerJournalVaults],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: stepByStep(
      from1To2: (migrator, schema) =>
          migrator.createTable(schema.prayerJournalVaults),
    ),
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
