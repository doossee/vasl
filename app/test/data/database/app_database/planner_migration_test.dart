import 'dart:typed_data';

import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/data/database/app_database.dart';

import 'generated/schema.dart';
import 'generated/schema_v2.dart' as v2;
import 'generated/schema_v3.dart' as v3;

void main() {
  test(
    'version 3 adds planner storage and preserves taps and the sealed journal',
    () async {
      final verifier = SchemaVerifier(GeneratedHelper());
      final payload = Uint8List.fromList([12, 34, 56, 78]);
      await verifier.testWithDataIntegrity(
        oldVersion: 2,
        newVersion: 3,
        createOld: v2.DatabaseAtV2.new,
        createNew: v3.DatabaseAtV3.new,
        openTestedDatabase: AppDatabase.new,
        createItems: (batch, database) {
          batch.insert(
            database.prayerJournalVaults,
            v2.PrayerJournalVaultsData(id: 1, payload: payload),
          );
          batch.insert(
            database.zikrSessions,
            const v2.ZikrSessionsData(
              id: 1,
              sequenceId: 'test',
              sequenceJson: '{}',
              startedAtUtcMs: 1796605200000,
            ),
          );
          batch.insert(
            database.zikrTaps,
            const v2.ZikrTapsData(
              id: 1,
              sessionId: 1,
              atUtcMs: 1796605200000,
              day: '2026-12-07',
              source: 'screen',
            ),
          );
        },
        validateItems: (database) async {
          expect(
            (await database.select(database.prayerJournalVaults).getSingle())
                .payload,
            payload,
          );
          expect(
            (await database.select(database.zikrTaps).getSingle()).atUtcMs,
            1796605200000,
          );
          expect(
            await database.select(database.plannerActivities).get(),
            isEmpty,
          );
        },
      );
    },
  );
}
