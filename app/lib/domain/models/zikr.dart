import 'package:collection/collection.dart';

enum ZikrSource { screen, ring }

enum ZikrTapEvent { counted, stageDone, sequenceDone }

const _localizedEquality = MapEquality<String, String>();
const _stageEquality = ListEquality<ZikrStage>();

class ZikrPhrase {
  const ZikrPhrase({
    required this.id,
    this.arabic,
    required this.translit,
    required this.meaning,
    required this.reviewed,
  });

  factory ZikrPhrase.fromJson(Map<String, Object?> json) {
    return ZikrPhrase(
      id: json['id']! as String,
      arabic: json['arabic'] as String?,
      translit: Map<String, String>.unmodifiable(
        json['translit']! as Map<String, Object?>,
      ),
      meaning: Map<String, String>.unmodifiable(
        json['meaning']! as Map<String, Object?>,
      ),
      reviewed: json['reviewed']! as bool,
    );
  }

  final String id;
  final String? arabic;
  final Map<String, String> translit;
  final Map<String, String> meaning;
  final bool reviewed;

  String translitFor(String localeTag) =>
      translit[localeTag] ?? translit['*'] ?? '';

  Map<String, Object?> toJson() => {
    'id': id,
    'arabic': arabic,
    'translit': translit,
    'meaning': meaning,
    'reviewed': reviewed,
  };

  @override
  bool operator ==(Object other) =>
      other is ZikrPhrase &&
      other.id == id &&
      other.arabic == arabic &&
      _localizedEquality.equals(other.translit, translit) &&
      _localizedEquality.equals(other.meaning, meaning) &&
      other.reviewed == reviewed;

  @override
  int get hashCode => Object.hash(
    id,
    arabic,
    _localizedEquality.hash(translit),
    _localizedEquality.hash(meaning),
    reviewed,
  );
}

class ZikrStage {
  const ZikrStage({required this.phrase, required this.target});

  factory ZikrStage.fromJson(Map<String, Object?> json) {
    return ZikrStage(
      phrase: ZikrPhrase.fromJson(json['phrase']! as Map<String, Object?>),
      target: json['target']! as int,
    );
  }

  final ZikrPhrase phrase;
  final int target;

  Map<String, Object?> toJson() => {
    'phrase': phrase.toJson(),
    'target': target,
  };

  @override
  bool operator ==(Object other) =>
      other is ZikrStage && other.phrase == phrase && other.target == target;

  @override
  int get hashCode => Object.hash(phrase, target);
}

class ZikrSequence {
  const ZikrSequence({
    required this.id,
    required this.name,
    required this.stages,
  });

  factory ZikrSequence.fromJson(Map<String, Object?> json) {
    return ZikrSequence(
      id: json['id']! as String,
      name: Map<String, String>.unmodifiable(
        json['name']! as Map<String, Object?>,
      ),
      stages: List<ZikrStage>.unmodifiable(
        (json['stages']! as List<Object?>).map(
          (stage) => ZikrStage.fromJson(stage! as Map<String, Object?>),
        ),
      ),
    );
  }

  final String id;
  final Map<String, String> name;
  final List<ZikrStage> stages;

  String nameFor(String localeTag) => name[localeTag] ?? name['*'] ?? '';

  List<int> get targets => [for (final stage in stages) stage.target];

  int get sum => stages.fold(0, (sum, stage) => sum + stage.target);

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'stages': [for (final stage in stages) stage.toJson()],
  };

  @override
  bool operator ==(Object other) =>
      other is ZikrSequence &&
      other.id == id &&
      _localizedEquality.equals(other.name, name) &&
      _stageEquality.equals(other.stages, stages);

  @override
  int get hashCode => Object.hash(
    id,
    _localizedEquality.hash(name),
    _stageEquality.hash(stages),
  );
}
