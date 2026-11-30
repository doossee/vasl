import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/data/repositories/zikr_repository.dart';
import 'package:vasl/domain/models/zikr.dart';

const contractSequence = ZikrSequence(
  id: 'custom',
  name: {'*': 'Subhanallah'},
  stages: [
    ZikrStage(
      phrase: ZikrPhrase(
        id: 'custom',
        translit: {'*': 'Subhanallah'},
        meaning: {},
        reviewed: true,
      ),
      target: 100,
    ),
  ],
);

void zikrRepositoryContract(ZikrRepository Function() repository) {
  final day = DateTime(2026, 11, 24, 12);
  const today = '2026-11-24';

  group('Requirement: The count never resets by itself', () {
    test('seven taps belong to the open session', () async {
      final repo = repository();
      final round = await repo.startSession(contractSequence, day);
      for (var count = 0; count < 7; count++) {
        await repo.addTap(round.id, day, ZikrSource.screen);
      }

      final active = (await repo.openSession())!;
      expect(active.id, round.id);
      expect(active.sequence, contractSequence);
      expect(active.total, 7);
      expect(await repo.session(round.id), active);
    });

    test('opening a round with its first tap saves both at once', () async {
      final repo = repository();
      final round = await repo.startSessionWithTap(
        contractSequence,
        day.toUtc(),
        ZikrSource.ring,
      );

      expect(round.total, 1);
      expect(round.sequence, contractSequence);
      expect(await repo.openSession(), round);
      expect(await repo.dayTotals(today, today), {today: 1});
    });

    test('the newest open session is returned', () async {
      final repo = repository();
      final first = await repo.startSession(contractSequence, day);
      final second = await repo.startSession(contractSequence, day);

      expect((await repo.openSession())?.id, second.id);
      await repo.endSession(second.id, day);
      expect((await repo.openSession())?.id, first.id);
    });
  });

  group('Requirement: Touches belong to their day', () {
    test('undo across midnight changes only the second day', () async {
      final repo = repository();
      final beforeMidnight = DateTime(2026, 11, 24, 23, 59, 58);
      final afterMidnight = DateTime(2026, 11, 25, 0, 0, 1);
      final round = await repo.startSession(contractSequence, beforeMidnight);

      await repo.addTap(round.id, beforeMidnight.toUtc(), ZikrSource.screen);
      await repo.addTap(round.id, afterMidnight.toUtc(), ZikrSource.ring);
      expect(await repo.dayTotals(today, '2026-11-25'), {
        today: 1,
        '2026-11-25': 1,
      });

      expect(await repo.undoLastTap(round.id), isTrue);
      expect(await repo.dayTotals(today, '2026-11-25'), {today: 1});
      expect((await repo.session(round.id)).total, 1);
    });

    test('daily totals include only nonempty days inside the range', () async {
      final repo = repository();
      final round = await repo.startSession(contractSequence, day);
      await repo.addTap(round.id, DateTime(2026, 11, 23), ZikrSource.screen);
      await repo.addTap(round.id, DateTime(2026, 11, 26), ZikrSource.ring);
      await repo.addTap(round.id, DateTime(2026, 11, 28), ZikrSource.screen);

      expect(await repo.dayTotals(today, '2026-11-27'), {'2026-11-26': 1});
      expect(await repo.dayTotals(today, today), isEmpty);
    });

    test('a watched day emits its initial total, taps and undo', () async {
      final repo = repository();
      final round = await repo.startSession(contractSequence, day);
      final updates = StreamIterator(repo.watchDayTotal(today));
      addTearDown(updates.cancel);

      expect(await updates.moveNext(), isTrue);
      expect(updates.current, 0);

      final afterTap = updates.moveNext();
      await repo.addTap(round.id, day, ZikrSource.screen);
      expect(await afterTap, isTrue);
      expect(updates.current, 1);

      final afterUndo = updates.moveNext();
      await repo.undoLastTap(round.id);
      expect(await afterUndo, isTrue);
      expect(updates.current, 0);
    });
  });

  group('Requirement: Undo the last touch', () {
    test('undo at zero leaves the open session unchanged', () async {
      final repo = repository();
      final round = await repo.startSession(contractSequence, day);
      expect(await repo.undoLastTap(round.id), isFalse);
      expect(await repo.openSession(), round);
    });

    test('undo after completion at 100 reopens the session at 99', () async {
      final repo = repository();
      final round = await repo.startSession(contractSequence, day);
      for (var count = 0; count < 100; count++) {
        await repo.addTap(round.id, day, ZikrSource.screen);
      }

      await repo.endSession(round.id, day);
      expect(await repo.openSession(), isNull);
      expect(
        (await repo.session(round.id)).endedAt?.isAtSameMomentAs(day),
        isTrue,
      );

      expect(await repo.undoLastTap(round.id), isTrue);
      final active = (await repo.openSession())!;
      expect(active.id, round.id);
      expect(active.endedAt, isNull);
      expect(active.total, 99);
      expect(await repo.dayTotals(today, today), {today: 99});
    });

    test('ending an empty session deletes it', () async {
      final repo = repository();
      final round = await repo.startSession(contractSequence, day);
      await repo.endSession(round.id, day);
      expect(await repo.openSession(), isNull);
      await expectLater(repo.session(round.id), throwsStateError);
    });
  });

  group('Requirement: Deleting a custom zikr', () {
    test(
      'editing and deleting a custom zikr keeps its saved round and taps',
      () async {
        final repo = repository();
        await repo.saveCustom(contractSequence);
        expect(await repo.customSequences(), [contractSequence]);

        final round = await repo.startSession(contractSequence, day);
        for (var count = 0; count < 40; count++) {
          await repo.addTap(round.id, day, ZikrSource.screen);
        }
        const edited = ZikrSequence(
          id: 'custom',
          name: {'*': 'Edited'},
          stages: [
            ZikrStage(
              phrase: ZikrPhrase(
                id: 'custom',
                translit: {'*': 'Edited'},
                meaning: {},
                reviewed: true,
              ),
              target: 1,
            ),
          ],
        );
        await repo.saveCustom(edited);
        expect(await repo.customSequences(), [edited]);
        await repo.deleteCustom(edited.id);

        expect(await repo.customSequences(), isEmpty);
        final active = (await repo.openSession())!;
        expect(active.id, round.id);
        expect(active.sequence, contractSequence);
        expect(active.total, 40);
        expect(await repo.dayTotals(today, today), {today: 40});
      },
    );
  });
}
