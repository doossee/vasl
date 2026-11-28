import 'package:collection/collection.dart';

import 'zikr.dart';

class ZikrProgress {
  const ZikrProgress({
    required this.stageIndex,
    required this.countInStage,
    required this.stageTarget,
    required this.total,
    required this.isComplete,
  });

  factory ZikrProgress.fromJson(Map<String, Object?> json) {
    return ZikrProgress(
      stageIndex: json['stageIndex']! as int,
      countInStage: json['countInStage']! as int,
      stageTarget: json['stageTarget']! as int,
      total: json['total']! as int,
      isComplete: json['isComplete']! as bool,
    );
  }

  final int stageIndex;
  final int countInStage;
  final int stageTarget;
  final int total;
  final bool isComplete;

  Map<String, Object?> toJson() => {
    'stageIndex': stageIndex,
    'countInStage': countInStage,
    'stageTarget': stageTarget,
    'total': total,
    'isComplete': isComplete,
  };

  @override
  bool operator ==(Object other) =>
      other is ZikrProgress &&
      other.stageIndex == stageIndex &&
      other.countInStage == countInStage &&
      other.stageTarget == stageTarget &&
      other.total == total &&
      other.isComplete == isComplete;

  @override
  int get hashCode =>
      Object.hash(stageIndex, countInStage, stageTarget, total, isComplete);
}

ZikrProgress progressFor(List<int> targets, int total) {
  if (targets.isEmpty || targets.any((target) => target <= 0)) {
    throw ArgumentError.value(
      targets,
      'targets',
      'Expected positive stage targets.',
    );
  }
  final sum = targets.sum;
  RangeError.checkValueInInterval(total, 0, sum, 'total');

  var stageIndex = 0;
  var countInStage = total;
  while (stageIndex < targets.length - 1 &&
      countInStage >= targets[stageIndex]) {
    countInStage -= targets[stageIndex];
    stageIndex++;
  }
  return ZikrProgress(
    stageIndex: stageIndex,
    countInStage: countInStage,
    stageTarget: targets[stageIndex],
    total: total,
    isComplete: total == sum,
  );
}

ZikrTapEvent eventForTap(List<int> targets, int newTotal) {
  if (newTotal < 1) {
    throw RangeError.value(newTotal, 'newTotal', 'Expected at least one tap.');
  }
  final progress = progressFor(targets, newTotal);
  if (progress.isComplete) return ZikrTapEvent.sequenceDone;
  if (progress.countInStage == 0) return ZikrTapEvent.stageDone;
  return ZikrTapEvent.counted;
}
