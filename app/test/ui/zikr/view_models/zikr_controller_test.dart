import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/config/dependencies.dart';
import 'package:vasl/data/repositories/zikr_repository.dart';
import 'package:vasl/domain/models/zikr.dart';
import 'package:vasl/ui/zikr/view_models/zikr_controller.dart';

import '../../../../testing/fakes/fake_clock.dart';
import '../../../../testing/fakes/fake_haptics.dart';
import '../../../../testing/fakes/fake_zikr_repository.dart';

const _phrase = ZikrPhrase(
  id: 'sample',
  translit: {'*': 'Sample'},
  meaning: {},
  reviewed: true,
);
const _afterPrayer = ZikrSequence(
  id: 'after_prayer',
  name: {'*': 'After prayer'},
  stages: [
    ZikrStage(phrase: _phrase, target: 33),
    ZikrStage(phrase: _phrase, target: 33),
    ZikrStage(phrase: _phrase, target: 34),
  ],
);
const _single = ZikrSequence(
  id: 'single',
  name: {'*': 'Single'},
  stages: [ZikrStage(phrase: _phrase, target: 1)],
);

void main() {
  const day = '2026-11-24';
  late FakeClock clock;
  late FakeZikrRepository repository;
  late FakeHaptics haptics;
  late ProviderContainer container;

  ProviderContainer newContainer() => ProviderContainer.test(
    overrides: [
      clockProvider.overrideWithValue(clock.call),
      zikrRepositoryProvider.overrideWithValue(repository),
      hapticsProvider.overrideWithValue(haptics),
    ],
  );

  ZikrController controller() =>
      container.read(zikrControllerProvider.notifier);
  ZikrState state() => container.read(zikrControllerProvider);

  void tapTimes(int total) {
    for (var index = 0; index < total; index++) {
      controller().tap(ZikrSource.screen);
    }
  }

  setUp(() {
    clock = FakeClock(DateTime(2026, 11, 24, 12));
    repository = FakeZikrRepository();
    haptics = FakeHaptics();
    container = newContainer();
  });

  tearDown(() => repository.close());

  test(
    '100 rapid taps are shown immediately, persist and finish the round',
    () async {
      await controller().start(_afterPrayer);
      final first = (await repository.openSession())!;

      tapTimes(100);
      expect(state().progress?.total, 100);
      expect(state().progress?.isComplete, isTrue);
      await controller().idle();

      expect((await repository.session(first.id)).total, 100);
      expect(await repository.openSession(), isNull);
      expect(
        haptics.events.where((event) => event == ZikrTapEvent.counted),
        hasLength(97),
      );
      expect(haptics.events[32], ZikrTapEvent.stageDone);
      expect(haptics.events[65], ZikrTapEvent.stageDone);
      expect(haptics.events[99], ZikrTapEvent.sequenceDone);

      controller().tap(ZikrSource.ring);
      expect(state().progress?.total, 1);
      expect(state().source, ZikrSource.ring);
      await controller().idle();

      final next = (await repository.openSession())!;
      expect(next.id, isNot(first.id));
      expect(next.sequence, _afterPrayer);
      expect(next.total, 1);
      expect(await repository.dayTotals(day, day), {day: 101});
    },
  );

  test(
    'a new controller restores the saved total on the same repository',
    () async {
      await controller().start(_afterPrayer);
      tapTimes(7);
      await controller().idle();

      final reopened = newContainer();
      await reopened.read(zikrControllerProvider.notifier).restore();
      final restored = reopened.read(zikrControllerProvider);
      expect(restored.sequence, _afterPrayer);
      expect(restored.progress?.total, 7);
    },
  );

  test(
    'restoring a fully saved round closes it and leaves the picker state',
    () async {
      final round = await repository.startSession(_single, clock.call());
      await repository.addTap(round.id, clock.call(), ZikrSource.screen);

      await controller().restore();

      expect(state(), const ZikrState());
      expect(await repository.openSession(), isNull);
      expect((await repository.session(round.id)).total, 1);
      expect(await repository.dayTotals(day, day), {day: 1});
    },
  );

  test(
    'restore applies draft visibility and keeps the saved history',
    () async {
      const draft = ZikrSequence(
        id: 'draft',
        name: {'en': 'Draft'},
        stages: [
          ZikrStage(
            target: 33,
            phrase: ZikrPhrase(
              id: 'draft',
              translit: {'en': 'Draft'},
              meaning: {},
              reviewed: false,
            ),
          ),
        ],
      );
      final round = await repository.startSession(draft, clock.now);
      await repository.addTap(round.id, clock.now, ZikrSource.screen);

      await controller().restore();

      if (const bool.fromEnvironment('VASL_SHOW_DRAFTS')) {
        expect(state().sequence, draft);
        expect(state().progress?.total, 1);
        expect((await repository.openSession())?.id, round.id);
      } else {
        expect(state(), const ZikrState());
        expect(await repository.openSession(), isNull);
        expect((await repository.session(round.id)).endedAt, isNotNull);
      }
      expect((await repository.session(round.id)).total, 1);
      expect(await repository.dayTotals(day, day), {day: 1});
    },
  );

  test('failed tap 101 preserves 100 and leaves no empty round', () async {
    addTearDown(repository.close);
    final failing = _FailsRolloverTap();
    repository = failing;
    container = newContainer();

    await controller().start(_afterPrayer);
    tapTimes(100);
    await controller().idle();
    expect(await repository.openSession(), isNull);

    failing.rejectNextTap = true;
    tapTimes(1);
    await controller().idle();
    expect(await repository.openSession(), isNull);
    expect(state().progress?.total, 100);
    expect(state().saveFailed, isTrue);
    expect(await repository.dayTotals(day, day), {day: 100});

    final reopened = newContainer();
    await reopened.read(zikrControllerProvider.notifier).restore();
    expect(reopened.read(zikrControllerProvider), const ZikrState());

    tapTimes(1);
    await controller().idle();
    expect((await repository.openSession())?.total, 1);
    expect(state().saveFailed, isFalse);
    expect(await repository.dayTotals(day, day), {day: 101});
  });

  test('finish waits for queued taps and clears the active round', () async {
    await controller().start(_afterPrayer);
    final round = (await repository.openSession())!;
    tapTimes(3);

    await controller().finish();

    expect(state(), const ZikrState());
    expect(await repository.openSession(), isNull);
    expect((await repository.session(round.id)).total, 3);
    expect(await repository.dayTotals(day, day), {day: 3});
  });

  test('the fifth failed tap rolls back to 4 and the next tap works', () async {
    addTearDown(repository.close);
    repository = _FailsFifthTap();
    container = newContainer();

    await controller().start(_afterPrayer);
    tapTimes(5);
    expect(state().progress?.total, 5);
    await controller().idle();

    expect(state().progress?.total, 4);
    expect(state().saveFailed, isTrue);
    expect((await repository.openSession())?.total, 4);
    expect(haptics.events, hasLength(4));

    tapTimes(1);
    await controller().idle();
    expect(state().progress?.total, 5);
    expect(state().saveFailed, isFalse);
    expect((await repository.openSession())?.total, 5);
  });

  test('a failed write does not drop taps already in the queue', () async {
    addTearDown(repository.close);
    repository = _FailsFifthTap();
    container = newContainer();

    await controller().start(_afterPrayer);
    tapTimes(7);
    await controller().idle();

    expect(state().progress?.total, 6);
    expect(state().saveFailed, isFalse);
    expect((await repository.openSession())?.total, 6);
    expect(haptics.events, hasLength(6));
  });

  test('undo from the second stage returns to 32 of the first stage', () async {
    await controller().start(_afterPrayer);
    tapTimes(33);
    await controller().idle();
    expect(state().progress?.stageIndex, 1);
    expect(state().progress?.countInStage, 0);

    await controller().undo();

    expect(state().progress?.stageIndex, 0);
    expect(state().progress?.countInStage, 32);
    expect((await repository.openSession())?.total, 32);
  });

  test('undo at zero leaves the session and state unchanged', () async {
    await controller().start(_afterPrayer);
    final before = state();
    final round = await repository.openSession();

    await controller().undo();

    expect(state(), before);
    expect(await repository.openSession(), round);
    expect(haptics.events, isEmpty);
  });

  test('undo after completing at 100 reopens the same round at 99', () async {
    await controller().start(_afterPrayer);
    final initial = (await repository.openSession())!;
    tapTimes(100);
    await controller().idle();
    expect(await repository.openSession(), isNull);

    await controller().undo();

    expect(state().progress?.total, 99);
    expect(state().progress?.isComplete, isFalse);
    final reopened = (await repository.openSession())!;
    expect(reopened.id, initial.id);
    expect(reopened.total, 99);
  });

  test(
    'switching sequences closes the earlier round and keeps its taps',
    () async {
      await controller().start(_afterPrayer);
      final previous = (await repository.openSession())!;
      tapTimes(10);

      await controller().start(_single);

      expect(state().sequence, _single);
      expect(state().progress?.total, 0);
      final ended = await repository.session(previous.id);
      expect(ended.total, 10);
      expect(ended.endedAt, isNotNull);
      expect(await repository.dayTotals(day, day), {day: 10});
    },
  );

  test('taps queued across midnight retain their original day', () async {
    clock.now = DateTime(2026, 11, 24, 23, 59, 58);
    await controller().start(_afterPrayer);
    controller().tap(ZikrSource.screen);
    clock.advance(const Duration(seconds: 3));
    controller().tap(ZikrSource.screen);
    await controller().idle();

    expect(await repository.dayTotals(day, '2026-11-25'), {
      day: 1,
      '2026-11-25': 1,
    });
  });

  test(
    'a failure closing a saved round does not insert the last tap twice',
    () async {
      addTearDown(repository.close);
      repository = _FailsFirstEnd();
      container = newContainer();
      await controller().start(_single);

      tapTimes(1);
      await controller().idle();
      expect(state().progress?.total, 1);
      expect(state().saveFailed, isTrue);
      expect(await repository.dayTotals(day, day), {day: 1});

      tapTimes(1);
      await controller().idle();
      expect(state().progress?.total, 1);
      expect(state().saveFailed, isFalse);
      expect(await repository.openSession(), isNull);
      expect(await repository.dayTotals(day, day), {day: 2});
    },
  );
}

class _FailsFifthTap extends FakeZikrRepository {
  var _attempts = 0;

  @override
  Future<void> addTap(int sessionId, DateTime now, ZikrSource source) {
    if (++_attempts == 5) throw StateError('Storage is full.');
    return super.addTap(sessionId, now, source);
  }
}

class _FailsFirstEnd extends FakeZikrRepository {
  var _attempts = 0;

  @override
  Future<void> endSession(int sessionId, DateTime now) {
    if (++_attempts == 1) throw StateError('Storage is full.');
    return super.endSession(sessionId, now);
  }
}

class _FailsRolloverTap extends FakeZikrRepository {
  bool rejectNextTap = false;

  @override
  Future<ZikrSessionRow> startSessionWithTap(
    ZikrSequence sequence,
    DateTime now,
    ZikrSource source,
  ) {
    if (rejectNextTap) {
      rejectNextTap = false;
      throw StateError('Storage is full.');
    }
    return super.startSessionWithTap(sequence, now, source);
  }
}
