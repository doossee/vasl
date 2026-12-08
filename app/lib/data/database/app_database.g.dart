// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ZikrSessionsTable extends ZikrSessions
    with TableInfo<$ZikrSessionsTable, ZikrSessionRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ZikrSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sequenceIdMeta = const VerificationMeta(
    'sequenceId',
  );
  @override
  late final GeneratedColumn<String> sequenceId = GeneratedColumn<String>(
    'sequence_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sequenceJsonMeta = const VerificationMeta(
    'sequenceJson',
  );
  @override
  late final GeneratedColumn<String> sequenceJson = GeneratedColumn<String>(
    'sequence_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtUtcMsMeta = const VerificationMeta(
    'startedAtUtcMs',
  );
  @override
  late final GeneratedColumn<int> startedAtUtcMs = GeneratedColumn<int>(
    'started_at_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtUtcMsMeta = const VerificationMeta(
    'endedAtUtcMs',
  );
  @override
  late final GeneratedColumn<int> endedAtUtcMs = GeneratedColumn<int>(
    'ended_at_utc_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sequenceId,
    sequenceJson,
    startedAtUtcMs,
    endedAtUtcMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'zikr_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ZikrSessionRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('sequence_id')) {
      context.handle(
        _sequenceIdMeta,
        sequenceId.isAcceptableOrUnknown(data['sequence_id']!, _sequenceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sequenceIdMeta);
    }
    if (data.containsKey('sequence_json')) {
      context.handle(
        _sequenceJsonMeta,
        sequenceJson.isAcceptableOrUnknown(
          data['sequence_json']!,
          _sequenceJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sequenceJsonMeta);
    }
    if (data.containsKey('started_at_utc_ms')) {
      context.handle(
        _startedAtUtcMsMeta,
        startedAtUtcMs.isAcceptableOrUnknown(
          data['started_at_utc_ms']!,
          _startedAtUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startedAtUtcMsMeta);
    }
    if (data.containsKey('ended_at_utc_ms')) {
      context.handle(
        _endedAtUtcMsMeta,
        endedAtUtcMs.isAcceptableOrUnknown(
          data['ended_at_utc_ms']!,
          _endedAtUtcMsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ZikrSessionRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ZikrSessionRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sequenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sequence_id'],
      )!,
      sequenceJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sequence_json'],
      )!,
      startedAtUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at_utc_ms'],
      )!,
      endedAtUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ended_at_utc_ms'],
      ),
    );
  }

  @override
  $ZikrSessionsTable createAlias(String alias) {
    return $ZikrSessionsTable(attachedDatabase, alias);
  }
}

