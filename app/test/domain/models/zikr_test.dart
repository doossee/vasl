import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/domain/models/zikr.dart';
import 'package:vasl/domain/models/zikr_progress.dart';

Map<String, Object?> _roundTrip(Map<String, Object?> json) =>
    jsonDecode(jsonEncode(json)) as Map<String, Object?>;

void main() {
  const phrase = ZikrPhrase(
    id: 'sample',
    arabic: 'سُبْحَانَ اللّٰهِ',
    translit: {'en': 'SubhanAllah', '*': 'Subhanallah'},
    meaning: {'en': 'Glory be to Allah'},
    reviewed: false,
  );
  const stage = ZikrStage(phrase: phrase, target: 33);
  const sequence = ZikrSequence(
    id: 'sample',
    name: {'en': 'Sample', '*': 'Subhanallah'},
    stages: [
      stage,
      stage,
      ZikrStage(phrase: phrase, target: 34),
    ],
  );

  test('zikr value models compare equal after a JSON round trip', () {
    final decodedPhrase = ZikrPhrase.fromJson(_roundTrip(phrase.toJson()));
    final decodedStage = ZikrStage.fromJson(_roundTrip(stage.toJson()));
    final decodedSequence = ZikrSequence.fromJson(
      _roundTrip(sequence.toJson()),
    );
    expect(decodedPhrase, phrase);
    expect(decodedPhrase.hashCode, phrase.hashCode);
    expect(decodedStage, stage);
    expect(decodedStage.hashCode, stage.hashCode);
    expect(decodedSequence, sequence);
    expect(decodedSequence.hashCode, sequence.hashCode);
  });

  test('progress compares equal after a JSON round trip', () {
    const progress = ZikrProgress(
      stageIndex: 2,
      countInStage: 34,
      stageTarget: 34,
      total: 100,
      isComplete: true,
    );
    final decoded = ZikrProgress.fromJson(_roundTrip(progress.toJson()));
    expect(decoded, progress);
    expect(decoded.hashCode, progress.hashCode);
  });

  test('a custom phrase without Arabic retains its wildcard translation', () {
    const custom = ZikrPhrase(
      id: 'custom',
      translit: {'*': 'Субханаллахи ва бихамдихи'},
      meaning: {},
      reviewed: true,
    );
    final decoded = ZikrPhrase.fromJson(_roundTrip(custom.toJson()));
    expect(decoded, custom);
    expect(decoded.arabic, isNull);
    expect(decoded.translitFor('uz_Cyrl'), 'Субханаллахи ва бихамдихи');
  });

  test('localized values use the exact locale before the wildcard', () {
    expect(phrase.translitFor('en'), 'SubhanAllah');
    expect(phrase.translitFor('ru'), 'Subhanallah');
    expect(sequence.nameFor('en'), 'Sample');
    expect(sequence.nameFor('uz'), 'Subhanallah');
  });

  test('sequence exposes the stage targets in order and their sum', () {
    expect(sequence.targets, [33, 33, 34]);
    expect(sequence.sum, 100);
  });
}
