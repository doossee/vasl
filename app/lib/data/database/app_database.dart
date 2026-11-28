import 'package:drift/drift.dart';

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

@DriftDatabase(tables: [ZikrSessions, ZikrTaps, CustomSequences])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
