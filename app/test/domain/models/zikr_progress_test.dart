import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/domain/models/zikr.dart';
import 'package:vasl/domain/models/zikr_progress.dart';

void main() {
  const targets = [33, 33, 34];

  group('Requirement: Stages of a sequence', () {
    const progress = [
      (total: 0, stage: 0, count: 0, target: 33, complete: false),
      (total: 32, stage: 0, count: 32, target: 33, complete: false),
      (total: 33, stage: 1, count: 0, target: 33, complete: false),
      (total: 66, stage: 2, count: 0, target: 34, complete: false),
      (total: 99, stage: 2, count: 33, target: 34, complete: false),
      (total: 100, stage: 2, count: 34, target: 34, complete: true),
    ];
    for (final example in progress) {
      test('total ${example.total} shows the correct stage and count', () {
        final actual = progressFor(targets, example.total);
        expect(actual.stageIndex, example.stage);
        expect(actual.countInStage, example.count);
        expect(actual.stageTarget, example.target);
        expect(actual.total, example.total);
        expect(actual.isComplete, example.complete);
      });
    }

    test('totals -1 and 101 are outside the sequence', () {
      expect(() => progressFor(targets, -1), throwsRangeError);
      expect(() => progressFor(targets, 101), throwsRangeError);
    });
  });

  group('Requirement: Vibration feedback', () {
    test('stage and sequence boundaries emit distinct tap events', () {
      expect(eventForTap(targets, 32), ZikrTapEvent.counted);
      expect(eventForTap(targets, 33), ZikrTapEvent.stageDone);
      expect(eventForTap(targets, 66), ZikrTapEvent.stageDone);
      expect(eventForTap(targets, 100), ZikrTapEvent.sequenceDone);
    });

    test('a single one-tap stage completes the sequence on its first tap', () {
      expect(eventForTap([1], 1), ZikrTapEvent.sequenceDone);
    });
  });
}
