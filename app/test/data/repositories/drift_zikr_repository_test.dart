import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/data/database/app_database.dart';
import 'package:vasl/data/repositories/zikr_repository_drift.dart';
import 'package:vasl/domain/models/zikr.dart';

import 'zikr_repository_contract.dart';

void main() {
  late Directory temp;
  late File file;
  late AppDatabase database;
  late DriftZikrRepository repository;

  void openDatabase() {
    database = AppDatabase(NativeDatabase(file));
    repository = DriftZikrRepository(database);
  }

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('vasl-zikr-test-');
    file = File.fromUri(temp.uri.resolve('vasl.sqlite'));
    openDatabase();
  });

  tearDown(() async {
    await database.close();
    await temp.delete(recursive: true);
  });

  zikrRepositoryContract(() => repository);

  test(
    'closing and reopening SQLite preserves seven taps and their source',
    () async {
      final now = DateTime(2026, 11, 24, 23, 59, 58);
      final round = await repository.startSession(contractSequence, now);
      for (var count = 0; count < 6; count++) {
        await repository.addTap(round.id, now, ZikrSource.screen);
      }
      await repository.addTap(round.id, now, ZikrSource.ring);

      await database.close();
      openDatabase();

      final active = (await repository.openSession())!;
      expect(active.id, round.id);
      expect(active.sequence, contractSequence);
      expect(active.total, 7);

      final taps = await database.select(database.zikrTaps).get();
      expect(taps.where((tap) => tap.source == 'screen'), hasLength(6));
      final ringTap = taps.singleWhere((tap) => tap.source == 'ring');
      expect(ringTap.atUtcMs, now.millisecondsSinceEpoch);
      expect(ringTap.day, '2026-11-24');
      expect(ringTap.sessionId, round.id);
    },
  );
}