class ZikrSessionRecord extends DataClass
    implements Insertable<ZikrSessionRecord> {
  final int id;
  final String sequenceId;
  final String sequenceJson;
  final int startedAtUtcMs;
  final int? endedAtUtcMs;
  const ZikrSessionRecord({
    required this.id,
    required this.sequenceId,
    required this.sequenceJson,
    required this.startedAtUtcMs,
    this.endedAtUtcMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['sequence_id'] = Variable<String>(sequenceId);
    map['sequence_json'] = Variable<String>(sequenceJson);
    map['started_at_utc_ms'] = Variable<int>(startedAtUtcMs);
    if (!nullToAbsent || endedAtUtcMs != null) {
      map['ended_at_utc_ms'] = Variable<int>(endedAtUtcMs);
    }
    return map;
  }

  ZikrSessionsCompanion toCompanion(bool nullToAbsent) {
    return ZikrSessionsCompanion(
      id: Value(id),
      sequenceId: Value(sequenceId),
      sequenceJson: Value(sequenceJson),
      startedAtUtcMs: Value(startedAtUtcMs),
      endedAtUtcMs: endedAtUtcMs == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAtUtcMs),
    );
  }

  factory ZikrSessionRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ZikrSessionRecord(
      id: serializer.fromJson<int>(json['id']),
      sequenceId: serializer.fromJson<String>(json['sequenceId']),
      sequenceJson: serializer.fromJson<String>(json['sequenceJson']),
      startedAtUtcMs: serializer.fromJson<int>(json['startedAtUtcMs']),
      endedAtUtcMs: serializer.fromJson<int?>(json['endedAtUtcMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sequenceId': serializer.toJson<String>(sequenceId),
      'sequenceJson': serializer.toJson<String>(sequenceJson),
      'startedAtUtcMs': serializer.toJson<int>(startedAtUtcMs),
      'endedAtUtcMs': serializer.toJson<int?>(endedAtUtcMs),
    };
  }

  ZikrSessionRecord copyWith({
    int? id,
    String? sequenceId,
    String? sequenceJson,
    int? startedAtUtcMs,
    Value<int?> endedAtUtcMs = const Value.absent(),
  }) => ZikrSessionRecord(
    id: id ?? this.id,
    sequenceId: sequenceId ?? this.sequenceId,
    sequenceJson: sequenceJson ?? this.sequenceJson,
    startedAtUtcMs: startedAtUtcMs ?? this.startedAtUtcMs,
    endedAtUtcMs: endedAtUtcMs.present ? endedAtUtcMs.value : this.endedAtUtcMs,
  );
  ZikrSessionRecord copyWithCompanion(ZikrSessionsCompanion data) {
    return ZikrSessionRecord(
      id: data.id.present ? data.id.value : this.id,
      sequenceId: data.sequenceId.present
          ? data.sequenceId.value
          : this.sequenceId,
      sequenceJson: data.sequenceJson.present
          ? data.sequenceJson.value
          : this.sequenceJson,
      startedAtUtcMs: data.startedAtUtcMs.present
          ? data.startedAtUtcMs.value
          : this.startedAtUtcMs,
      endedAtUtcMs: data.endedAtUtcMs.present
          ? data.endedAtUtcMs.value
          : this.endedAtUtcMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ZikrSessionRecord(')
          ..write('id: $id, ')
          ..write('sequenceId: $sequenceId, ')
          ..write('sequenceJson: $sequenceJson, ')
          ..write('startedAtUtcMs: $startedAtUtcMs, ')
          ..write('endedAtUtcMs: $endedAtUtcMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, sequenceId, sequenceJson, startedAtUtcMs, endedAtUtcMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ZikrSessionRecord &&
          other.id == this.id &&
          other.sequenceId == this.sequenceId &&
          other.sequenceJson == this.sequenceJson &&
          other.startedAtUtcMs == this.startedAtUtcMs &&
          other.endedAtUtcMs == this.endedAtUtcMs);
}

class ZikrSessionsCompanion extends UpdateCompanion<ZikrSessionRecord> {
  final Value<int> id;
  final Value<String> sequenceId;
  final Value<String> sequenceJson;
  final Value<int> startedAtUtcMs;
  final Value<int?> endedAtUtcMs;
  const ZikrSessionsCompanion({
    this.id = const Value.absent(),
    this.sequenceId = const Value.absent(),
    this.sequenceJson = const Value.absent(),
    this.startedAtUtcMs = const Value.absent(),
    this.endedAtUtcMs = const Value.absent(),
  });
  ZikrSessionsCompanion.insert({
    this.id = const Value.absent(),
    required String sequenceId,
    required String sequenceJson,
    required int startedAtUtcMs,
    this.endedAtUtcMs = const Value.absent(),
  }) : sequenceId = Value(sequenceId),
       sequenceJson = Value(sequenceJson),
       startedAtUtcMs = Value(startedAtUtcMs);
  static Insertable<ZikrSessionRecord> custom({
    Expression<int>? id,
    Expression<String>? sequenceId,
    Expression<String>? sequenceJson,
    Expression<int>? startedAtUtcMs,
    Expression<int>? endedAtUtcMs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sequenceId != null) 'sequence_id': sequenceId,
      if (sequenceJson != null) 'sequence_json': sequenceJson,
      if (startedAtUtcMs != null) 'started_at_utc_ms': startedAtUtcMs,
      if (endedAtUtcMs != null) 'ended_at_utc_ms': endedAtUtcMs,
    });
  }

  ZikrSessionsCompanion copyWith({
    Value<int>? id,
    Value<String>? sequenceId,
    Value<String>? sequenceJson,
    Value<int>? startedAtUtcMs,
    Value<int?>? endedAtUtcMs,
  }) {
    return ZikrSessionsCompanion(
      id: id ?? this.id,
      sequenceId: sequenceId ?? this.sequenceId,
      sequenceJson: sequenceJson ?? this.sequenceJson,
      startedAtUtcMs: startedAtUtcMs ?? this.startedAtUtcMs,
      endedAtUtcMs: endedAtUtcMs ?? this.endedAtUtcMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sequenceId.present) {
      map['sequence_id'] = Variable<String>(sequenceId.value);
    }
    if (sequenceJson.present) {
      map['sequence_json'] = Variable<String>(sequenceJson.value);
    }
    if (startedAtUtcMs.present) {
      map['started_at_utc_ms'] = Variable<int>(startedAtUtcMs.value);
    }
    if (endedAtUtcMs.present) {
      map['ended_at_utc_ms'] = Variable<int>(endedAtUtcMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ZikrSessionsCompanion(')
          ..write('id: $id, ')
          ..write('sequenceId: $sequenceId, ')
          ..write('sequenceJson: $sequenceJson, ')
          ..write('startedAtUtcMs: $startedAtUtcMs, ')
          ..write('endedAtUtcMs: $endedAtUtcMs')
          ..write(')'))
        .toString();
  }
}

class $ZikrTapsTable extends ZikrTaps with TableInfo<$ZikrTapsTable, ZikrTap> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ZikrTapsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES zikr_sessions (id)',
    ),
  );
  static const VerificationMeta _atUtcMsMeta = const VerificationMeta(
    'atUtcMs',
  );
  @override
  late final GeneratedColumn<int> atUtcMs = GeneratedColumn<int>(
    'at_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, sessionId, atUtcMs, day, source];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'zikr_taps';
  @override
  VerificationContext validateIntegrity(
    Insertable<ZikrTap> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('at_utc_ms')) {
      context.handle(
        _atUtcMsMeta,
        atUtcMs.isAcceptableOrUnknown(data['at_utc_ms']!, _atUtcMsMeta),
      );
    } else if (isInserting) {
      context.missing(_atUtcMsMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ZikrTap map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ZikrTap(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      )!,
      atUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at_utc_ms'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
    );
  }

  @override
  $ZikrTapsTable createAlias(String alias) {
    return $ZikrTapsTable(attachedDatabase, alias);
  }
}

class ZikrTap extends DataClass implements Insertable<ZikrTap> {
  final int id;
  final int sessionId;
  final int atUtcMs;
  final String day;
  final String source;
  const ZikrTap({
    required this.id,
    required this.sessionId,
    required this.atUtcMs,
    required this.day,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_id'] = Variable<int>(sessionId);
    map['at_utc_ms'] = Variable<int>(atUtcMs);
    map['day'] = Variable<String>(day);
    map['source'] = Variable<String>(source);
    return map;
  }

  ZikrTapsCompanion toCompanion(bool nullToAbsent) {
    return ZikrTapsCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      atUtcMs: Value(atUtcMs),
      day: Value(day),
      source: Value(source),
    );
  }

  factory ZikrTap.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ZikrTap(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<int>(json['sessionId']),
      atUtcMs: serializer.fromJson<int>(json['atUtcMs']),
      day: serializer.fromJson<String>(json['day']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<int>(sessionId),
      'atUtcMs': serializer.toJson<int>(atUtcMs),
      'day': serializer.toJson<String>(day),
      'source': serializer.toJson<String>(source),
    };
  }

  ZikrTap copyWith({
    int? id,
    int? sessionId,
    int? atUtcMs,
    String? day,
    String? source,
  }) => ZikrTap(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    atUtcMs: atUtcMs ?? this.atUtcMs,
    day: day ?? this.day,
    source: source ?? this.source,
  );
  ZikrTap copyWithCompanion(ZikrTapsCompanion data) {
    return ZikrTap(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      atUtcMs: data.atUtcMs.present ? data.atUtcMs.value : this.atUtcMs,
      day: data.day.present ? data.day.value : this.day,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ZikrTap(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('atUtcMs: $atUtcMs, ')
          ..write('day: $day, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, sessionId, atUtcMs, day, source);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ZikrTap &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.atUtcMs == this.atUtcMs &&
          other.day == this.day &&
          other.source == this.source);
}

class ZikrTapsCompanion extends UpdateCompanion<ZikrTap> {
  final Value<int> id;
  final Value<int> sessionId;
  final Value<int> atUtcMs;
  final Value<String> day;
  final Value<String> source;
  const ZikrTapsCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.atUtcMs = const Value.absent(),
    this.day = const Value.absent(),
    this.source = const Value.absent(),
  });
  ZikrTapsCompanion.insert({
    this.id = const Value.absent(),
    required int sessionId,
    required int atUtcMs,
    required String day,
    required String source,
  }) : sessionId = Value(sessionId),
       atUtcMs = Value(atUtcMs),
       day = Value(day),
       source = Value(source);
  static Insertable<ZikrTap> custom({
    Expression<int>? id,
    Expression<int>? sessionId,
    Expression<int>? atUtcMs,
    Expression<String>? day,
    Expression<String>? source,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (atUtcMs != null) 'at_utc_ms': atUtcMs,
      if (day != null) 'day': day,
      if (source != null) 'source': source,
    });
  }

  ZikrTapsCompanion copyWith({
    Value<int>? id,
    Value<int>? sessionId,
    Value<int>? atUtcMs,
    Value<String>? day,
    Value<String>? source,
  }) {
    return ZikrTapsCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      atUtcMs: atUtcMs ?? this.atUtcMs,
      day: day ?? this.day,
      source: source ?? this.source,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (atUtcMs.present) {
      map['at_utc_ms'] = Variable<int>(atUtcMs.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ZikrTapsCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('atUtcMs: $atUtcMs, ')
          ..write('day: $day, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }
}

class $CustomSequencesTable extends CustomSequences
    with TableInfo<$CustomSequencesTable, CustomSequence> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomSequencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jsonMeta = const VerificationMeta('json');
  @override
  late final GeneratedColumn<String> json = GeneratedColumn<String>(
    'json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, json];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_sequences';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomSequence> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('json')) {
      context.handle(
        _jsonMeta,
        json.isAcceptableOrUnknown(data['json']!, _jsonMeta),
      );
    } else if (isInserting) {
      context.missing(_jsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomSequence map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomSequence(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      json: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json'],
      )!,
    );
  }

  @override
  $CustomSequencesTable createAlias(String alias) {
    return $CustomSequencesTable(attachedDatabase, alias);
  }
}

class CustomSequence extends DataClass implements Insertable<CustomSequence> {
  final String id;
  final String json;
  const CustomSequence({required this.id, required this.json});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['json'] = Variable<String>(json);
    return map;
  }

  CustomSequencesCompanion toCompanion(bool nullToAbsent) {
    return CustomSequencesCompanion(id: Value(id), json: Value(json));
  }

  factory CustomSequence.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomSequence(
      id: serializer.fromJson<String>(json['id']),
      json: serializer.fromJson<String>(json['json']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'json': serializer.toJson<String>(json),
    };
  }

  CustomSequence copyWith({String? id, String? json}) =>
      CustomSequence(id: id ?? this.id, json: json ?? this.json);
  CustomSequence copyWithCompanion(CustomSequencesCompanion data) {
    return CustomSequence(
      id: data.id.present ? data.id.value : this.id,
      json: data.json.present ? data.json.value : this.json,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomSequence(')
          ..write('id: $id, ')
          ..write('json: $json')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, json);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomSequence &&
          other.id == this.id &&
          other.json == this.json);
}

class CustomSequencesCompanion extends UpdateCompanion<CustomSequence> {
  final Value<String> id;
  final Value<String> json;
  final Value<int> rowid;
  const CustomSequencesCompanion({
    this.id = const Value.absent(),
    this.json = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomSequencesCompanion.insert({
    required String id,
    required String json,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       json = Value(json);
  static Insertable<CustomSequence> custom({
    Expression<String>? id,
    Expression<String>? json,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (json != null) 'json': json,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomSequencesCompanion copyWith({
    Value<String>? id,
    Value<String>? json,
    Value<int>? rowid,
  }) {
    return CustomSequencesCompanion(
      id: id ?? this.id,
      json: json ?? this.json,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (json.present) {
      map['json'] = Variable<String>(json.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomSequencesCompanion(')
          ..write('id: $id, ')
          ..write('json: $json, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PrayerJournalVaultsTable extends PrayerJournalVaults
    with TableInfo<$PrayerJournalVaultsTable, PrayerJournalVault> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PrayerJournalVaultsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    check: () => const CustomExpression<bool>('id = 1'),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<Uint8List> payload = GeneratedColumn<Uint8List>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, payload];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'prayer_journal_vaults';
  @override
  VerificationContext validateIntegrity(
    Insertable<PrayerJournalVault> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PrayerJournalVault map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PrayerJournalVault(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $PrayerJournalVaultsTable createAlias(String alias) {
    return $PrayerJournalVaultsTable(attachedDatabase, alias);
  }
}

class PrayerJournalVault extends DataClass
    implements Insertable<PrayerJournalVault> {
  final int id;
  final Uint8List payload;
  const PrayerJournalVault({required this.id, required this.payload});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['payload'] = Variable<Uint8List>(payload);
    return map;
  }

  PrayerJournalVaultsCompanion toCompanion(bool nullToAbsent) {
    return PrayerJournalVaultsCompanion(id: Value(id), payload: Value(payload));
  }

  factory PrayerJournalVault.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PrayerJournalVault(
      id: serializer.fromJson<int>(json['id']),
      payload: serializer.fromJson<Uint8List>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'payload': serializer.toJson<Uint8List>(payload),
    };
  }

  PrayerJournalVault copyWith({int? id, Uint8List? payload}) =>
      PrayerJournalVault(id: id ?? this.id, payload: payload ?? this.payload);
  PrayerJournalVault copyWithCompanion(PrayerJournalVaultsCompanion data) {
    return PrayerJournalVault(
      id: data.id.present ? data.id.value : this.id,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PrayerJournalVault(')
          ..write('id: $id, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, $driftBlobEquality.hash(payload));
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PrayerJournalVault &&
          other.id == this.id &&
          $driftBlobEquality.equals(other.payload, this.payload));
}

class PrayerJournalVaultsCompanion extends UpdateCompanion<PrayerJournalVault> {
  final Value<int> id;
  final Value<Uint8List> payload;
  const PrayerJournalVaultsCompanion({
    this.id = const Value.absent(),
    this.payload = const Value.absent(),
  });
  PrayerJournalVaultsCompanion.insert({
    this.id = const Value.absent(),
    required Uint8List payload,
  }) : payload = Value(payload);
  static Insertable<PrayerJournalVault> custom({
    Expression<int>? id,
    Expression<Uint8List>? payload,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (payload != null) 'payload': payload,
    });
  }

  PrayerJournalVaultsCompanion copyWith({
    Value<int>? id,
    Value<Uint8List>? payload,
  }) {
    return PrayerJournalVaultsCompanion(
      id: id ?? this.id,
      payload: payload ?? this.payload,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (payload.present) {
      map['payload'] = Variable<Uint8List>(payload.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrayerJournalVaultsCompanion(')
          ..write('id: $id, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }
}

class $PlannerActivitiesTable extends PlannerActivities
    with TableInfo<$PlannerActivitiesTable, PlannerActivityRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlannerActivitiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryKeyMeta = const VerificationMeta(
    'categoryKey',
  );
  @override
  late final GeneratedColumn<String> categoryKey = GeneratedColumn<String>(
    'category_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationUsMeta = const VerificationMeta(
    'durationUs',
  );
  @override
  late final GeneratedColumn<int> durationUs = GeneratedColumn<int>(
    'duration_us',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localDateMsMeta = const VerificationMeta(
    'localDateMs',
  );
  @override
  late final GeneratedColumn<int> localDateMs = GeneratedColumn<int>(
    'local_date_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startMinuteMeta = const VerificationMeta(
    'startMinute',
  );
  @override
  late final GeneratedColumn<int> startMinute = GeneratedColumn<int>(
    'start_minute',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _prayerMeta = const VerificationMeta('prayer');
  @override
  late final GeneratedColumn<String> prayer = GeneratedColumn<String>(
    'prayer',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _offsetUsMeta = const VerificationMeta(
    'offsetUs',
  );
  @override
  late final GeneratedColumn<int> offsetUs = GeneratedColumn<int>(
    'offset_us',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedStartUsMeta = const VerificationMeta(
    'completedStartUs',
  );
  @override
  late final GeneratedColumn<int> completedStartUs = GeneratedColumn<int>(
    'completed_start_us',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    categoryKey,
    durationUs,
    localDateMs,
    startMinute,
    prayer,
    offsetUs,
    completedStartUs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'planner_activities';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlannerActivityRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('category_key')) {
      context.handle(
        _categoryKeyMeta,
        categoryKey.isAcceptableOrUnknown(
          data['category_key']!,
          _categoryKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoryKeyMeta);
    }
    if (data.containsKey('duration_us')) {
      context.handle(
        _durationUsMeta,
        durationUs.isAcceptableOrUnknown(data['duration_us']!, _durationUsMeta),
      );
    } else if (isInserting) {
      context.missing(_durationUsMeta);
    }
    if (data.containsKey('local_date_ms')) {
      context.handle(
        _localDateMsMeta,
        localDateMs.isAcceptableOrUnknown(
          data['local_date_ms']!,
          _localDateMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_localDateMsMeta);
    }
    if (data.containsKey('start_minute')) {
      context.handle(
        _startMinuteMeta,
        startMinute.isAcceptableOrUnknown(
          data['start_minute']!,
          _startMinuteMeta,
        ),
      );
    }
    if (data.containsKey('prayer')) {
      context.handle(
        _prayerMeta,
        prayer.isAcceptableOrUnknown(data['prayer']!, _prayerMeta),
      );
    }
    if (data.containsKey('offset_us')) {
      context.handle(
        _offsetUsMeta,
        offsetUs.isAcceptableOrUnknown(data['offset_us']!, _offsetUsMeta),
      );
    }
    if (data.containsKey('completed_start_us')) {
      context.handle(
        _completedStartUsMeta,
        completedStartUs.isAcceptableOrUnknown(
          data['completed_start_us']!,
          _completedStartUsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlannerActivityRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlannerActivityRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      categoryKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_key'],
      )!,
      durationUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_us'],
      )!,
      localDateMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}local_date_ms'],
      )!,
      startMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_minute'],
      ),
      prayer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prayer'],
      ),
      offsetUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}offset_us'],
      ),
      completedStartUs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_start_us'],
      ),
    );
  }

  @override
  $PlannerActivitiesTable createAlias(String alias) {
    return $PlannerActivitiesTable(attachedDatabase, alias);
  }
}

class PlannerActivityRecord extends DataClass
    implements Insertable<PlannerActivityRecord> {
  final int id;
  final String title;
  final String categoryKey;
  final int durationUs;
  final int localDateMs;
  final int? startMinute;
  final String? prayer;
  final int? offsetUs;
  final int? completedStartUs;
  const PlannerActivityRecord({
    required this.id,
    required this.title,
    required this.categoryKey,
    required this.durationUs,
    required this.localDateMs,
    this.startMinute,
    this.prayer,
    this.offsetUs,
    this.completedStartUs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['category_key'] = Variable<String>(categoryKey);
    map['duration_us'] = Variable<int>(durationUs);
    map['local_date_ms'] = Variable<int>(localDateMs);
    if (!nullToAbsent || startMinute != null) {
      map['start_minute'] = Variable<int>(startMinute);
    }
    if (!nullToAbsent || prayer != null) {
      map['prayer'] = Variable<String>(prayer);
    }
    if (!nullToAbsent || offsetUs != null) {
      map['offset_us'] = Variable<int>(offsetUs);
    }
    if (!nullToAbsent || completedStartUs != null) {
      map['completed_start_us'] = Variable<int>(completedStartUs);
    }
    return map;
  }

  PlannerActivitiesCompanion toCompanion(bool nullToAbsent) {
    return PlannerActivitiesCompanion(
      id: Value(id),
      title: Value(title),
      categoryKey: Value(categoryKey),
      durationUs: Value(durationUs),
      localDateMs: Value(localDateMs),
      startMinute: startMinute == null && nullToAbsent
          ? const Value.absent()
          : Value(startMinute),
      prayer: prayer == null && nullToAbsent
          ? const Value.absent()
          : Value(prayer),
      offsetUs: offsetUs == null && nullToAbsent
          ? const Value.absent()
          : Value(offsetUs),
      completedStartUs: completedStartUs == null && nullToAbsent
          ? const Value.absent()
          : Value(completedStartUs),
    );
  }

  factory PlannerActivityRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlannerActivityRecord(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      categoryKey: serializer.fromJson<String>(json['categoryKey']),
      durationUs: serializer.fromJson<int>(json['durationUs']),
      localDateMs: serializer.fromJson<int>(json['localDateMs']),
      startMinute: serializer.fromJson<int?>(json['startMinute']),
      prayer: serializer.fromJson<String?>(json['prayer']),
      offsetUs: serializer.fromJson<int?>(json['offsetUs']),
      completedStartUs: serializer.fromJson<int?>(json['completedStartUs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'categoryKey': serializer.toJson<String>(categoryKey),
      'durationUs': serializer.toJson<int>(durationUs),
      'localDateMs': serializer.toJson<int>(localDateMs),
      'startMinute': serializer.toJson<int?>(startMinute),
      'prayer': serializer.toJson<String?>(prayer),
      'offsetUs': serializer.toJson<int?>(offsetUs),
      'completedStartUs': serializer.toJson<int?>(completedStartUs),
    };
  }

  PlannerActivityRecord copyWith({
    int? id,
    String? title,
    String? categoryKey,
    int? durationUs,
    int? localDateMs,
    Value<int?> startMinute = const Value.absent(),
    Value<String?> prayer = const Value.absent(),
    Value<int?> offsetUs = const Value.absent(),
    Value<int?> completedStartUs = const Value.absent(),
  }) => PlannerActivityRecord(
    id: id ?? this.id,
    title: title ?? this.title,
    categoryKey: categoryKey ?? this.categoryKey,
    durationUs: durationUs ?? this.durationUs,
    localDateMs: localDateMs ?? this.localDateMs,
    startMinute: startMinute.present ? startMinute.value : this.startMinute,
    prayer: prayer.present ? prayer.value : this.prayer,
    offsetUs: offsetUs.present ? offsetUs.value : this.offsetUs,
    completedStartUs: completedStartUs.present
        ? completedStartUs.value
        : this.completedStartUs,
  );
  PlannerActivityRecord copyWithCompanion(PlannerActivitiesCompanion data) {
    return PlannerActivityRecord(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      categoryKey: data.categoryKey.present
          ? data.categoryKey.value
          : this.categoryKey,
      durationUs: data.durationUs.present
          ? data.durationUs.value
          : this.durationUs,
      localDateMs: data.localDateMs.present
          ? data.localDateMs.value
          : this.localDateMs,
      startMinute: data.startMinute.present
          ? data.startMinute.value
          : this.startMinute,
      prayer: data.prayer.present ? data.prayer.value : this.prayer,
      offsetUs: data.offsetUs.present ? data.offsetUs.value : this.offsetUs,
      completedStartUs: data.completedStartUs.present
          ? data.completedStartUs.value
          : this.completedStartUs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlannerActivityRecord(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('categoryKey: $categoryKey, ')
          ..write('durationUs: $durationUs, ')
          ..write('localDateMs: $localDateMs, ')
          ..write('startMinute: $startMinute, ')
          ..write('prayer: $prayer, ')
          ..write('offsetUs: $offsetUs, ')
          ..write('completedStartUs: $completedStartUs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    categoryKey,
    durationUs,
    localDateMs,
    startMinute,
    prayer,
    offsetUs,
    completedStartUs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlannerActivityRecord &&
          other.id == this.id &&
          other.title == this.title &&
          other.categoryKey == this.categoryKey &&
          other.durationUs == this.durationUs &&
          other.localDateMs == this.localDateMs &&
          other.startMinute == this.startMinute &&
          other.prayer == this.prayer &&
          other.offsetUs == this.offsetUs &&
          other.completedStartUs == this.completedStartUs);
}

class PlannerActivitiesCompanion
    extends UpdateCompanion<PlannerActivityRecord> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> categoryKey;
  final Value<int> durationUs;
  final Value<int> localDateMs;
  final Value<int?> startMinute;
  final Value<String?> prayer;
  final Value<int?> offsetUs;
  final Value<int?> completedStartUs;
  const PlannerActivitiesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.categoryKey = const Value.absent(),
    this.durationUs = const Value.absent(),
    this.localDateMs = const Value.absent(),
    this.startMinute = const Value.absent(),
    this.prayer = const Value.absent(),
    this.offsetUs = const Value.absent(),
    this.completedStartUs = const Value.absent(),
  });
  PlannerActivitiesCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required String categoryKey,
    required int durationUs,
    required int localDateMs,
    this.startMinute = const Value.absent(),
    this.prayer = const Value.absent(),
    this.offsetUs = const Value.absent(),
    this.completedStartUs = const Value.absent(),
  }) : title = Value(title),
       categoryKey = Value(categoryKey),
       durationUs = Value(durationUs),
       localDateMs = Value(localDateMs);
  static Insertable<PlannerActivityRecord> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? categoryKey,
    Expression<int>? durationUs,
    Expression<int>? localDateMs,
    Expression<int>? startMinute,
    Expression<String>? prayer,
    Expression<int>? offsetUs,
    Expression<int>? completedStartUs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (categoryKey != null) 'category_key': categoryKey,
      if (durationUs != null) 'duration_us': durationUs,
      if (localDateMs != null) 'local_date_ms': localDateMs,
      if (startMinute != null) 'start_minute': startMinute,
      if (prayer != null) 'prayer': prayer,
      if (offsetUs != null) 'offset_us': offsetUs,
      if (completedStartUs != null) 'completed_start_us': completedStartUs,
    });
  }

  PlannerActivitiesCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? categoryKey,
    Value<int>? durationUs,
    Value<int>? localDateMs,
    Value<int?>? startMinute,
    Value<String?>? prayer,
    Value<int?>? offsetUs,
    Value<int?>? completedStartUs,
  }) {
    return PlannerActivitiesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      categoryKey: categoryKey ?? this.categoryKey,
      durationUs: durationUs ?? this.durationUs,
      localDateMs: localDateMs ?? this.localDateMs,
      startMinute: startMinute ?? this.startMinute,
      prayer: prayer ?? this.prayer,
      offsetUs: offsetUs ?? this.offsetUs,
      completedStartUs: completedStartUs ?? this.completedStartUs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (categoryKey.present) {
      map['category_key'] = Variable<String>(categoryKey.value);
    }
    if (durationUs.present) {
      map['duration_us'] = Variable<int>(durationUs.value);
    }
    if (localDateMs.present) {
      map['local_date_ms'] = Variable<int>(localDateMs.value);
    }
    if (startMinute.present) {
      map['start_minute'] = Variable<int>(startMinute.value);
    }
    if (prayer.present) {
      map['prayer'] = Variable<String>(prayer.value);
    }
    if (offsetUs.present) {
      map['offset_us'] = Variable<int>(offsetUs.value);
    }
    if (completedStartUs.present) {
      map['completed_start_us'] = Variable<int>(completedStartUs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlannerActivitiesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('categoryKey: $categoryKey, ')
          ..write('durationUs: $durationUs, ')
          ..write('localDateMs: $localDateMs, ')
          ..write('startMinute: $startMinute, ')
          ..write('prayer: $prayer, ')
          ..write('offsetUs: $offsetUs, ')
          ..write('completedStartUs: $completedStartUs')
          ..write(')'))
        .toString();
  }
}

class $PlannerSeriesTable extends PlannerSeries
    with TableInfo<$PlannerSeriesTable, PlannerSeriesRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlannerSeriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _scheduleJsonMeta = const VerificationMeta(
    'scheduleJson',
  );
  @override
  late final GeneratedColumn<String> scheduleJson = GeneratedColumn<String>(
    'schedule_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, scheduleJson];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'planner_series';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlannerSeriesRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('schedule_json')) {
      context.handle(
        _scheduleJsonMeta,
        scheduleJson.isAcceptableOrUnknown(
          data['schedule_json']!,
          _scheduleJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduleJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlannerSeriesRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlannerSeriesRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      scheduleJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schedule_json'],
      )!,
    );
  }

  @override
  $PlannerSeriesTable createAlias(String alias) {
    return $PlannerSeriesTable(attachedDatabase, alias);
  }
}

class PlannerSeriesRecord extends DataClass
    implements Insertable<PlannerSeriesRecord> {
  final int id;
  final String scheduleJson;
  const PlannerSeriesRecord({required this.id, required this.scheduleJson});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['schedule_json'] = Variable<String>(scheduleJson);
    return map;
  }

  PlannerSeriesCompanion toCompanion(bool nullToAbsent) {
    return PlannerSeriesCompanion(
      id: Value(id),
      scheduleJson: Value(scheduleJson),
    );
  }

  factory PlannerSeriesRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlannerSeriesRecord(
      id: serializer.fromJson<int>(json['id']),
      scheduleJson: serializer.fromJson<String>(json['scheduleJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'scheduleJson': serializer.toJson<String>(scheduleJson),
    };
  }

  PlannerSeriesRecord copyWith({int? id, String? scheduleJson}) =>
      PlannerSeriesRecord(
        id: id ?? this.id,
        scheduleJson: scheduleJson ?? this.scheduleJson,
      );
  PlannerSeriesRecord copyWithCompanion(PlannerSeriesCompanion data) {
    return PlannerSeriesRecord(
      id: data.id.present ? data.id.value : this.id,
      scheduleJson: data.scheduleJson.present
          ? data.scheduleJson.value
          : this.scheduleJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlannerSeriesRecord(')
          ..write('id: $id, ')
          ..write('scheduleJson: $scheduleJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, scheduleJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlannerSeriesRecord &&
          other.id == this.id &&
          other.scheduleJson == this.scheduleJson);
}

class PlannerSeriesCompanion extends UpdateCompanion<PlannerSeriesRecord> {
  final Value<int> id;
  final Value<String> scheduleJson;
  const PlannerSeriesCompanion({
    this.id = const Value.absent(),
    this.scheduleJson = const Value.absent(),
  });
  PlannerSeriesCompanion.insert({
    this.id = const Value.absent(),
    required String scheduleJson,
  }) : scheduleJson = Value(scheduleJson);
  static Insertable<PlannerSeriesRecord> custom({
    Expression<int>? id,
    Expression<String>? scheduleJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (scheduleJson != null) 'schedule_json': scheduleJson,
    });
  }

  PlannerSeriesCompanion copyWith({
    Value<int>? id,
    Value<String>? scheduleJson,
  }) {
    return PlannerSeriesCompanion(
      id: id ?? this.id,
      scheduleJson: scheduleJson ?? this.scheduleJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (scheduleJson.present) {
      map['schedule_json'] = Variable<String>(scheduleJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlannerSeriesCompanion(')
          ..write('id: $id, ')
          ..write('scheduleJson: $scheduleJson')
          ..write(')'))
        .toString();
  }
}

class $ReadingBooksTable extends ReadingBooks
    with TableInfo<$ReadingBooksTable, ReadingBookRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingBooksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalPagesMeta = const VerificationMeta(
    'totalPages',
  );
  @override
  late final GeneratedColumn<int> totalPages = GeneratedColumn<int>(
    'total_pages',
    aliasedName,
    false,
    check: () => const CustomExpression<bool>('total_pages > 0'),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryKeyMeta = const VerificationMeta(
    'categoryKey',
  );
  @override
  late final GeneratedColumn<String> categoryKey = GeneratedColumn<String>(
    'category_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currentPageMeta = const VerificationMeta(
    'currentPage',
  );
  @override
  late final GeneratedColumn<int> currentPage = GeneratedColumn<int>(
    'current_page',
    aliasedName,
    false,
    check: () =>
        const CustomExpression<bool>('current_page BETWEEN 0 AND total_pages'),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    totalPages,
    categoryKey,
    currentPage,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_books';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadingBookRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('total_pages')) {
      context.handle(
        _totalPagesMeta,
        totalPages.isAcceptableOrUnknown(data['total_pages']!, _totalPagesMeta),
      );
    } else if (isInserting) {
      context.missing(_totalPagesMeta);
    }
    if (data.containsKey('category_key')) {
      context.handle(
        _categoryKeyMeta,
        categoryKey.isAcceptableOrUnknown(
          data['category_key']!,
          _categoryKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoryKeyMeta);
    }
    if (data.containsKey('current_page')) {
      context.handle(
        _currentPageMeta,
        currentPage.isAcceptableOrUnknown(
          data['current_page']!,
          _currentPageMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReadingBookRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingBookRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      totalPages: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_pages'],
      )!,
      categoryKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_key'],
      )!,
      currentPage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_page'],
      )!,
    );
  }

  @override
  $ReadingBooksTable createAlias(String alias) {
    return $ReadingBooksTable(attachedDatabase, alias);
  }
}

class ReadingBookRecord extends DataClass
    implements Insertable<ReadingBookRecord> {
  final int id;
  final String title;
  final int totalPages;
  final String categoryKey;
  final int currentPage;
  const ReadingBookRecord({
    required this.id,
    required this.title,
    required this.totalPages,
    required this.categoryKey,
    required this.currentPage,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['total_pages'] = Variable<int>(totalPages);
    map['category_key'] = Variable<String>(categoryKey);
    map['current_page'] = Variable<int>(currentPage);
    return map;
  }

  ReadingBooksCompanion toCompanion(bool nullToAbsent) {
    return ReadingBooksCompanion(
      id: Value(id),
      title: Value(title),
      totalPages: Value(totalPages),
      categoryKey: Value(categoryKey),
      currentPage: Value(currentPage),
    );
  }

  factory ReadingBookRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingBookRecord(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      totalPages: serializer.fromJson<int>(json['totalPages']),
      categoryKey: serializer.fromJson<String>(json['categoryKey']),
      currentPage: serializer.fromJson<int>(json['currentPage']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'totalPages': serializer.toJson<int>(totalPages),
      'categoryKey': serializer.toJson<String>(categoryKey),
      'currentPage': serializer.toJson<int>(currentPage),
    };
  }

  ReadingBookRecord copyWith({
    int? id,
    String? title,
    int? totalPages,
    String? categoryKey,
    int? currentPage,
  }) => ReadingBookRecord(
    id: id ?? this.id,
    title: title ?? this.title,
    totalPages: totalPages ?? this.totalPages,
    categoryKey: categoryKey ?? this.categoryKey,
    currentPage: currentPage ?? this.currentPage,
  );
  ReadingBookRecord copyWithCompanion(ReadingBooksCompanion data) {
    return ReadingBookRecord(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      totalPages: data.totalPages.present
          ? data.totalPages.value
          : this.totalPages,
      categoryKey: data.categoryKey.present
          ? data.categoryKey.value
          : this.categoryKey,
      currentPage: data.currentPage.present
          ? data.currentPage.value
          : this.currentPage,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingBookRecord(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('totalPages: $totalPages, ')
          ..write('categoryKey: $categoryKey, ')
          ..write('currentPage: $currentPage')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, title, totalPages, categoryKey, currentPage);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingBookRecord &&
          other.id == this.id &&
          other.title == this.title &&
          other.totalPages == this.totalPages &&
          other.categoryKey == this.categoryKey &&
          other.currentPage == this.currentPage);
}

class ReadingBooksCompanion extends UpdateCompanion<ReadingBookRecord> {
  final Value<int> id;
  final Value<String> title;
  final Value<int> totalPages;
  final Value<String> categoryKey;
  final Value<int> currentPage;
  const ReadingBooksCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.totalPages = const Value.absent(),
    this.categoryKey = const Value.absent(),
    this.currentPage = const Value.absent(),
  });
  ReadingBooksCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required int totalPages,
    required String categoryKey,
    this.currentPage = const Value.absent(),
  }) : title = Value(title),
       totalPages = Value(totalPages),
       categoryKey = Value(categoryKey);
  static Insertable<ReadingBookRecord> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<int>? totalPages,
    Expression<String>? categoryKey,
    Expression<int>? currentPage,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (totalPages != null) 'total_pages': totalPages,
      if (categoryKey != null) 'category_key': categoryKey,
      if (currentPage != null) 'current_page': currentPage,
    });
  }

  ReadingBooksCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<int>? totalPages,
    Value<String>? categoryKey,
    Value<int>? currentPage,
  }) {
    return ReadingBooksCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      totalPages: totalPages ?? this.totalPages,
      categoryKey: categoryKey ?? this.categoryKey,
      currentPage: currentPage ?? this.currentPage,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (totalPages.present) {
      map['total_pages'] = Variable<int>(totalPages.value);
    }
    if (categoryKey.present) {
      map['category_key'] = Variable<String>(categoryKey.value);
    }
    if (currentPage.present) {
      map['current_page'] = Variable<int>(currentPage.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingBooksCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('totalPages: $totalPages, ')
          ..write('categoryKey: $categoryKey, ')
          ..write('currentPage: $currentPage')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ZikrSessionsTable zikrSessions = $ZikrSessionsTable(this);
  late final $ZikrTapsTable zikrTaps = $ZikrTapsTable(this);
  late final $CustomSequencesTable customSequences = $CustomSequencesTable(
    this,
  );
  late final $PrayerJournalVaultsTable prayerJournalVaults =
      $PrayerJournalVaultsTable(this);
  late final $PlannerActivitiesTable plannerActivities =
      $PlannerActivitiesTable(this);
  late final $PlannerSeriesTable plannerSeries = $PlannerSeriesTable(this);
  late final $ReadingBooksTable readingBooks = $ReadingBooksTable(this);
  late final Index zikrTapsSession = Index(
    'zikr_taps_session',
    'CREATE INDEX zikr_taps_session ON zikr_taps (session_id)',
  );
  late final Index zikrTapsDay = Index(
    'zikr_taps_day',
    'CREATE INDEX zikr_taps_day ON zikr_taps (day)',
  );
  late final Index plannerActivitiesDate = Index(
    'planner_activities_date',
    'CREATE INDEX planner_activities_date ON planner_activities (local_date_ms)',
  );
  late final Index plannerActivitiesCompletion = Index(
    'planner_activities_completion',
    'CREATE INDEX planner_activities_completion ON planner_activities (completed_start_us)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    zikrSessions,
    zikrTaps,
    customSequences,
    prayerJournalVaults,
    plannerActivities,
    plannerSeries,
    readingBooks,
    zikrTapsSession,
    zikrTapsDay,
    plannerActivitiesDate,
    plannerActivitiesCompletion,
  ];
}

typedef $$ZikrSessionsTableCreateCompanionBuilder =
    ZikrSessionsCompanion Function({
      Value<int> id,
      required String sequenceId,
      required String sequenceJson,
      required int startedAtUtcMs,
      Value<int?> endedAtUtcMs,
    });
typedef $$ZikrSessionsTableUpdateCompanionBuilder =
    ZikrSessionsCompanion Function({
      Value<int> id,
      Value<String> sequenceId,
      Value<String> sequenceJson,
      Value<int> startedAtUtcMs,
      Value<int?> endedAtUtcMs,
    });

final class $$ZikrSessionsTableReferences
    extends
        BaseReferences<_$AppDatabase, $ZikrSessionsTable, ZikrSessionRecord> {
  $$ZikrSessionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ZikrTapsTable, List<ZikrTap>> _zikrTapsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.zikrTaps,
    aliasName: 'zikr_sessions__id__zikr_taps__session_id',
  );

  $$ZikrTapsTableProcessedTableManager get zikrTapsRefs {
    final manager = $$ZikrTapsTableTableManager(
      $_db,
      $_db.zikrTaps,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_zikrTapsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ZikrSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $ZikrSessionsTable> {
  $$ZikrSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sequenceId => $composableBuilder(
    column: $table.sequenceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sequenceJson => $composableBuilder(
    column: $table.sequenceJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAtUtcMs => $composableBuilder(
    column: $table.startedAtUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endedAtUtcMs => $composableBuilder(
    column: $table.endedAtUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> zikrTapsRefs(
    Expression<bool> Function($$ZikrTapsTableFilterComposer f) f,
  ) {
    final $$ZikrTapsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.zikrTaps,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ZikrTapsTableFilterComposer(
            $db: $db,
            $table: $db.zikrTaps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ZikrSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ZikrSessionsTable> {
  $$ZikrSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sequenceId => $composableBuilder(
    column: $table.sequenceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sequenceJson => $composableBuilder(
    column: $table.sequenceJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAtUtcMs => $composableBuilder(
    column: $table.startedAtUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endedAtUtcMs => $composableBuilder(
    column: $table.endedAtUtcMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ZikrSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ZikrSessionsTable> {
  $$ZikrSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sequenceId => $composableBuilder(
    column: $table.sequenceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sequenceJson => $composableBuilder(
    column: $table.sequenceJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startedAtUtcMs => $composableBuilder(
    column: $table.startedAtUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endedAtUtcMs => $composableBuilder(
    column: $table.endedAtUtcMs,
    builder: (column) => column,
  );

  Expression<T> zikrTapsRefs<T extends Object>(
    Expression<T> Function($$ZikrTapsTableAnnotationComposer a) f,
  ) {
    final $$ZikrTapsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.zikrTaps,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ZikrTapsTableAnnotationComposer(
            $db: $db,
            $table: $db.zikrTaps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ZikrSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ZikrSessionsTable,
          ZikrSessionRecord,
          $$ZikrSessionsTableFilterComposer,
          $$ZikrSessionsTableOrderingComposer,
          $$ZikrSessionsTableAnnotationComposer,
          $$ZikrSessionsTableCreateCompanionBuilder,
          $$ZikrSessionsTableUpdateCompanionBuilder,
          (ZikrSessionRecord, $$ZikrSessionsTableReferences),
          ZikrSessionRecord,
          PrefetchHooks Function({bool zikrTapsRefs})
        > {
  $$ZikrSessionsTableTableManager(_$AppDatabase db, $ZikrSessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ZikrSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ZikrSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ZikrSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> sequenceId = const Value.absent(),
                Value<String> sequenceJson = const Value.absent(),
                Value<int> startedAtUtcMs = const Value.absent(),
                Value<int?> endedAtUtcMs = const Value.absent(),
              }) => ZikrSessionsCompanion(
                id: id,
                sequenceId: sequenceId,
                sequenceJson: sequenceJson,
                startedAtUtcMs: startedAtUtcMs,
                endedAtUtcMs: endedAtUtcMs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String sequenceId,
                required String sequenceJson,
                required int startedAtUtcMs,
                Value<int?> endedAtUtcMs = const Value.absent(),
              }) => ZikrSessionsCompanion.insert(
                id: id,
                sequenceId: sequenceId,
                sequenceJson: sequenceJson,
                startedAtUtcMs: startedAtUtcMs,
                endedAtUtcMs: endedAtUtcMs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ZikrSessionsTable, ZikrSessionRecord>(table),
                  $$ZikrSessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({zikrTapsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (zikrTapsRefs) db.zikrTaps],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (zikrTapsRefs)
                    await $_getPrefetchedDataByColumns<
                      ZikrSessionRecord,
                      $ZikrSessionsTable,
                      ZikrTap,
                      $ZikrTapsTable
                    >(
                      currentTable: table,
                      referencedTable: $$ZikrSessionsTableReferences
                          ._zikrTapsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ZikrSessionsTableReferences(
                            db,
                            table,
                            p0,
                          ).zikrTapsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'session_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ZikrSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ZikrSessionsTable,
      ZikrSessionRecord,
      $$ZikrSessionsTableFilterComposer,
      $$ZikrSessionsTableOrderingComposer,
      $$ZikrSessionsTableAnnotationComposer,
      $$ZikrSessionsTableCreateCompanionBuilder,
      $$ZikrSessionsTableUpdateCompanionBuilder,
      (ZikrSessionRecord, $$ZikrSessionsTableReferences),
      ZikrSessionRecord,
      PrefetchHooks Function({bool zikrTapsRefs})
    >;
typedef $$ZikrTapsTableCreateCompanionBuilder = ZikrTapsCompanion Function({
  Value<int> id,
  required int sessionId,
  required int atUtcMs,
  required String day,
  required String source,
});
typedef $$ZikrTapsTableUpdateCompanionBuilder = ZikrTapsCompanion Function({
  Value<int> id,
  Value<int> sessionId,
  Value<int> atUtcMs,
  Value<String> day,
  Value<String> source,
});

final class $$ZikrTapsTableReferences
    extends BaseReferences<_$AppDatabase, $ZikrTapsTable, ZikrTap> {
  $$ZikrTapsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ZikrSessionsTable _sessionIdTable(_$AppDatabase db) =>
      db.zikrSessions.createAlias('zikr_taps__session_id__zikr_sessions__id');

  $$ZikrSessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<int>('session_id')!;

    final manager = $$ZikrSessionsTableTableManager(
      $_db,
      $_db.zikrSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ZikrTapsTableFilterComposer
    extends Composer<_$AppDatabase, $ZikrTapsTable> {
  $$ZikrTapsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get atUtcMs => $composableBuilder(
    column: $table.atUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  $$ZikrSessionsTableFilterComposer get sessionId {
    final $$ZikrSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.zikrSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ZikrSessionsTableFilterComposer(
            $db: $db,
            $table: $db.zikrSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ZikrTapsTableOrderingComposer
    extends Composer<_$AppDatabase, $ZikrTapsTable> {
  $$ZikrTapsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get atUtcMs => $composableBuilder(
    column: $table.atUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  $$ZikrSessionsTableOrderingComposer get sessionId {
    final $$ZikrSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.zikrSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ZikrSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.zikrSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ZikrTapsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ZikrTapsTable> {
  $$ZikrTapsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get atUtcMs =>
      $composableBuilder(column: $table.atUtcMs, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  $$ZikrSessionsTableAnnotationComposer get sessionId {
    final $$ZikrSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.zikrSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ZikrSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.zikrSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ZikrTapsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ZikrTapsTable,
          ZikrTap,
          $$ZikrTapsTableFilterComposer,
          $$ZikrTapsTableOrderingComposer,
          $$ZikrTapsTableAnnotationComposer,
          $$ZikrTapsTableCreateCompanionBuilder,
          $$ZikrTapsTableUpdateCompanionBuilder,
          (ZikrTap, $$ZikrTapsTableReferences),
          ZikrTap,
          PrefetchHooks Function({bool sessionId})
        > {
  $$ZikrTapsTableTableManager(_$AppDatabase db, $ZikrTapsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ZikrTapsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ZikrTapsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ZikrTapsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sessionId = const Value.absent(),
                Value<int> atUtcMs = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<String> source = const Value.absent(),
              }) => ZikrTapsCompanion(
                id: id,
                sessionId: sessionId,
                atUtcMs: atUtcMs,
                day: day,
                source: source,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int sessionId,
                required int atUtcMs,
                required String day,
                required String source,
              }) => ZikrTapsCompanion.insert(
                id: id,
                sessionId: sessionId,
                atUtcMs: atUtcMs,
                day: day,
                source: source,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ZikrTapsTable, ZikrTap>(table),
                  $$ZikrTapsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (sessionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sessionId,
                        referencedTable: $$ZikrTapsTableReferences
                            ._sessionIdTable(db),
                        referencedColumn: $$ZikrTapsTableReferences
                            ._sessionIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ZikrTapsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ZikrTapsTable,
      ZikrTap,
      $$ZikrTapsTableFilterComposer,
      $$ZikrTapsTableOrderingComposer,
      $$ZikrTapsTableAnnotationComposer,
      $$ZikrTapsTableCreateCompanionBuilder,
      $$ZikrTapsTableUpdateCompanionBuilder,
      (ZikrTap, $$ZikrTapsTableReferences),
      ZikrTap,
      PrefetchHooks Function({bool sessionId})
    >;
typedef $$CustomSequencesTableCreateCompanionBuilder =
    CustomSequencesCompanion Function({
      required String id,
      required String json,
      Value<int> rowid,
    });
typedef $$CustomSequencesTableUpdateCompanionBuilder =
    CustomSequencesCompanion Function({
      Value<String> id,
      Value<String> json,
      Value<int> rowid,
    });

class $$CustomSequencesTableFilterComposer
    extends Composer<_$AppDatabase, $CustomSequencesTable> {
  $$CustomSequencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CustomSequencesTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomSequencesTable> {
  $$CustomSequencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomSequencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomSequencesTable> {
  $$CustomSequencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get json =>
      $composableBuilder(column: $table.json, builder: (column) => column);
}

class $$CustomSequencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomSequencesTable,
          CustomSequence,
          $$CustomSequencesTableFilterComposer,
          $$CustomSequencesTableOrderingComposer,
          $$CustomSequencesTableAnnotationComposer,
          $$CustomSequencesTableCreateCompanionBuilder,
          $$CustomSequencesTableUpdateCompanionBuilder,
          (
            CustomSequence,
            BaseReferences<
              _$AppDatabase,
              $CustomSequencesTable,
              CustomSequence
            >,
          ),
          CustomSequence,
          PrefetchHooks Function()
        > {
  $$CustomSequencesTableTableManager(
    _$AppDatabase db,
    $CustomSequencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomSequencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomSequencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomSequencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> json = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => CustomSequencesCompanion(id: id, json: json, rowid: rowid),
          createCompanionCallback:
              ({
                required String id,
                required String json,
                Value<int> rowid = const Value.absent(),
              }) => CustomSequencesCompanion.insert(
                id: id,
                json: json,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CustomSequencesTable, CustomSequence>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CustomSequencesTable,
                    CustomSequence
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CustomSequencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomSequencesTable,
      CustomSequence,
      $$CustomSequencesTableFilterComposer,
      $$CustomSequencesTableOrderingComposer,
      $$CustomSequencesTableAnnotationComposer,
      $$CustomSequencesTableCreateCompanionBuilder,
      $$CustomSequencesTableUpdateCompanionBuilder,
      (
        CustomSequence,
        BaseReferences<_$AppDatabase, $CustomSequencesTable, CustomSequence>,
      ),
      CustomSequence,
      PrefetchHooks Function()
    >;
typedef $$PrayerJournalVaultsTableCreateCompanionBuilder =
    PrayerJournalVaultsCompanion Function({
      Value<int> id,
      required Uint8List payload,
    });
typedef $$PrayerJournalVaultsTableUpdateCompanionBuilder =
    PrayerJournalVaultsCompanion Function({
      Value<int> id,
      Value<Uint8List> payload,
    });

class $$PrayerJournalVaultsTableFilterComposer
    extends Composer<_$AppDatabase, $PrayerJournalVaultsTable> {
  $$PrayerJournalVaultsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PrayerJournalVaultsTableOrderingComposer
    extends Composer<_$AppDatabase, $PrayerJournalVaultsTable> {
  $$PrayerJournalVaultsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PrayerJournalVaultsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PrayerJournalVaultsTable> {
  $$PrayerJournalVaultsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<Uint8List> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);
}

class $$PrayerJournalVaultsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PrayerJournalVaultsTable,
          PrayerJournalVault,
          $$PrayerJournalVaultsTableFilterComposer,
          $$PrayerJournalVaultsTableOrderingComposer,
          $$PrayerJournalVaultsTableAnnotationComposer,
          $$PrayerJournalVaultsTableCreateCompanionBuilder,
          $$PrayerJournalVaultsTableUpdateCompanionBuilder,
          (
            PrayerJournalVault,
            BaseReferences<
              _$AppDatabase,
              $PrayerJournalVaultsTable,
              PrayerJournalVault
            >,
          ),
          PrayerJournalVault,
          PrefetchHooks Function()
        > {
  $$PrayerJournalVaultsTableTableManager(
    _$AppDatabase db,
    $PrayerJournalVaultsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PrayerJournalVaultsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PrayerJournalVaultsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PrayerJournalVaultsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<Uint8List> payload = const Value.absent(),
          }) => PrayerJournalVaultsCompanion(id: id, payload: payload),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required Uint8List payload,
          }) => PrayerJournalVaultsCompanion.insert(id: id, payload: payload),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PrayerJournalVaultsTable, PrayerJournalVault>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $PrayerJournalVaultsTable,
                    PrayerJournalVault
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PrayerJournalVaultsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PrayerJournalVaultsTable,
      PrayerJournalVault,
      $$PrayerJournalVaultsTableFilterComposer,
      $$PrayerJournalVaultsTableOrderingComposer,
      $$PrayerJournalVaultsTableAnnotationComposer,
      $$PrayerJournalVaultsTableCreateCompanionBuilder,
      $$PrayerJournalVaultsTableUpdateCompanionBuilder,
      (
        PrayerJournalVault,
        BaseReferences<
          _$AppDatabase,
          $PrayerJournalVaultsTable,
          PrayerJournalVault
        >,
      ),
      PrayerJournalVault,
      PrefetchHooks Function()
    >;
typedef $$PlannerActivitiesTableCreateCompanionBuilder =
    PlannerActivitiesCompanion Function({
      Value<int> id,
      required String title,
      required String categoryKey,
      required int durationUs,
      required int localDateMs,
      Value<int?> startMinute,
      Value<String?> prayer,
      Value<int?> offsetUs,
      Value<int?> completedStartUs,
    });
typedef $$PlannerActivitiesTableUpdateCompanionBuilder =
    PlannerActivitiesCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<String> categoryKey,
      Value<int> durationUs,
      Value<int> localDateMs,
      Value<int?> startMinute,
      Value<String?> prayer,
      Value<int?> offsetUs,
      Value<int?> completedStartUs,
    });

class $$PlannerActivitiesTableFilterComposer
    extends Composer<_$AppDatabase, $PlannerActivitiesTable> {
  $$PlannerActivitiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryKey => $composableBuilder(
    column: $table.categoryKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationUs => $composableBuilder(
    column: $table.durationUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get localDateMs => $composableBuilder(
    column: $table.localDateMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get prayer => $composableBuilder(
    column: $table.prayer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get offsetUs => $composableBuilder(
    column: $table.offsetUs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedStartUs => $composableBuilder(
    column: $table.completedStartUs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlannerActivitiesTableOrderingComposer
    extends Composer<_$AppDatabase, $PlannerActivitiesTable> {
  $$PlannerActivitiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryKey => $composableBuilder(
    column: $table.categoryKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationUs => $composableBuilder(
    column: $table.durationUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get localDateMs => $composableBuilder(
    column: $table.localDateMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prayer => $composableBuilder(
    column: $table.prayer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get offsetUs => $composableBuilder(
    column: $table.offsetUs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedStartUs => $composableBuilder(
    column: $table.completedStartUs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlannerActivitiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlannerActivitiesTable> {
  $$PlannerActivitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get categoryKey => $composableBuilder(
    column: $table.categoryKey,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationUs => $composableBuilder(
    column: $table.durationUs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get localDateMs => $composableBuilder(
    column: $table.localDateMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startMinute => $composableBuilder(
    column: $table.startMinute,
    builder: (column) => column,
  );

  GeneratedColumn<String> get prayer =>
      $composableBuilder(column: $table.prayer, builder: (column) => column);

  GeneratedColumn<int> get offsetUs =>
      $composableBuilder(column: $table.offsetUs, builder: (column) => column);

  GeneratedColumn<int> get completedStartUs => $composableBuilder(
    column: $table.completedStartUs,
    builder: (column) => column,
  );
}

class $$PlannerActivitiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlannerActivitiesTable,
          PlannerActivityRecord,
          $$PlannerActivitiesTableFilterComposer,
          $$PlannerActivitiesTableOrderingComposer,
          $$PlannerActivitiesTableAnnotationComposer,
          $$PlannerActivitiesTableCreateCompanionBuilder,
          $$PlannerActivitiesTableUpdateCompanionBuilder,
          (
            PlannerActivityRecord,
            BaseReferences<
              _$AppDatabase,
              $PlannerActivitiesTable,
              PlannerActivityRecord
            >,
          ),
          PlannerActivityRecord,
          PrefetchHooks Function()
        > {
  $$PlannerActivitiesTableTableManager(
    _$AppDatabase db,
    $PlannerActivitiesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlannerActivitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlannerActivitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlannerActivitiesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> categoryKey = const Value.absent(),
                Value<int> durationUs = const Value.absent(),
                Value<int> localDateMs = const Value.absent(),
                Value<int?> startMinute = const Value.absent(),
                Value<String?> prayer = const Value.absent(),
                Value<int?> offsetUs = const Value.absent(),
                Value<int?> completedStartUs = const Value.absent(),
              }) => PlannerActivitiesCompanion(
                id: id,
                title: title,
                categoryKey: categoryKey,
                durationUs: durationUs,
                localDateMs: localDateMs,
                startMinute: startMinute,
                prayer: prayer,
                offsetUs: offsetUs,
                completedStartUs: completedStartUs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required String categoryKey,
                required int durationUs,
                required int localDateMs,
                Value<int?> startMinute = const Value.absent(),
                Value<String?> prayer = const Value.absent(),
                Value<int?> offsetUs = const Value.absent(),
                Value<int?> completedStartUs = const Value.absent(),
              }) => PlannerActivitiesCompanion.insert(
                id: id,
                title: title,
                categoryKey: categoryKey,
                durationUs: durationUs,
                localDateMs: localDateMs,
                startMinute: startMinute,
                prayer: prayer,
                offsetUs: offsetUs,
                completedStartUs: completedStartUs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlannerActivitiesTable, PlannerActivityRecord>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $PlannerActivitiesTable,
                    PlannerActivityRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlannerActivitiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlannerActivitiesTable,
      PlannerActivityRecord,
      $$PlannerActivitiesTableFilterComposer,
      $$PlannerActivitiesTableOrderingComposer,
      $$PlannerActivitiesTableAnnotationComposer,
      $$PlannerActivitiesTableCreateCompanionBuilder,
      $$PlannerActivitiesTableUpdateCompanionBuilder,
      (
        PlannerActivityRecord,
        BaseReferences<
          _$AppDatabase,
          $PlannerActivitiesTable,
          PlannerActivityRecord
        >,
      ),
      PlannerActivityRecord,
      PrefetchHooks Function()
    >;
typedef $$PlannerSeriesTableCreateCompanionBuilder =
    PlannerSeriesCompanion Function({
      Value<int> id,
      required String scheduleJson,
    });
typedef $$PlannerSeriesTableUpdateCompanionBuilder =
    PlannerSeriesCompanion Function({
      Value<int> id,
      Value<String> scheduleJson,
    });

class $$PlannerSeriesTableFilterComposer
    extends Composer<_$AppDatabase, $PlannerSeriesTable> {
  $$PlannerSeriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scheduleJson => $composableBuilder(
    column: $table.scheduleJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlannerSeriesTableOrderingComposer
    extends Composer<_$AppDatabase, $PlannerSeriesTable> {
  $$PlannerSeriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scheduleJson => $composableBuilder(
    column: $table.scheduleJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlannerSeriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlannerSeriesTable> {
  $$PlannerSeriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get scheduleJson => $composableBuilder(
    column: $table.scheduleJson,
    builder: (column) => column,
  );
}

class $$PlannerSeriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlannerSeriesTable,
          PlannerSeriesRecord,
          $$PlannerSeriesTableFilterComposer,
          $$PlannerSeriesTableOrderingComposer,
          $$PlannerSeriesTableAnnotationComposer,
          $$PlannerSeriesTableCreateCompanionBuilder,
          $$PlannerSeriesTableUpdateCompanionBuilder,
          (
            PlannerSeriesRecord,
            BaseReferences<
              _$AppDatabase,
              $PlannerSeriesTable,
              PlannerSeriesRecord
            >,
          ),
          PlannerSeriesRecord,
          PrefetchHooks Function()
        > {
  $$PlannerSeriesTableTableManager(_$AppDatabase db, $PlannerSeriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlannerSeriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlannerSeriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlannerSeriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> scheduleJson = const Value.absent(),
          }) => PlannerSeriesCompanion(id: id, scheduleJson: scheduleJson),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String scheduleJson,
              }) => PlannerSeriesCompanion.insert(
                id: id,
                scheduleJson: scheduleJson,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlannerSeriesTable, PlannerSeriesRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PlannerSeriesTable,
                    PlannerSeriesRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlannerSeriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlannerSeriesTable,
      PlannerSeriesRecord,
      $$PlannerSeriesTableFilterComposer,
      $$PlannerSeriesTableOrderingComposer,
      $$PlannerSeriesTableAnnotationComposer,
      $$PlannerSeriesTableCreateCompanionBuilder,
      $$PlannerSeriesTableUpdateCompanionBuilder,
      (
        PlannerSeriesRecord,
        BaseReferences<_$AppDatabase, $PlannerSeriesTable, PlannerSeriesRecord>,
      ),
      PlannerSeriesRecord,
      PrefetchHooks Function()
    >;
typedef $$ReadingBooksTableCreateCompanionBuilder =
    ReadingBooksCompanion Function({
      Value<int> id,
      required String title,
      required int totalPages,
      required String categoryKey,
      Value<int> currentPage,
    });
typedef $$ReadingBooksTableUpdateCompanionBuilder =
    ReadingBooksCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<int> totalPages,
      Value<String> categoryKey,
      Value<int> currentPage,
    });

class $$ReadingBooksTableFilterComposer
    extends Composer<_$AppDatabase, $ReadingBooksTable> {
  $$ReadingBooksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalPages => $composableBuilder(
    column: $table.totalPages,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryKey => $composableBuilder(
    column: $table.categoryKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentPage => $composableBuilder(
    column: $table.currentPage,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReadingBooksTableOrderingComposer
    extends Composer<_$AppDatabase, $ReadingBooksTable> {
  $$ReadingBooksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalPages => $composableBuilder(
    column: $table.totalPages,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryKey => $composableBuilder(
    column: $table.categoryKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentPage => $composableBuilder(
    column: $table.currentPage,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReadingBooksTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReadingBooksTable> {
  $$ReadingBooksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get totalPages => $composableBuilder(
    column: $table.totalPages,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryKey => $composableBuilder(
    column: $table.categoryKey,
    builder: (column) => column,
  );

  GeneratedColumn<int> get currentPage => $composableBuilder(
    column: $table.currentPage,
    builder: (column) => column,
  );
}

class $$ReadingBooksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReadingBooksTable,
          ReadingBookRecord,
          $$ReadingBooksTableFilterComposer,
          $$ReadingBooksTableOrderingComposer,
          $$ReadingBooksTableAnnotationComposer,
          $$ReadingBooksTableCreateCompanionBuilder,
          $$ReadingBooksTableUpdateCompanionBuilder,
          (
            ReadingBookRecord,
            BaseReferences<
              _$AppDatabase,
              $ReadingBooksTable,
              ReadingBookRecord
            >,
          ),
          ReadingBookRecord,
          PrefetchHooks Function()
        > {
  $$ReadingBooksTableTableManager(_$AppDatabase db, $ReadingBooksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingBooksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingBooksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingBooksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> totalPages = const Value.absent(),
                Value<String> categoryKey = const Value.absent(),
                Value<int> currentPage = const Value.absent(),
              }) => ReadingBooksCompanion(
                id: id,
                title: title,
                totalPages: totalPages,
                categoryKey: categoryKey,
                currentPage: currentPage,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required int totalPages,
                required String categoryKey,
                Value<int> currentPage = const Value.absent(),
              }) => ReadingBooksCompanion.insert(
                id: id,
                title: title,
                totalPages: totalPages,
                categoryKey: categoryKey,
                currentPage: currentPage,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReadingBooksTable, ReadingBookRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ReadingBooksTable,
                    ReadingBookRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReadingBooksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReadingBooksTable,
      ReadingBookRecord,
      $$ReadingBooksTableFilterComposer,
      $$ReadingBooksTableOrderingComposer,
      $$ReadingBooksTableAnnotationComposer,
      $$ReadingBooksTableCreateCompanionBuilder,
      $$ReadingBooksTableUpdateCompanionBuilder,
      (
        ReadingBookRecord,
        BaseReferences<_$AppDatabase, $ReadingBooksTable, ReadingBookRecord>,
      ),
      ReadingBookRecord,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ZikrSessionsTableTableManager get zikrSessions =>
      $$ZikrSessionsTableTableManager(_db, _db.zikrSessions);
  $$ZikrTapsTableTableManager get zikrTaps =>
      $$ZikrTapsTableTableManager(_db, _db.zikrTaps);
  $$CustomSequencesTableTableManager get customSequences =>
      $$CustomSequencesTableTableManager(_db, _db.customSequences);
  $$PrayerJournalVaultsTableTableManager get prayerJournalVaults =>
      $$PrayerJournalVaultsTableTableManager(_db, _db.prayerJournalVaults);
  $$PlannerActivitiesTableTableManager get plannerActivities =>
      $$PlannerActivitiesTableTableManager(_db, _db.plannerActivities);
  $$PlannerSeriesTableTableManager get plannerSeries =>
      $$PlannerSeriesTableTableManager(_db, _db.plannerSeries);
  $$ReadingBooksTableTableManager get readingBooks =>
      $$ReadingBooksTableTableManager(_db, _db.readingBooks);
}
