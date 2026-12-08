import 'dart:typed_data';

import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/data/database/app_database.dart';

import 'generated/schema.dart';
import 'generated/schema_v4.dart' as v4;

void main() {
  test(
    'upgrading schema 4 adds reading storage and preserves existing rows',
    () async {
      final verifier = SchemaVerifier(GeneratedHelper());
      final schema = await verifier.schemaAt(4);
      addTearDown(schema.close);
      final old = v4.DatabaseAtV4(schema.newConnection());
      final database = AppDatabase(schema.newConnection());
      addTearDown(database.close);
      const at = 1796688000000;
      await old.batch((batch) {
        batch.insert(
          old.zikrSessions,
          const v4.ZikrSessionsData(
            id: 1,
            sequenceId: 'test',
            sequenceJson: '{}',
            startedAtUtcMs: at,
          ),
        );
        batch.insert(
          old.zikrTaps,
          const v4.ZikrTapsData(
            id: 1,
            sessionId: 1,
            atUtcMs: at,
            day: '2026-12-08',
            source: 'screen',
          ),
        );
        batch.insert(
          old.customSequences,
          const v4.CustomSequencesData(id: 'test', json: '{}'),
        );
        batch.insert(
          old.prayerJournalVaults,
          v4.PrayerJournalVaultsData(
            id: 1,
            payload: Uint8List.fromList([1, 2]),
          ),
        );
        batch.insert(
          old.plannerActivities,
          const v4.PlannerActivitiesData(
            id: 1,
            title: 'Reading',
            categoryKey: 'learning',
            durationUs: 1200000000,
            localDateMs: at,
            startMinute: 540,
          ),
        );
        batch.insert(
          old.plannerSeries,
          const v4.PlannerSeriesData(id: 1, scheduleJson: '{}'),
        );
      });

      await old.close();

      expect(database.schemaVersion, 5);
      await verifier.migrateAndValidate(database, 5);

      expect(
        await database.customSelect('SELECT * FROM reading_books').get(),
        isEmpty,
      );
      expect(
        (await database.select(database.zikrSessions).getSingle()).sequenceId,
        'test',
      );
      expect(
        (await database.select(database.zikrTaps).getSingle()).day,
        '2026-12-08',
      );
      expect(
        (await database.select(database.customSequences).getSingle()).json,
        '{}',
      );
      expect(
        (await database.select(database.prayerJournalVaults).getSingle())
            .payload,
        [1, 2],
      );
      expect(
        (await database.select(database.plannerActivities).getSingle()).title,
        'Reading',
      );
      expect(
        (await database.select(database.plannerSeries).getSingle())
            .scheduleJson,
        '{}',
      );
    },
  );
}
