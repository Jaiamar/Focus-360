// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $HabitRowsTable extends HabitRows
    with TableInfo<$HabitRowsTable, HabitRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HabitRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, payload];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'habit_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<HabitRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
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
  HabitRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HabitRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $HabitRowsTable createAlias(String alias) {
    return $HabitRowsTable(attachedDatabase, alias);
  }
}

class HabitRow extends DataClass implements Insertable<HabitRow> {
  final String id;
  final String payload;
  const HabitRow({required this.id, required this.payload});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  HabitRowsCompanion toCompanion(bool nullToAbsent) {
    return HabitRowsCompanion(id: Value(id), payload: Value(payload));
  }

  factory HabitRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HabitRow(
      id: serializer.fromJson<String>(json['id']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'payload': serializer.toJson<String>(payload),
    };
  }

  HabitRow copyWith({String? id, String? payload}) =>
      HabitRow(id: id ?? this.id, payload: payload ?? this.payload);
  HabitRow copyWithCompanion(HabitRowsCompanion data) {
    return HabitRow(
      id: data.id.present ? data.id.value : this.id,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HabitRow(')
          ..write('id: $id, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HabitRow &&
          other.id == this.id &&
          other.payload == this.payload);
}

class HabitRowsCompanion extends UpdateCompanion<HabitRow> {
  final Value<String> id;
  final Value<String> payload;
  final Value<int> rowid;
  const HabitRowsCompanion({
    this.id = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HabitRowsCompanion.insert({
    required String id,
    required String payload,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       payload = Value(payload);
  static Insertable<HabitRow> custom({
    Expression<String>? id,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HabitRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return HabitRowsCompanion(
      id: id ?? this.id,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HabitRowsCompanion(')
          ..write('id: $id, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OccurrenceRowsTable extends OccurrenceRows
    with TableInfo<$OccurrenceRowsTable, OccurrenceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OccurrenceRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _habitIdMeta = const VerificationMeta(
    'habitId',
  );
  @override
  late final GeneratedColumn<String> habitId = GeneratedColumn<String>(
    'habit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES habit_rows (id)',
    ),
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
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, habitId, day, payload];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'occurrence_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<OccurrenceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('habit_id')) {
      context.handle(
        _habitIdMeta,
        habitId.isAcceptableOrUnknown(data['habit_id']!, _habitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_habitIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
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
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {habitId, day},
  ];
  @override
  OccurrenceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OccurrenceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      habitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}habit_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $OccurrenceRowsTable createAlias(String alias) {
    return $OccurrenceRowsTable(attachedDatabase, alias);
  }
}

class OccurrenceRow extends DataClass implements Insertable<OccurrenceRow> {
  final String id;
  final String habitId;
  final String day;
  final String payload;
  const OccurrenceRow({
    required this.id,
    required this.habitId,
    required this.day,
    required this.payload,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['habit_id'] = Variable<String>(habitId);
    map['day'] = Variable<String>(day);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  OccurrenceRowsCompanion toCompanion(bool nullToAbsent) {
    return OccurrenceRowsCompanion(
      id: Value(id),
      habitId: Value(habitId),
      day: Value(day),
      payload: Value(payload),
    );
  }

  factory OccurrenceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OccurrenceRow(
      id: serializer.fromJson<String>(json['id']),
      habitId: serializer.fromJson<String>(json['habitId']),
      day: serializer.fromJson<String>(json['day']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'habitId': serializer.toJson<String>(habitId),
      'day': serializer.toJson<String>(day),
      'payload': serializer.toJson<String>(payload),
    };
  }

  OccurrenceRow copyWith({
    String? id,
    String? habitId,
    String? day,
    String? payload,
  }) => OccurrenceRow(
    id: id ?? this.id,
    habitId: habitId ?? this.habitId,
    day: day ?? this.day,
    payload: payload ?? this.payload,
  );
  OccurrenceRow copyWithCompanion(OccurrenceRowsCompanion data) {
    return OccurrenceRow(
      id: data.id.present ? data.id.value : this.id,
      habitId: data.habitId.present ? data.habitId.value : this.habitId,
      day: data.day.present ? data.day.value : this.day,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OccurrenceRow(')
          ..write('id: $id, ')
          ..write('habitId: $habitId, ')
          ..write('day: $day, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, habitId, day, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OccurrenceRow &&
          other.id == this.id &&
          other.habitId == this.habitId &&
          other.day == this.day &&
          other.payload == this.payload);
}

class OccurrenceRowsCompanion extends UpdateCompanion<OccurrenceRow> {
  final Value<String> id;
  final Value<String> habitId;
  final Value<String> day;
  final Value<String> payload;
  final Value<int> rowid;
  const OccurrenceRowsCompanion({
    this.id = const Value.absent(),
    this.habitId = const Value.absent(),
    this.day = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OccurrenceRowsCompanion.insert({
    required String id,
    required String habitId,
    required String day,
    required String payload,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       habitId = Value(habitId),
       day = Value(day),
       payload = Value(payload);
  static Insertable<OccurrenceRow> custom({
    Expression<String>? id,
    Expression<String>? habitId,
    Expression<String>? day,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (habitId != null) 'habit_id': habitId,
      if (day != null) 'day': day,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OccurrenceRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? habitId,
    Value<String>? day,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return OccurrenceRowsCompanion(
      id: id ?? this.id,
      habitId: habitId ?? this.habitId,
      day: day ?? this.day,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (habitId.present) {
      map['habit_id'] = Variable<String>(habitId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OccurrenceRowsCompanion(')
          ..write('id: $id, ')
          ..write('habitId: $habitId, ')
          ..write('day: $day, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BookRowsTable extends BookRows with TableInfo<$BookRowsTable, BookRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, payload];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'book_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<BookRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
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
  BookRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $BookRowsTable createAlias(String alias) {
    return $BookRowsTable(attachedDatabase, alias);
  }
}

class BookRow extends DataClass implements Insertable<BookRow> {
  final String id;
  final String payload;
  const BookRow({required this.id, required this.payload});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  BookRowsCompanion toCompanion(bool nullToAbsent) {
    return BookRowsCompanion(id: Value(id), payload: Value(payload));
  }

  factory BookRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookRow(
      id: serializer.fromJson<String>(json['id']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'payload': serializer.toJson<String>(payload),
    };
  }

  BookRow copyWith({String? id, String? payload}) =>
      BookRow(id: id ?? this.id, payload: payload ?? this.payload);
  BookRow copyWithCompanion(BookRowsCompanion data) {
    return BookRow(
      id: data.id.present ? data.id.value : this.id,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookRow(')
          ..write('id: $id, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookRow &&
          other.id == this.id &&
          other.payload == this.payload);
}

class BookRowsCompanion extends UpdateCompanion<BookRow> {
  final Value<String> id;
  final Value<String> payload;
  final Value<int> rowid;
  const BookRowsCompanion({
    this.id = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BookRowsCompanion.insert({
    required String id,
    required String payload,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       payload = Value(payload);
  static Insertable<BookRow> custom({
    Expression<String>? id,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BookRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return BookRowsCompanion(
      id: id ?? this.id,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookRowsCompanion(')
          ..write('id: $id, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionRowsTable extends SessionRows
    with TableInfo<$SessionRowsTable, SessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurrenceIdMeta = const VerificationMeta(
    'occurrenceId',
  );
  @override
  late final GeneratedColumn<String> occurrenceId = GeneratedColumn<String>(
    'occurrence_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES occurrence_rows (id)',
    ),
  );
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES book_rows (id)',
    ),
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
  static const VerificationMeta _secondsMeta = const VerificationMeta(
    'seconds',
  );
  @override
  late final GeneratedColumn<int> seconds = GeneratedColumn<int>(
    'seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (seconds >= 0)',
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    occurrenceId,
    bookId,
    day,
    seconds,
    payload,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('occurrence_id')) {
      context.handle(
        _occurrenceIdMeta,
        occurrenceId.isAcceptableOrUnknown(
          data['occurrence_id']!,
          _occurrenceIdMeta,
        ),
      );
    }
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('seconds')) {
      context.handle(
        _secondsMeta,
        seconds.isAcceptableOrUnknown(data['seconds']!, _secondsMeta),
      );
    } else if (isInserting) {
      context.missing(_secondsMeta);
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
  SessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      occurrenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurrence_id'],
      ),
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      ),
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      seconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seconds'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $SessionRowsTable createAlias(String alias) {
    return $SessionRowsTable(attachedDatabase, alias);
  }
}

class SessionRow extends DataClass implements Insertable<SessionRow> {
  final String id;
  final String? occurrenceId;
  final String? bookId;
  final String day;
  final int seconds;
  final String payload;
  const SessionRow({
    required this.id,
    this.occurrenceId,
    this.bookId,
    required this.day,
    required this.seconds,
    required this.payload,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || occurrenceId != null) {
      map['occurrence_id'] = Variable<String>(occurrenceId);
    }
    if (!nullToAbsent || bookId != null) {
      map['book_id'] = Variable<String>(bookId);
    }
    map['day'] = Variable<String>(day);
    map['seconds'] = Variable<int>(seconds);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  SessionRowsCompanion toCompanion(bool nullToAbsent) {
    return SessionRowsCompanion(
      id: Value(id),
      occurrenceId: occurrenceId == null && nullToAbsent
          ? const Value.absent()
          : Value(occurrenceId),
      bookId: bookId == null && nullToAbsent
          ? const Value.absent()
          : Value(bookId),
      day: Value(day),
      seconds: Value(seconds),
      payload: Value(payload),
    );
  }

  factory SessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionRow(
      id: serializer.fromJson<String>(json['id']),
      occurrenceId: serializer.fromJson<String?>(json['occurrenceId']),
      bookId: serializer.fromJson<String?>(json['bookId']),
      day: serializer.fromJson<String>(json['day']),
      seconds: serializer.fromJson<int>(json['seconds']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'occurrenceId': serializer.toJson<String?>(occurrenceId),
      'bookId': serializer.toJson<String?>(bookId),
      'day': serializer.toJson<String>(day),
      'seconds': serializer.toJson<int>(seconds),
      'payload': serializer.toJson<String>(payload),
    };
  }

  SessionRow copyWith({
    String? id,
    Value<String?> occurrenceId = const Value.absent(),
    Value<String?> bookId = const Value.absent(),
    String? day,
    int? seconds,
    String? payload,
  }) => SessionRow(
    id: id ?? this.id,
    occurrenceId: occurrenceId.present ? occurrenceId.value : this.occurrenceId,
    bookId: bookId.present ? bookId.value : this.bookId,
    day: day ?? this.day,
    seconds: seconds ?? this.seconds,
    payload: payload ?? this.payload,
  );
  SessionRow copyWithCompanion(SessionRowsCompanion data) {
    return SessionRow(
      id: data.id.present ? data.id.value : this.id,
      occurrenceId: data.occurrenceId.present
          ? data.occurrenceId.value
          : this.occurrenceId,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      day: data.day.present ? data.day.value : this.day,
      seconds: data.seconds.present ? data.seconds.value : this.seconds,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionRow(')
          ..write('id: $id, ')
          ..write('occurrenceId: $occurrenceId, ')
          ..write('bookId: $bookId, ')
          ..write('day: $day, ')
          ..write('seconds: $seconds, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, occurrenceId, bookId, day, seconds, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionRow &&
          other.id == this.id &&
          other.occurrenceId == this.occurrenceId &&
          other.bookId == this.bookId &&
          other.day == this.day &&
          other.seconds == this.seconds &&
          other.payload == this.payload);
}

class SessionRowsCompanion extends UpdateCompanion<SessionRow> {
  final Value<String> id;
  final Value<String?> occurrenceId;
  final Value<String?> bookId;
  final Value<String> day;
  final Value<int> seconds;
  final Value<String> payload;
  final Value<int> rowid;
  const SessionRowsCompanion({
    this.id = const Value.absent(),
    this.occurrenceId = const Value.absent(),
    this.bookId = const Value.absent(),
    this.day = const Value.absent(),
    this.seconds = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SessionRowsCompanion.insert({
    required String id,
    this.occurrenceId = const Value.absent(),
    this.bookId = const Value.absent(),
    required String day,
    required int seconds,
    required String payload,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       day = Value(day),
       seconds = Value(seconds),
       payload = Value(payload);
  static Insertable<SessionRow> custom({
    Expression<String>? id,
    Expression<String>? occurrenceId,
    Expression<String>? bookId,
    Expression<String>? day,
    Expression<int>? seconds,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (occurrenceId != null) 'occurrence_id': occurrenceId,
      if (bookId != null) 'book_id': bookId,
      if (day != null) 'day': day,
      if (seconds != null) 'seconds': seconds,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SessionRowsCompanion copyWith({
    Value<String>? id,
    Value<String?>? occurrenceId,
    Value<String?>? bookId,
    Value<String>? day,
    Value<int>? seconds,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return SessionRowsCompanion(
      id: id ?? this.id,
      occurrenceId: occurrenceId ?? this.occurrenceId,
      bookId: bookId ?? this.bookId,
      day: day ?? this.day,
      seconds: seconds ?? this.seconds,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (occurrenceId.present) {
      map['occurrence_id'] = Variable<String>(occurrenceId.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (seconds.present) {
      map['seconds'] = Variable<int>(seconds.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionRowsCompanion(')
          ..write('id: $id, ')
          ..write('occurrenceId: $occurrenceId, ')
          ..write('bookId: $bookId, ')
          ..write('day: $day, ')
          ..write('seconds: $seconds, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReflectionRowsTable extends ReflectionRows
    with TableInfo<$ReflectionRowsTable, ReflectionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReflectionRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [day, payload];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reflection_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReflectionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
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
  Set<GeneratedColumn> get $primaryKey => {day};
  @override
  ReflectionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReflectionRow(
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $ReflectionRowsTable createAlias(String alias) {
    return $ReflectionRowsTable(attachedDatabase, alias);
  }
}

class ReflectionRow extends DataClass implements Insertable<ReflectionRow> {
  final String day;
  final String payload;
  const ReflectionRow({required this.day, required this.payload});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  ReflectionRowsCompanion toCompanion(bool nullToAbsent) {
    return ReflectionRowsCompanion(day: Value(day), payload: Value(payload));
  }

  factory ReflectionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReflectionRow(
      day: serializer.fromJson<String>(json['day']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'payload': serializer.toJson<String>(payload),
    };
  }

  ReflectionRow copyWith({String? day, String? payload}) =>
      ReflectionRow(day: day ?? this.day, payload: payload ?? this.payload);
  ReflectionRow copyWithCompanion(ReflectionRowsCompanion data) {
    return ReflectionRow(
      day: data.day.present ? data.day.value : this.day,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReflectionRow(')
          ..write('day: $day, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReflectionRow &&
          other.day == this.day &&
          other.payload == this.payload);
}

class ReflectionRowsCompanion extends UpdateCompanion<ReflectionRow> {
  final Value<String> day;
  final Value<String> payload;
  final Value<int> rowid;
  const ReflectionRowsCompanion({
    this.day = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReflectionRowsCompanion.insert({
    required String day,
    required String payload,
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       payload = Value(payload);
  static Insertable<ReflectionRow> custom({
    Expression<String>? day,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReflectionRowsCompanion copyWith({
    Value<String>? day,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return ReflectionRowsCompanion(
      day: day ?? this.day,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReflectionRowsCompanion(')
          ..write('day: $day, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingRowsTable extends SettingRows
    with TableInfo<$SettingRowsTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, payload];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'setting_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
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
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $SettingRowsTable createAlias(String alias) {
    return $SettingRowsTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String id;
  final String payload;
  const SettingRow({required this.id, required this.payload});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  SettingRowsCompanion toCompanion(bool nullToAbsent) {
    return SettingRowsCompanion(id: Value(id), payload: Value(payload));
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
      id: serializer.fromJson<String>(json['id']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'payload': serializer.toJson<String>(payload),
    };
  }

  SettingRow copyWith({String? id, String? payload}) =>
      SettingRow(id: id ?? this.id, payload: payload ?? this.payload);
  SettingRow copyWithCompanion(SettingRowsCompanion data) {
    return SettingRow(
      id: data.id.present ? data.id.value : this.id,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
          ..write('id: $id, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingRow &&
          other.id == this.id &&
          other.payload == this.payload);
}

class SettingRowsCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> id;
  final Value<String> payload;
  final Value<int> rowid;
  const SettingRowsCompanion({
    this.id = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingRowsCompanion.insert({
    required String id,
    required String payload,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       payload = Value(payload);
  static Insertable<SettingRow> custom({
    Expression<String>? id,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingRowsCompanion copyWith({
    Value<String>? id,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return SettingRowsCompanion(
      id: id ?? this.id,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingRowsCompanion(')
          ..write('id: $id, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $HabitRowsTable habitRows = $HabitRowsTable(this);
  late final $OccurrenceRowsTable occurrenceRows = $OccurrenceRowsTable(this);
  late final $BookRowsTable bookRows = $BookRowsTable(this);
  late final $SessionRowsTable sessionRows = $SessionRowsTable(this);
  late final $ReflectionRowsTable reflectionRows = $ReflectionRowsTable(this);
  late final $SettingRowsTable settingRows = $SettingRowsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    habitRows,
    occurrenceRows,
    bookRows,
    sessionRows,
    reflectionRows,
    settingRows,
  ];
}

typedef $$HabitRowsTableCreateCompanionBuilder =
    HabitRowsCompanion Function({
      required String id,
      required String payload,
      Value<int> rowid,
    });
typedef $$HabitRowsTableUpdateCompanionBuilder =
    HabitRowsCompanion Function({
      Value<String> id,
      Value<String> payload,
      Value<int> rowid,
    });

final class $$HabitRowsTableReferences
    extends BaseReferences<_$AppDatabase, $HabitRowsTable, HabitRow> {
  $$HabitRowsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$OccurrenceRowsTable, List<OccurrenceRow>>
  _occurrenceRowsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.occurrenceRows,
    aliasName: $_aliasNameGenerator(db.habitRows.id, db.occurrenceRows.habitId),
  );

  $$OccurrenceRowsTableProcessedTableManager get occurrenceRowsRefs {
    final manager = $$OccurrenceRowsTableTableManager(
      $_db,
      $_db.occurrenceRows,
    ).filter((f) => f.habitId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_occurrenceRowsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$HabitRowsTableFilterComposer
    extends Composer<_$AppDatabase, $HabitRowsTable> {
  $$HabitRowsTableFilterComposer({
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

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> occurrenceRowsRefs(
    Expression<bool> Function($$OccurrenceRowsTableFilterComposer f) f,
  ) {
    final $$OccurrenceRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.occurrenceRows,
      getReferencedColumn: (t) => t.habitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OccurrenceRowsTableFilterComposer(
            $db: $db,
            $table: $db.occurrenceRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$HabitRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $HabitRowsTable> {
  $$HabitRowsTableOrderingComposer({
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

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HabitRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HabitRowsTable> {
  $$HabitRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  Expression<T> occurrenceRowsRefs<T extends Object>(
    Expression<T> Function($$OccurrenceRowsTableAnnotationComposer a) f,
  ) {
    final $$OccurrenceRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.occurrenceRows,
      getReferencedColumn: (t) => t.habitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OccurrenceRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.occurrenceRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$HabitRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HabitRowsTable,
          HabitRow,
          $$HabitRowsTableFilterComposer,
          $$HabitRowsTableOrderingComposer,
          $$HabitRowsTableAnnotationComposer,
          $$HabitRowsTableCreateCompanionBuilder,
          $$HabitRowsTableUpdateCompanionBuilder,
          (HabitRow, $$HabitRowsTableReferences),
          HabitRow,
          PrefetchHooks Function({bool occurrenceRowsRefs})
        > {
  $$HabitRowsTableTableManager(_$AppDatabase db, $HabitRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HabitRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HabitRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HabitRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HabitRowsCompanion(id: id, payload: payload, rowid: rowid),
          createCompanionCallback:
              ({
                required String id,
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => HabitRowsCompanion.insert(
                id: id,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$HabitRowsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({occurrenceRowsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (occurrenceRowsRefs) db.occurrenceRows,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (occurrenceRowsRefs)
                    await $_getPrefetchedData<
                      HabitRow,
                      $HabitRowsTable,
                      OccurrenceRow
                    >(
                      currentTable: table,
                      referencedTable: $$HabitRowsTableReferences
                          ._occurrenceRowsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$HabitRowsTableReferences(
                            db,
                            table,
                            p0,
                          ).occurrenceRowsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.habitId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$HabitRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HabitRowsTable,
      HabitRow,
      $$HabitRowsTableFilterComposer,
      $$HabitRowsTableOrderingComposer,
      $$HabitRowsTableAnnotationComposer,
      $$HabitRowsTableCreateCompanionBuilder,
      $$HabitRowsTableUpdateCompanionBuilder,
      (HabitRow, $$HabitRowsTableReferences),
      HabitRow,
      PrefetchHooks Function({bool occurrenceRowsRefs})
    >;
typedef $$OccurrenceRowsTableCreateCompanionBuilder =
    OccurrenceRowsCompanion Function({
      required String id,
      required String habitId,
      required String day,
      required String payload,
      Value<int> rowid,
    });
typedef $$OccurrenceRowsTableUpdateCompanionBuilder =
    OccurrenceRowsCompanion Function({
      Value<String> id,
      Value<String> habitId,
      Value<String> day,
      Value<String> payload,
      Value<int> rowid,
    });

final class $$OccurrenceRowsTableReferences
    extends BaseReferences<_$AppDatabase, $OccurrenceRowsTable, OccurrenceRow> {
  $$OccurrenceRowsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $HabitRowsTable _habitIdTable(_$AppDatabase db) =>
      db.habitRows.createAlias(
        $_aliasNameGenerator(db.occurrenceRows.habitId, db.habitRows.id),
      );

  $$HabitRowsTableProcessedTableManager get habitId {
    final $_column = $_itemColumn<String>('habit_id')!;

    final manager = $$HabitRowsTableTableManager(
      $_db,
      $_db.habitRows,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_habitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SessionRowsTable, List<SessionRow>>
  _sessionRowsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sessionRows,
    aliasName: $_aliasNameGenerator(
      db.occurrenceRows.id,
      db.sessionRows.occurrenceId,
    ),
  );

  $$SessionRowsTableProcessedTableManager get sessionRowsRefs {
    final manager = $$SessionRowsTableTableManager(
      $_db,
      $_db.sessionRows,
    ).filter((f) => f.occurrenceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_sessionRowsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$OccurrenceRowsTableFilterComposer
    extends Composer<_$AppDatabase, $OccurrenceRowsTable> {
  $$OccurrenceRowsTableFilterComposer({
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

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  $$HabitRowsTableFilterComposer get habitId {
    final $$HabitRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.habitId,
      referencedTable: $db.habitRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HabitRowsTableFilterComposer(
            $db: $db,
            $table: $db.habitRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> sessionRowsRefs(
    Expression<bool> Function($$SessionRowsTableFilterComposer f) f,
  ) {
    final $$SessionRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionRows,
      getReferencedColumn: (t) => t.occurrenceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionRowsTableFilterComposer(
            $db: $db,
            $table: $db.sessionRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OccurrenceRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $OccurrenceRowsTable> {
  $$OccurrenceRowsTableOrderingComposer({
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

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  $$HabitRowsTableOrderingComposer get habitId {
    final $$HabitRowsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.habitId,
      referencedTable: $db.habitRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HabitRowsTableOrderingComposer(
            $db: $db,
            $table: $db.habitRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OccurrenceRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OccurrenceRowsTable> {
  $$OccurrenceRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  $$HabitRowsTableAnnotationComposer get habitId {
    final $$HabitRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.habitId,
      referencedTable: $db.habitRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HabitRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.habitRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> sessionRowsRefs<T extends Object>(
    Expression<T> Function($$SessionRowsTableAnnotationComposer a) f,
  ) {
    final $$SessionRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionRows,
      getReferencedColumn: (t) => t.occurrenceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OccurrenceRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OccurrenceRowsTable,
          OccurrenceRow,
          $$OccurrenceRowsTableFilterComposer,
          $$OccurrenceRowsTableOrderingComposer,
          $$OccurrenceRowsTableAnnotationComposer,
          $$OccurrenceRowsTableCreateCompanionBuilder,
          $$OccurrenceRowsTableUpdateCompanionBuilder,
          (OccurrenceRow, $$OccurrenceRowsTableReferences),
          OccurrenceRow,
          PrefetchHooks Function({bool habitId, bool sessionRowsRefs})
        > {
  $$OccurrenceRowsTableTableManager(
    _$AppDatabase db,
    $OccurrenceRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OccurrenceRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OccurrenceRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OccurrenceRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> habitId = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OccurrenceRowsCompanion(
                id: id,
                habitId: habitId,
                day: day,
                payload: payload,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String habitId,
                required String day,
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => OccurrenceRowsCompanion.insert(
                id: id,
                habitId: habitId,
                day: day,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$OccurrenceRowsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({habitId = false, sessionRowsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (sessionRowsRefs) db.sessionRows],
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
                    if (habitId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.habitId,
                                referencedTable: $$OccurrenceRowsTableReferences
                                    ._habitIdTable(db),
                                referencedColumn:
                                    $$OccurrenceRowsTableReferences
                                        ._habitIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (sessionRowsRefs)
                    await $_getPrefetchedData<
                      OccurrenceRow,
                      $OccurrenceRowsTable,
                      SessionRow
                    >(
                      currentTable: table,
                      referencedTable: $$OccurrenceRowsTableReferences
                          ._sessionRowsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$OccurrenceRowsTableReferences(
                            db,
                            table,
                            p0,
                          ).sessionRowsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where(
                            (e) => e.occurrenceId == item.id,
                          ),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$OccurrenceRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OccurrenceRowsTable,
      OccurrenceRow,
      $$OccurrenceRowsTableFilterComposer,
      $$OccurrenceRowsTableOrderingComposer,
      $$OccurrenceRowsTableAnnotationComposer,
      $$OccurrenceRowsTableCreateCompanionBuilder,
      $$OccurrenceRowsTableUpdateCompanionBuilder,
      (OccurrenceRow, $$OccurrenceRowsTableReferences),
      OccurrenceRow,
      PrefetchHooks Function({bool habitId, bool sessionRowsRefs})
    >;
typedef $$BookRowsTableCreateCompanionBuilder =
    BookRowsCompanion Function({
      required String id,
      required String payload,
      Value<int> rowid,
    });
typedef $$BookRowsTableUpdateCompanionBuilder =
    BookRowsCompanion Function({
      Value<String> id,
      Value<String> payload,
      Value<int> rowid,
    });

final class $$BookRowsTableReferences
    extends BaseReferences<_$AppDatabase, $BookRowsTable, BookRow> {
  $$BookRowsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SessionRowsTable, List<SessionRow>>
  _sessionRowsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sessionRows,
    aliasName: $_aliasNameGenerator(db.bookRows.id, db.sessionRows.bookId),
  );

  $$SessionRowsTableProcessedTableManager get sessionRowsRefs {
    final manager = $$SessionRowsTableTableManager(
      $_db,
      $_db.sessionRows,
    ).filter((f) => f.bookId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_sessionRowsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BookRowsTableFilterComposer
    extends Composer<_$AppDatabase, $BookRowsTable> {
  $$BookRowsTableFilterComposer({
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

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> sessionRowsRefs(
    Expression<bool> Function($$SessionRowsTableFilterComposer f) f,
  ) {
    final $$SessionRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionRows,
      getReferencedColumn: (t) => t.bookId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionRowsTableFilterComposer(
            $db: $db,
            $table: $db.sessionRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BookRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $BookRowsTable> {
  $$BookRowsTableOrderingComposer({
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

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BookRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookRowsTable> {
  $$BookRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  Expression<T> sessionRowsRefs<T extends Object>(
    Expression<T> Function($$SessionRowsTableAnnotationComposer a) f,
  ) {
    final $$SessionRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionRows,
      getReferencedColumn: (t) => t.bookId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BookRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BookRowsTable,
          BookRow,
          $$BookRowsTableFilterComposer,
          $$BookRowsTableOrderingComposer,
          $$BookRowsTableAnnotationComposer,
          $$BookRowsTableCreateCompanionBuilder,
          $$BookRowsTableUpdateCompanionBuilder,
          (BookRow, $$BookRowsTableReferences),
          BookRow,
          PrefetchHooks Function({bool sessionRowsRefs})
        > {
  $$BookRowsTableTableManager(_$AppDatabase db, $BookRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BookRowsCompanion(id: id, payload: payload, rowid: rowid),
          createCompanionCallback:
              ({
                required String id,
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => BookRowsCompanion.insert(
                id: id,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$BookRowsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionRowsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (sessionRowsRefs) db.sessionRows],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (sessionRowsRefs)
                    await $_getPrefetchedData<
                      BookRow,
                      $BookRowsTable,
                      SessionRow
                    >(
                      currentTable: table,
                      referencedTable: $$BookRowsTableReferences
                          ._sessionRowsRefsTable(db),
                      managerFromTypedResult: (p0) => $$BookRowsTableReferences(
                        db,
                        table,
                        p0,
                      ).sessionRowsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.bookId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$BookRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BookRowsTable,
      BookRow,
      $$BookRowsTableFilterComposer,
      $$BookRowsTableOrderingComposer,
      $$BookRowsTableAnnotationComposer,
      $$BookRowsTableCreateCompanionBuilder,
      $$BookRowsTableUpdateCompanionBuilder,
      (BookRow, $$BookRowsTableReferences),
      BookRow,
      PrefetchHooks Function({bool sessionRowsRefs})
    >;
typedef $$SessionRowsTableCreateCompanionBuilder =
    SessionRowsCompanion Function({
      required String id,
      Value<String?> occurrenceId,
      Value<String?> bookId,
      required String day,
      required int seconds,
      required String payload,
      Value<int> rowid,
    });
typedef $$SessionRowsTableUpdateCompanionBuilder =
    SessionRowsCompanion Function({
      Value<String> id,
      Value<String?> occurrenceId,
      Value<String?> bookId,
      Value<String> day,
      Value<int> seconds,
      Value<String> payload,
      Value<int> rowid,
    });

final class $$SessionRowsTableReferences
    extends BaseReferences<_$AppDatabase, $SessionRowsTable, SessionRow> {
  $$SessionRowsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $OccurrenceRowsTable _occurrenceIdTable(_$AppDatabase db) =>
      db.occurrenceRows.createAlias(
        $_aliasNameGenerator(db.sessionRows.occurrenceId, db.occurrenceRows.id),
      );

  $$OccurrenceRowsTableProcessedTableManager? get occurrenceId {
    final $_column = $_itemColumn<String>('occurrence_id');
    if ($_column == null) return null;
    final manager = $$OccurrenceRowsTableTableManager(
      $_db,
      $_db.occurrenceRows,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_occurrenceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $BookRowsTable _bookIdTable(_$AppDatabase db) => db.bookRows
      .createAlias($_aliasNameGenerator(db.sessionRows.bookId, db.bookRows.id));

  $$BookRowsTableProcessedTableManager? get bookId {
    final $_column = $_itemColumn<String>('book_id');
    if ($_column == null) return null;
    final manager = $$BookRowsTableTableManager(
      $_db,
      $_db.bookRows,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SessionRowsTableFilterComposer
    extends Composer<_$AppDatabase, $SessionRowsTable> {
  $$SessionRowsTableFilterComposer({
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

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  $$OccurrenceRowsTableFilterComposer get occurrenceId {
    final $$OccurrenceRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.occurrenceId,
      referencedTable: $db.occurrenceRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OccurrenceRowsTableFilterComposer(
            $db: $db,
            $table: $db.occurrenceRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BookRowsTableFilterComposer get bookId {
    final $$BookRowsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookId,
      referencedTable: $db.bookRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookRowsTableFilterComposer(
            $db: $db,
            $table: $db.bookRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionRowsTable> {
  $$SessionRowsTableOrderingComposer({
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

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  $$OccurrenceRowsTableOrderingComposer get occurrenceId {
    final $$OccurrenceRowsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.occurrenceId,
      referencedTable: $db.occurrenceRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OccurrenceRowsTableOrderingComposer(
            $db: $db,
            $table: $db.occurrenceRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BookRowsTableOrderingComposer get bookId {
    final $$BookRowsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookId,
      referencedTable: $db.bookRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookRowsTableOrderingComposer(
            $db: $db,
            $table: $db.bookRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionRowsTable> {
  $$SessionRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get seconds =>
      $composableBuilder(column: $table.seconds, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  $$OccurrenceRowsTableAnnotationComposer get occurrenceId {
    final $$OccurrenceRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.occurrenceId,
      referencedTable: $db.occurrenceRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OccurrenceRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.occurrenceRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BookRowsTableAnnotationComposer get bookId {
    final $$BookRowsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookId,
      referencedTable: $db.bookRows,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookRowsTableAnnotationComposer(
            $db: $db,
            $table: $db.bookRows,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionRowsTable,
          SessionRow,
          $$SessionRowsTableFilterComposer,
          $$SessionRowsTableOrderingComposer,
          $$SessionRowsTableAnnotationComposer,
          $$SessionRowsTableCreateCompanionBuilder,
          $$SessionRowsTableUpdateCompanionBuilder,
          (SessionRow, $$SessionRowsTableReferences),
          SessionRow,
          PrefetchHooks Function({bool occurrenceId, bool bookId})
        > {
  $$SessionRowsTableTableManager(_$AppDatabase db, $SessionRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> occurrenceId = const Value.absent(),
                Value<String?> bookId = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<int> seconds = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionRowsCompanion(
                id: id,
                occurrenceId: occurrenceId,
                bookId: bookId,
                day: day,
                seconds: seconds,
                payload: payload,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> occurrenceId = const Value.absent(),
                Value<String?> bookId = const Value.absent(),
                required String day,
                required int seconds,
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => SessionRowsCompanion.insert(
                id: id,
                occurrenceId: occurrenceId,
                bookId: bookId,
                day: day,
                seconds: seconds,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$SessionRowsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({occurrenceId = false, bookId = false}) {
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
                    if (occurrenceId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.occurrenceId,
                                referencedTable: $$SessionRowsTableReferences
                                    ._occurrenceIdTable(db),
                                referencedColumn: $$SessionRowsTableReferences
                                    ._occurrenceIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (bookId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.bookId,
                                referencedTable: $$SessionRowsTableReferences
                                    ._bookIdTable(db),
                                referencedColumn: $$SessionRowsTableReferences
                                    ._bookIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$SessionRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionRowsTable,
      SessionRow,
      $$SessionRowsTableFilterComposer,
      $$SessionRowsTableOrderingComposer,
      $$SessionRowsTableAnnotationComposer,
      $$SessionRowsTableCreateCompanionBuilder,
      $$SessionRowsTableUpdateCompanionBuilder,
      (SessionRow, $$SessionRowsTableReferences),
      SessionRow,
      PrefetchHooks Function({bool occurrenceId, bool bookId})
    >;
typedef $$ReflectionRowsTableCreateCompanionBuilder =
    ReflectionRowsCompanion Function({
      required String day,
      required String payload,
      Value<int> rowid,
    });
typedef $$ReflectionRowsTableUpdateCompanionBuilder =
    ReflectionRowsCompanion Function({
      Value<String> day,
      Value<String> payload,
      Value<int> rowid,
    });

class $$ReflectionRowsTableFilterComposer
    extends Composer<_$AppDatabase, $ReflectionRowsTable> {
  $$ReflectionRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReflectionRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReflectionRowsTable> {
  $$ReflectionRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReflectionRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReflectionRowsTable> {
  $$ReflectionRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);
}

class $$ReflectionRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReflectionRowsTable,
          ReflectionRow,
          $$ReflectionRowsTableFilterComposer,
          $$ReflectionRowsTableOrderingComposer,
          $$ReflectionRowsTableAnnotationComposer,
          $$ReflectionRowsTableCreateCompanionBuilder,
          $$ReflectionRowsTableUpdateCompanionBuilder,
          (
            ReflectionRow,
            BaseReferences<_$AppDatabase, $ReflectionRowsTable, ReflectionRow>,
          ),
          ReflectionRow,
          PrefetchHooks Function()
        > {
  $$ReflectionRowsTableTableManager(
    _$AppDatabase db,
    $ReflectionRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReflectionRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReflectionRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReflectionRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReflectionRowsCompanion(
                day: day,
                payload: payload,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => ReflectionRowsCompanion.insert(
                day: day,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReflectionRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReflectionRowsTable,
      ReflectionRow,
      $$ReflectionRowsTableFilterComposer,
      $$ReflectionRowsTableOrderingComposer,
      $$ReflectionRowsTableAnnotationComposer,
      $$ReflectionRowsTableCreateCompanionBuilder,
      $$ReflectionRowsTableUpdateCompanionBuilder,
      (
        ReflectionRow,
        BaseReferences<_$AppDatabase, $ReflectionRowsTable, ReflectionRow>,
      ),
      ReflectionRow,
      PrefetchHooks Function()
    >;
typedef $$SettingRowsTableCreateCompanionBuilder =
    SettingRowsCompanion Function({
      required String id,
      required String payload,
      Value<int> rowid,
    });
typedef $$SettingRowsTableUpdateCompanionBuilder =
    SettingRowsCompanion Function({
      Value<String> id,
      Value<String> payload,
      Value<int> rowid,
    });

class $$SettingRowsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingRowsTable> {
  $$SettingRowsTableFilterComposer({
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

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingRowsTable> {
  $$SettingRowsTableOrderingComposer({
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

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingRowsTable> {
  $$SettingRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);
}

class $$SettingRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingRowsTable,
          SettingRow,
          $$SettingRowsTableFilterComposer,
          $$SettingRowsTableOrderingComposer,
          $$SettingRowsTableAnnotationComposer,
          $$SettingRowsTableCreateCompanionBuilder,
          $$SettingRowsTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$AppDatabase, $SettingRowsTable, SettingRow>,
          ),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$SettingRowsTableTableManager(_$AppDatabase db, $SettingRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) =>
                  SettingRowsCompanion(id: id, payload: payload, rowid: rowid),
          createCompanionCallback:
              ({
                required String id,
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => SettingRowsCompanion.insert(
                id: id,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingRowsTable,
      SettingRow,
      $$SettingRowsTableFilterComposer,
      $$SettingRowsTableOrderingComposer,
      $$SettingRowsTableAnnotationComposer,
      $$SettingRowsTableCreateCompanionBuilder,
      $$SettingRowsTableUpdateCompanionBuilder,
      (
        SettingRow,
        BaseReferences<_$AppDatabase, $SettingRowsTable, SettingRow>,
      ),
      SettingRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$HabitRowsTableTableManager get habitRows =>
      $$HabitRowsTableTableManager(_db, _db.habitRows);
  $$OccurrenceRowsTableTableManager get occurrenceRows =>
      $$OccurrenceRowsTableTableManager(_db, _db.occurrenceRows);
  $$BookRowsTableTableManager get bookRows =>
      $$BookRowsTableTableManager(_db, _db.bookRows);
  $$SessionRowsTableTableManager get sessionRows =>
      $$SessionRowsTableTableManager(_db, _db.sessionRows);
  $$ReflectionRowsTableTableManager get reflectionRows =>
      $$ReflectionRowsTableTableManager(_db, _db.reflectionRows);
  $$SettingRowsTableTableManager get settingRows =>
      $$SettingRowsTableTableManager(_db, _db.settingRows);
}
