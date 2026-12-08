import 'dart:typed_data';

import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/data/database/app_database.dart';

import 'generated/schema.dart';
import 'generated/schema_v3.dart' as v3;
import 'generated/schema_v4.dart' as v4;

void main() {
  test('schema 4 preserves planner, prayer journal and zikr data', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    await verifier.testWithDataIntegrity(
      oldVersion: 3,
      newVersion: 4,
      createOld: v3.DatabaseAtV3.new,
      createNew: v4.DatabaseAtV4.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, old) {
        batch.insert(
          old.plannerActivities,
          const v3.PlannerActivitiesData(
            id: 1,
            title: 'Reading',
            categoryKey: 'learning',
            durationUs: 1200000000,
            localDateMs: 1796688000000,
            startMinute: 540,
          ),
        );
        batch.insert(
          old.prayerJournalVaults,
          v3.PrayerJournalVaultsData(
            id: 1,
            payload: Uint8List.fromList([1, 2]),
          ),
        );
        batch.insert(
          old.zikrSessions,
          const v3.ZikrSessionsData(
            id: 1,
            sequenceId: 'test',
            sequenceJson: '{}',
            startedAtUtcMs: 1796688000000,
          ),
        );
        batch.insert(
          old.zikrTaps,
          const v3.ZikrTapsData(
            id: 1,
            sessionId: 1,
            atUtcMs: 1796688000000,
            day: '2026-12-08',
            source: 'screen',
          ),
        );
      },
      validateItems: (database) async {
        expect(
          (await database.select(database.plannerActivities).getSingle()).title,
          'Reading',
        );
        expect(
          (await database.select(database.prayerJournalVaults).getSingle())
              .payload,
          [1, 2],
        );
        expect(
          (await database.select(database.zikrTaps).getSingle()).day,
          '2026-12-08',
        );
        expect(await database.select(database.plannerSeries).get(), isEmpty);
      },
    );
  });
}
