import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/data/database/app_database.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;

void main() {
  final verifier = SchemaVerifier(GeneratedHelper());

  test(
    'version 2 adds the journal without losing version 1 zikr data',
    () async {
      const at = 1796605200000;
      await verifier.testWithDataIntegrity(
        oldVersion: 1,
        newVersion: 2,
        createOld: v1.DatabaseAtV1.new,
        createNew: v2.DatabaseAtV2.new,
        openTestedDatabase: AppDatabase.new,
        createItems: (batch, database) {
          batch.insert(
            database.zikrSessions,
            const v1.ZikrSessionsData(
              id: 1,
              sequenceId: 'test',
              sequenceJson: '{}',
              startedAtUtcMs: at,
            ),
          );
          batch.insert(
            database.zikrTaps,
            const v1.ZikrTapsData(
              id: 1,
              sessionId: 1,
              atUtcMs: at,
              day: '2026-12-07',
              source: 'screen',
            ),
          );
          batch.insert(
            database.customSequences,
            const v1.CustomSequencesData(id: 'test', json: '{}'),
          );
        },
        validateItems: (database) async {
          expect(await database.select(database.zikrSessions).get(), [
            const v2.ZikrSessionsData(
              id: 1,
              sequenceId: 'test',
              sequenceJson: '{}',
              startedAtUtcMs: at,
            ),
          ]);
          expect(await database.select(database.zikrTaps).get(), [
            const v2.ZikrTapsData(
              id: 1,
              sessionId: 1,
              atUtcMs: at,
              day: '2026-12-07',
              source: 'screen',
            ),
          ]);
          expect(await database.select(database.customSequences).get(), [
            const v2.CustomSequencesData(id: 'test', json: '{}'),
          ]);
          expect(
            await database.select(database.prayerJournalVaults).get(),
            isEmpty,
          );
        },
      );
    },
  );
}
