// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'db.dart';

// ignore_for_file: type=lint
class $TransactionsTable extends Transactions
    with TableInfo<$TransactionsTable, Tx> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _amountPaiseMeta = const VerificationMeta(
    'amountPaise',
  );
  @override
  late final GeneratedColumn<int> amountPaise = GeneratedColumn<int>(
    'amount_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _directionMeta = const VerificationMeta(
    'direction',
  );
  @override
  late final GeneratedColumn<String> direction = GeneratedColumn<String>(
    'direction',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _merchantIdMeta = const VerificationMeta(
    'merchantId',
  );
  @override
  late final GeneratedColumn<int> merchantId = GeneratedColumn<int>(
    'merchant_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<int> accountId = GeneratedColumn<int>(
    'account_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<int> occurredAt = GeneratedColumn<int>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tzOffsetMeta = const VerificationMeta(
    'tzOffset',
  );
  @override
  late final GeneratedColumn<int> tzOffset = GeneratedColumn<int>(
    'tz_offset',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  static const VerificationMeta _upiRefMeta = const VerificationMeta('upiRef');
  @override
  late final GeneratedColumn<String> upiRef = GeneratedColumn<String>(
    'upi_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _placeIdMeta = const VerificationMeta(
    'placeId',
  );
  @override
  late final GeneratedColumn<int> placeId = GeneratedColumn<int>(
    'place_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _commitmentIdMeta = const VerificationMeta(
    'commitmentId',
  );
  @override
  late final GeneratedColumn<int> commitmentId = GeneratedColumn<int>(
    'commitment_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('done'),
  );
  static const VerificationMeta _uniqueKeyMeta = const VerificationMeta(
    'uniqueKey',
  );
  @override
  late final GeneratedColumn<String> uniqueKey = GeneratedColumn<String>(
    'unique_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    amountPaise,
    direction,
    type,
    categoryId,
    merchantId,
    accountId,
    occurredAt,
    tzOffset,
    source,
    upiRef,
    placeId,
    commitmentId,
    note,
    status,
    uniqueKey,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Tx> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('amount_paise')) {
      context.handle(
        _amountPaiseMeta,
        amountPaise.isAcceptableOrUnknown(
          data['amount_paise']!,
          _amountPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountPaiseMeta);
    }
    if (data.containsKey('direction')) {
      context.handle(
        _directionMeta,
        direction.isAcceptableOrUnknown(data['direction']!, _directionMeta),
      );
    } else if (isInserting) {
      context.missing(_directionMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('merchant_id')) {
      context.handle(
        _merchantIdMeta,
        merchantId.isAcceptableOrUnknown(data['merchant_id']!, _merchantIdMeta),
      );
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('tz_offset')) {
      context.handle(
        _tzOffsetMeta,
        tzOffset.isAcceptableOrUnknown(data['tz_offset']!, _tzOffsetMeta),
      );
    } else if (isInserting) {
      context.missing(_tzOffsetMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('upi_ref')) {
      context.handle(
        _upiRefMeta,
        upiRef.isAcceptableOrUnknown(data['upi_ref']!, _upiRefMeta),
      );
    }
    if (data.containsKey('place_id')) {
      context.handle(
        _placeIdMeta,
        placeId.isAcceptableOrUnknown(data['place_id']!, _placeIdMeta),
      );
    }
    if (data.containsKey('commitment_id')) {
      context.handle(
        _commitmentIdMeta,
        commitmentId.isAcceptableOrUnknown(
          data['commitment_id']!,
          _commitmentIdMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('unique_key')) {
      context.handle(
        _uniqueKeyMeta,
        uniqueKey.isAcceptableOrUnknown(data['unique_key']!, _uniqueKeyMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Tx map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Tx(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      amountPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_paise'],
      )!,
      direction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direction'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      ),
      merchantId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}merchant_id'],
      ),
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}account_id'],
      ),
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_at'],
      )!,
      tzOffset: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tz_offset'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      upiRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}upi_ref'],
      ),
      placeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}place_id'],
      ),
      commitmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}commitment_id'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      uniqueKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unique_key'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $TransactionsTable createAlias(String alias) {
    return $TransactionsTable(attachedDatabase, alias);
  }
}

class Tx extends DataClass implements Insertable<Tx> {
  final int id;
  final int amountPaise;

  /// 'out' or 'in'.
  final String direction;

  /// expense, income, refund, transfer.
  final String type;
  final int? categoryId;
  final int? merchantId;
  final int? accountId;
  final int occurredAt;
  final int tzOffset;

  /// manual, voice, photo, paste, share, notification, sms, import, demo.
  final String source;
  final String? upiRef;
  final int? placeId;
  final int? commitmentId;
  final String note;

  /// done, or ask (a Mystery Egg waiting for an answer).
  final String status;

  /// Stops an import from being stored twice.
  final String? uniqueKey;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  const Tx({
    required this.id,
    required this.amountPaise,
    required this.direction,
    required this.type,
    this.categoryId,
    this.merchantId,
    this.accountId,
    required this.occurredAt,
    required this.tzOffset,
    required this.source,
    this.upiRef,
    this.placeId,
    this.commitmentId,
    required this.note,
    required this.status,
    this.uniqueKey,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['amount_paise'] = Variable<int>(amountPaise);
    map['direction'] = Variable<String>(direction);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<int>(categoryId);
    }
    if (!nullToAbsent || merchantId != null) {
      map['merchant_id'] = Variable<int>(merchantId);
    }
    if (!nullToAbsent || accountId != null) {
      map['account_id'] = Variable<int>(accountId);
    }
    map['occurred_at'] = Variable<int>(occurredAt);
    map['tz_offset'] = Variable<int>(tzOffset);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || upiRef != null) {
      map['upi_ref'] = Variable<String>(upiRef);
    }
    if (!nullToAbsent || placeId != null) {
      map['place_id'] = Variable<int>(placeId);
    }
    if (!nullToAbsent || commitmentId != null) {
      map['commitment_id'] = Variable<int>(commitmentId);
    }
    map['note'] = Variable<String>(note);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || uniqueKey != null) {
      map['unique_key'] = Variable<String>(uniqueKey);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  TransactionsCompanion toCompanion(bool nullToAbsent) {
    return TransactionsCompanion(
      id: Value(id),
      amountPaise: Value(amountPaise),
      direction: Value(direction),
      type: Value(type),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      merchantId: merchantId == null && nullToAbsent
          ? const Value.absent()
          : Value(merchantId),
      accountId: accountId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountId),
      occurredAt: Value(occurredAt),
      tzOffset: Value(tzOffset),
      source: Value(source),
      upiRef: upiRef == null && nullToAbsent
          ? const Value.absent()
          : Value(upiRef),
      placeId: placeId == null && nullToAbsent
          ? const Value.absent()
          : Value(placeId),
      commitmentId: commitmentId == null && nullToAbsent
          ? const Value.absent()
          : Value(commitmentId),
      note: Value(note),
      status: Value(status),
      uniqueKey: uniqueKey == null && nullToAbsent
          ? const Value.absent()
          : Value(uniqueKey),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Tx.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Tx(
      id: serializer.fromJson<int>(json['id']),
      amountPaise: serializer.fromJson<int>(json['amountPaise']),
      direction: serializer.fromJson<String>(json['direction']),
      type: serializer.fromJson<String>(json['type']),
      categoryId: serializer.fromJson<int?>(json['categoryId']),
      merchantId: serializer.fromJson<int?>(json['merchantId']),
      accountId: serializer.fromJson<int?>(json['accountId']),
      occurredAt: serializer.fromJson<int>(json['occurredAt']),
      tzOffset: serializer.fromJson<int>(json['tzOffset']),
      source: serializer.fromJson<String>(json['source']),
      upiRef: serializer.fromJson<String?>(json['upiRef']),
      placeId: serializer.fromJson<int?>(json['placeId']),
      commitmentId: serializer.fromJson<int?>(json['commitmentId']),
      note: serializer.fromJson<String>(json['note']),
      status: serializer.fromJson<String>(json['status']),
      uniqueKey: serializer.fromJson<String?>(json['uniqueKey']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'amountPaise': serializer.toJson<int>(amountPaise),
      'direction': serializer.toJson<String>(direction),
      'type': serializer.toJson<String>(type),
      'categoryId': serializer.toJson<int?>(categoryId),
      'merchantId': serializer.toJson<int?>(merchantId),
      'accountId': serializer.toJson<int?>(accountId),
      'occurredAt': serializer.toJson<int>(occurredAt),
      'tzOffset': serializer.toJson<int>(tzOffset),
      'source': serializer.toJson<String>(source),
      'upiRef': serializer.toJson<String?>(upiRef),
      'placeId': serializer.toJson<int?>(placeId),
      'commitmentId': serializer.toJson<int?>(commitmentId),
      'note': serializer.toJson<String>(note),
      'status': serializer.toJson<String>(status),
      'uniqueKey': serializer.toJson<String?>(uniqueKey),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
    };
  }

  Tx copyWith({
    int? id,
    int? amountPaise,
    String? direction,
    String? type,
    Value<int?> categoryId = const Value.absent(),
    Value<int?> merchantId = const Value.absent(),
    Value<int?> accountId = const Value.absent(),
    int? occurredAt,
    int? tzOffset,
    String? source,
    Value<String?> upiRef = const Value.absent(),
    Value<int?> placeId = const Value.absent(),
    Value<int?> commitmentId = const Value.absent(),
    String? note,
    String? status,
    Value<String?> uniqueKey = const Value.absent(),
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
  }) => Tx(
    id: id ?? this.id,
    amountPaise: amountPaise ?? this.amountPaise,
    direction: direction ?? this.direction,
    type: type ?? this.type,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    merchantId: merchantId.present ? merchantId.value : this.merchantId,
    accountId: accountId.present ? accountId.value : this.accountId,
    occurredAt: occurredAt ?? this.occurredAt,
    tzOffset: tzOffset ?? this.tzOffset,
    source: source ?? this.source,
    upiRef: upiRef.present ? upiRef.value : this.upiRef,
    placeId: placeId.present ? placeId.value : this.placeId,
    commitmentId: commitmentId.present ? commitmentId.value : this.commitmentId,
    note: note ?? this.note,
    status: status ?? this.status,
    uniqueKey: uniqueKey.present ? uniqueKey.value : this.uniqueKey,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Tx copyWithCompanion(TransactionsCompanion data) {
    return Tx(
      id: data.id.present ? data.id.value : this.id,
      amountPaise: data.amountPaise.present
          ? data.amountPaise.value
          : this.amountPaise,
      direction: data.direction.present ? data.direction.value : this.direction,
      type: data.type.present ? data.type.value : this.type,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      merchantId: data.merchantId.present
          ? data.merchantId.value
          : this.merchantId,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      tzOffset: data.tzOffset.present ? data.tzOffset.value : this.tzOffset,
      source: data.source.present ? data.source.value : this.source,
      upiRef: data.upiRef.present ? data.upiRef.value : this.upiRef,
      placeId: data.placeId.present ? data.placeId.value : this.placeId,
      commitmentId: data.commitmentId.present
          ? data.commitmentId.value
          : this.commitmentId,
      note: data.note.present ? data.note.value : this.note,
      status: data.status.present ? data.status.value : this.status,
      uniqueKey: data.uniqueKey.present ? data.uniqueKey.value : this.uniqueKey,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Tx(')
          ..write('id: $id, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('direction: $direction, ')
          ..write('type: $type, ')
          ..write('categoryId: $categoryId, ')
          ..write('merchantId: $merchantId, ')
          ..write('accountId: $accountId, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('tzOffset: $tzOffset, ')
          ..write('source: $source, ')
          ..write('upiRef: $upiRef, ')
          ..write('placeId: $placeId, ')
          ..write('commitmentId: $commitmentId, ')
          ..write('note: $note, ')
          ..write('status: $status, ')
          ..write('uniqueKey: $uniqueKey, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    amountPaise,
    direction,
    type,
    categoryId,
    merchantId,
    accountId,
    occurredAt,
    tzOffset,
    source,
    upiRef,
    placeId,
    commitmentId,
    note,
    status,
    uniqueKey,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Tx &&
          other.id == this.id &&
          other.amountPaise == this.amountPaise &&
          other.direction == this.direction &&
          other.type == this.type &&
          other.categoryId == this.categoryId &&
          other.merchantId == this.merchantId &&
          other.accountId == this.accountId &&
          other.occurredAt == this.occurredAt &&
          other.tzOffset == this.tzOffset &&
          other.source == this.source &&
          other.upiRef == this.upiRef &&
          other.placeId == this.placeId &&
          other.commitmentId == this.commitmentId &&
          other.note == this.note &&
          other.status == this.status &&
          other.uniqueKey == this.uniqueKey &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class TransactionsCompanion extends UpdateCompanion<Tx> {
  final Value<int> id;
  final Value<int> amountPaise;
  final Value<String> direction;
  final Value<String> type;
  final Value<int?> categoryId;
  final Value<int?> merchantId;
  final Value<int?> accountId;
  final Value<int> occurredAt;
  final Value<int> tzOffset;
  final Value<String> source;
  final Value<String?> upiRef;
  final Value<int?> placeId;
  final Value<int?> commitmentId;
  final Value<String> note;
  final Value<String> status;
  final Value<String?> uniqueKey;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  const TransactionsCompanion({
    this.id = const Value.absent(),
    this.amountPaise = const Value.absent(),
    this.direction = const Value.absent(),
    this.type = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.merchantId = const Value.absent(),
    this.accountId = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.tzOffset = const Value.absent(),
    this.source = const Value.absent(),
    this.upiRef = const Value.absent(),
    this.placeId = const Value.absent(),
    this.commitmentId = const Value.absent(),
    this.note = const Value.absent(),
    this.status = const Value.absent(),
    this.uniqueKey = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
  });
  TransactionsCompanion.insert({
    this.id = const Value.absent(),
    required int amountPaise,
    required String direction,
    required String type,
    this.categoryId = const Value.absent(),
    this.merchantId = const Value.absent(),
    this.accountId = const Value.absent(),
    required int occurredAt,
    required int tzOffset,
    this.source = const Value.absent(),
    this.upiRef = const Value.absent(),
    this.placeId = const Value.absent(),
    this.commitmentId = const Value.absent(),
    this.note = const Value.absent(),
    this.status = const Value.absent(),
    this.uniqueKey = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
  }) : amountPaise = Value(amountPaise),
       direction = Value(direction),
       type = Value(type),
       occurredAt = Value(occurredAt),
       tzOffset = Value(tzOffset),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Tx> custom({
    Expression<int>? id,
    Expression<int>? amountPaise,
    Expression<String>? direction,
    Expression<String>? type,
    Expression<int>? categoryId,
    Expression<int>? merchantId,
    Expression<int>? accountId,
    Expression<int>? occurredAt,
    Expression<int>? tzOffset,
    Expression<String>? source,
    Expression<String>? upiRef,
    Expression<int>? placeId,
    Expression<int>? commitmentId,
    Expression<String>? note,
    Expression<String>? status,
    Expression<String>? uniqueKey,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (amountPaise != null) 'amount_paise': amountPaise,
      if (direction != null) 'direction': direction,
      if (type != null) 'type': type,
      if (categoryId != null) 'category_id': categoryId,
      if (merchantId != null) 'merchant_id': merchantId,
      if (accountId != null) 'account_id': accountId,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (tzOffset != null) 'tz_offset': tzOffset,
      if (source != null) 'source': source,
      if (upiRef != null) 'upi_ref': upiRef,
      if (placeId != null) 'place_id': placeId,
      if (commitmentId != null) 'commitment_id': commitmentId,
      if (note != null) 'note': note,
      if (status != null) 'status': status,
      if (uniqueKey != null) 'unique_key': uniqueKey,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
    });
  }

  TransactionsCompanion copyWith({
    Value<int>? id,
    Value<int>? amountPaise,
    Value<String>? direction,
    Value<String>? type,
    Value<int?>? categoryId,
    Value<int?>? merchantId,
    Value<int?>? accountId,
    Value<int>? occurredAt,
    Value<int>? tzOffset,
    Value<String>? source,
    Value<String?>? upiRef,
    Value<int?>? placeId,
    Value<int?>? commitmentId,
    Value<String>? note,
    Value<String>? status,
    Value<String?>? uniqueKey,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
  }) {
    return TransactionsCompanion(
      id: id ?? this.id,
      amountPaise: amountPaise ?? this.amountPaise,
      direction: direction ?? this.direction,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      merchantId: merchantId ?? this.merchantId,
      accountId: accountId ?? this.accountId,
      occurredAt: occurredAt ?? this.occurredAt,
      tzOffset: tzOffset ?? this.tzOffset,
      source: source ?? this.source,
      upiRef: upiRef ?? this.upiRef,
      placeId: placeId ?? this.placeId,
      commitmentId: commitmentId ?? this.commitmentId,
      note: note ?? this.note,
      status: status ?? this.status,
      uniqueKey: uniqueKey ?? this.uniqueKey,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (amountPaise.present) {
      map['amount_paise'] = Variable<int>(amountPaise.value);
    }
    if (direction.present) {
      map['direction'] = Variable<String>(direction.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (merchantId.present) {
      map['merchant_id'] = Variable<int>(merchantId.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<int>(accountId.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<int>(occurredAt.value);
    }
    if (tzOffset.present) {
      map['tz_offset'] = Variable<int>(tzOffset.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (upiRef.present) {
      map['upi_ref'] = Variable<String>(upiRef.value);
    }
    if (placeId.present) {
      map['place_id'] = Variable<int>(placeId.value);
    }
    if (commitmentId.present) {
      map['commitment_id'] = Variable<int>(commitmentId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (uniqueKey.present) {
      map['unique_key'] = Variable<String>(uniqueKey.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsCompanion(')
          ..write('id: $id, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('direction: $direction, ')
          ..write('type: $type, ')
          ..write('categoryId: $categoryId, ')
          ..write('merchantId: $merchantId, ')
          ..write('accountId: $accountId, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('tzOffset: $tzOffset, ')
          ..write('source: $source, ')
          ..write('upiRef: $upiRef, ')
          ..write('placeId: $placeId, ')
          ..write('commitmentId: $commitmentId, ')
          ..write('note: $note, ')
          ..write('status: $status, ')
          ..write('uniqueKey: $uniqueKey, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }
}

class $SplitItemsTable extends SplitItems
    with TableInfo<$SplitItemsTable, SplitItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SplitItemsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  @override
  late final GeneratedColumn<int> transactionId = GeneratedColumn<int>(
    'transaction_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountPaiseMeta = const VerificationMeta(
    'amountPaise',
  );
  @override
  late final GeneratedColumn<int> amountPaise = GeneratedColumn<int>(
    'amount_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    transactionId,
    categoryId,
    amountPaise,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'split_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<SplitItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transactionIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('amount_paise')) {
      context.handle(
        _amountPaiseMeta,
        amountPaise.isAcceptableOrUnknown(
          data['amount_paise']!,
          _amountPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountPaiseMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SplitItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SplitItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}transaction_id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      )!,
      amountPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_paise'],
      )!,
    );
  }

  @override
  $SplitItemsTable createAlias(String alias) {
    return $SplitItemsTable(attachedDatabase, alias);
  }
}

class SplitItem extends DataClass implements Insertable<SplitItem> {
  final int id;
  final int transactionId;
  final int categoryId;
  final int amountPaise;
  const SplitItem({
    required this.id,
    required this.transactionId,
    required this.categoryId,
    required this.amountPaise,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['transaction_id'] = Variable<int>(transactionId);
    map['category_id'] = Variable<int>(categoryId);
    map['amount_paise'] = Variable<int>(amountPaise);
    return map;
  }

  SplitItemsCompanion toCompanion(bool nullToAbsent) {
    return SplitItemsCompanion(
      id: Value(id),
      transactionId: Value(transactionId),
      categoryId: Value(categoryId),
      amountPaise: Value(amountPaise),
    );
  }

  factory SplitItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SplitItem(
      id: serializer.fromJson<int>(json['id']),
      transactionId: serializer.fromJson<int>(json['transactionId']),
      categoryId: serializer.fromJson<int>(json['categoryId']),
      amountPaise: serializer.fromJson<int>(json['amountPaise']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'transactionId': serializer.toJson<int>(transactionId),
      'categoryId': serializer.toJson<int>(categoryId),
      'amountPaise': serializer.toJson<int>(amountPaise),
    };
  }

  SplitItem copyWith({
    int? id,
    int? transactionId,
    int? categoryId,
    int? amountPaise,
  }) => SplitItem(
    id: id ?? this.id,
    transactionId: transactionId ?? this.transactionId,
    categoryId: categoryId ?? this.categoryId,
    amountPaise: amountPaise ?? this.amountPaise,
  );
  SplitItem copyWithCompanion(SplitItemsCompanion data) {
    return SplitItem(
      id: data.id.present ? data.id.value : this.id,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      amountPaise: data.amountPaise.present
          ? data.amountPaise.value
          : this.amountPaise,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SplitItem(')
          ..write('id: $id, ')
          ..write('transactionId: $transactionId, ')
          ..write('categoryId: $categoryId, ')
          ..write('amountPaise: $amountPaise')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, transactionId, categoryId, amountPaise);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SplitItem &&
          other.id == this.id &&
          other.transactionId == this.transactionId &&
          other.categoryId == this.categoryId &&
          other.amountPaise == this.amountPaise);
}

class SplitItemsCompanion extends UpdateCompanion<SplitItem> {
  final Value<int> id;
  final Value<int> transactionId;
  final Value<int> categoryId;
  final Value<int> amountPaise;
  const SplitItemsCompanion({
    this.id = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.amountPaise = const Value.absent(),
  });
  SplitItemsCompanion.insert({
    this.id = const Value.absent(),
    required int transactionId,
    required int categoryId,
    required int amountPaise,
  }) : transactionId = Value(transactionId),
       categoryId = Value(categoryId),
       amountPaise = Value(amountPaise);
  static Insertable<SplitItem> custom({
    Expression<int>? id,
    Expression<int>? transactionId,
    Expression<int>? categoryId,
    Expression<int>? amountPaise,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (transactionId != null) 'transaction_id': transactionId,
      if (categoryId != null) 'category_id': categoryId,
      if (amountPaise != null) 'amount_paise': amountPaise,
    });
  }

  SplitItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? transactionId,
    Value<int>? categoryId,
    Value<int>? amountPaise,
  }) {
    return SplitItemsCompanion(
      id: id ?? this.id,
      transactionId: transactionId ?? this.transactionId,
      categoryId: categoryId ?? this.categoryId,
      amountPaise: amountPaise ?? this.amountPaise,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<int>(transactionId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (amountPaise.present) {
      map['amount_paise'] = Variable<int>(amountPaise.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SplitItemsCompanion(')
          ..write('id: $id, ')
          ..write('transactionId: $transactionId, ')
          ..write('categoryId: $categoryId, ')
          ..write('amountPaise: $amountPaise')
          ..write(')'))
        .toString();
  }
}

class $MerchantsTable extends Merchants
    with TableInfo<$MerchantsTable, Merchant> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MerchantsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _aliasesMeta = const VerificationMeta(
    'aliases',
  );
  @override
  late final GeneratedColumn<String> aliases = GeneratedColumn<String>(
    'aliases',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _defaultCategoryIdMeta = const VerificationMeta(
    'defaultCategoryId',
  );
  @override
  late final GeneratedColumn<int> defaultCategoryId = GeneratedColumn<int>(
    'default_category_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _defaultPlaceIdMeta = const VerificationMeta(
    'defaultPlaceId',
  );
  @override
  late final GeneratedColumn<int> defaultPlaceId = GeneratedColumn<int>(
    'default_place_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isOnlineMeta = const VerificationMeta(
    'isOnline',
  );
  @override
  late final GeneratedColumn<bool> isOnline = GeneratedColumn<bool>(
    'is_online',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_online" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _confirmationsMeta = const VerificationMeta(
    'confirmations',
  );
  @override
  late final GeneratedColumn<int> confirmations = GeneratedColumn<int>(
    'confirmations',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _placeConfirmationsMeta =
      const VerificationMeta('placeConfirmations');
  @override
  late final GeneratedColumn<int> placeConfirmations = GeneratedColumn<int>(
    'place_confirmations',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    aliases,
    defaultCategoryId,
    defaultPlaceId,
    isOnline,
    confirmations,
    placeConfirmations,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'merchants';
  @override
  VerificationContext validateIntegrity(
    Insertable<Merchant> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('aliases')) {
      context.handle(
        _aliasesMeta,
        aliases.isAcceptableOrUnknown(data['aliases']!, _aliasesMeta),
      );
    }
    if (data.containsKey('default_category_id')) {
      context.handle(
        _defaultCategoryIdMeta,
        defaultCategoryId.isAcceptableOrUnknown(
          data['default_category_id']!,
          _defaultCategoryIdMeta,
        ),
      );
    }
    if (data.containsKey('default_place_id')) {
      context.handle(
        _defaultPlaceIdMeta,
        defaultPlaceId.isAcceptableOrUnknown(
          data['default_place_id']!,
          _defaultPlaceIdMeta,
        ),
      );
    }
    if (data.containsKey('is_online')) {
      context.handle(
        _isOnlineMeta,
        isOnline.isAcceptableOrUnknown(data['is_online']!, _isOnlineMeta),
      );
    }
    if (data.containsKey('confirmations')) {
      context.handle(
        _confirmationsMeta,
        confirmations.isAcceptableOrUnknown(
          data['confirmations']!,
          _confirmationsMeta,
        ),
      );
    }
    if (data.containsKey('place_confirmations')) {
      context.handle(
        _placeConfirmationsMeta,
        placeConfirmations.isAcceptableOrUnknown(
          data['place_confirmations']!,
          _placeConfirmationsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Merchant map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Merchant(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      aliases: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}aliases'],
      )!,
      defaultCategoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_category_id'],
      ),
      defaultPlaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_place_id'],
      ),
      isOnline: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_online'],
      )!,
      confirmations: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}confirmations'],
      )!,
      placeConfirmations: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}place_confirmations'],
      )!,
    );
  }

  @override
  $MerchantsTable createAlias(String alias) {
    return $MerchantsTable(attachedDatabase, alias);
  }
}

class Merchant extends DataClass implements Insertable<Merchant> {
  final int id;
  final String name;

  /// Lower-case alternative spellings, joined by '|'.
  final String aliases;
  final int? defaultCategoryId;
  final int? defaultPlaceId;
  final bool isOnline;
  final int confirmations;
  final int placeConfirmations;
  const Merchant({
    required this.id,
    required this.name,
    required this.aliases,
    this.defaultCategoryId,
    this.defaultPlaceId,
    required this.isOnline,
    required this.confirmations,
    required this.placeConfirmations,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['aliases'] = Variable<String>(aliases);
    if (!nullToAbsent || defaultCategoryId != null) {
      map['default_category_id'] = Variable<int>(defaultCategoryId);
    }
    if (!nullToAbsent || defaultPlaceId != null) {
      map['default_place_id'] = Variable<int>(defaultPlaceId);
    }
    map['is_online'] = Variable<bool>(isOnline);
    map['confirmations'] = Variable<int>(confirmations);
    map['place_confirmations'] = Variable<int>(placeConfirmations);
    return map;
  }

  MerchantsCompanion toCompanion(bool nullToAbsent) {
    return MerchantsCompanion(
      id: Value(id),
      name: Value(name),
      aliases: Value(aliases),
      defaultCategoryId: defaultCategoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultCategoryId),
      defaultPlaceId: defaultPlaceId == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultPlaceId),
      isOnline: Value(isOnline),
      confirmations: Value(confirmations),
      placeConfirmations: Value(placeConfirmations),
    );
  }

  factory Merchant.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Merchant(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      aliases: serializer.fromJson<String>(json['aliases']),
      defaultCategoryId: serializer.fromJson<int?>(json['defaultCategoryId']),
      defaultPlaceId: serializer.fromJson<int?>(json['defaultPlaceId']),
      isOnline: serializer.fromJson<bool>(json['isOnline']),
      confirmations: serializer.fromJson<int>(json['confirmations']),
      placeConfirmations: serializer.fromJson<int>(json['placeConfirmations']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'aliases': serializer.toJson<String>(aliases),
      'defaultCategoryId': serializer.toJson<int?>(defaultCategoryId),
      'defaultPlaceId': serializer.toJson<int?>(defaultPlaceId),
      'isOnline': serializer.toJson<bool>(isOnline),
      'confirmations': serializer.toJson<int>(confirmations),
      'placeConfirmations': serializer.toJson<int>(placeConfirmations),
    };
  }

  Merchant copyWith({
    int? id,
    String? name,
    String? aliases,
    Value<int?> defaultCategoryId = const Value.absent(),
    Value<int?> defaultPlaceId = const Value.absent(),
    bool? isOnline,
    int? confirmations,
    int? placeConfirmations,
  }) => Merchant(
    id: id ?? this.id,
    name: name ?? this.name,
    aliases: aliases ?? this.aliases,
    defaultCategoryId: defaultCategoryId.present
        ? defaultCategoryId.value
        : this.defaultCategoryId,
    defaultPlaceId: defaultPlaceId.present
        ? defaultPlaceId.value
        : this.defaultPlaceId,
    isOnline: isOnline ?? this.isOnline,
    confirmations: confirmations ?? this.confirmations,
    placeConfirmations: placeConfirmations ?? this.placeConfirmations,
  );
  Merchant copyWithCompanion(MerchantsCompanion data) {
    return Merchant(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      aliases: data.aliases.present ? data.aliases.value : this.aliases,
      defaultCategoryId: data.defaultCategoryId.present
          ? data.defaultCategoryId.value
          : this.defaultCategoryId,
      defaultPlaceId: data.defaultPlaceId.present
          ? data.defaultPlaceId.value
          : this.defaultPlaceId,
      isOnline: data.isOnline.present ? data.isOnline.value : this.isOnline,
      confirmations: data.confirmations.present
          ? data.confirmations.value
          : this.confirmations,
      placeConfirmations: data.placeConfirmations.present
          ? data.placeConfirmations.value
          : this.placeConfirmations,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Merchant(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('aliases: $aliases, ')
          ..write('defaultCategoryId: $defaultCategoryId, ')
          ..write('defaultPlaceId: $defaultPlaceId, ')
          ..write('isOnline: $isOnline, ')
          ..write('confirmations: $confirmations, ')
          ..write('placeConfirmations: $placeConfirmations')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    aliases,
    defaultCategoryId,
    defaultPlaceId,
    isOnline,
    confirmations,
    placeConfirmations,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Merchant &&
          other.id == this.id &&
          other.name == this.name &&
          other.aliases == this.aliases &&
          other.defaultCategoryId == this.defaultCategoryId &&
          other.defaultPlaceId == this.defaultPlaceId &&
          other.isOnline == this.isOnline &&
          other.confirmations == this.confirmations &&
          other.placeConfirmations == this.placeConfirmations);
}

class MerchantsCompanion extends UpdateCompanion<Merchant> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> aliases;
  final Value<int?> defaultCategoryId;
  final Value<int?> defaultPlaceId;
  final Value<bool> isOnline;
  final Value<int> confirmations;
  final Value<int> placeConfirmations;
  const MerchantsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.aliases = const Value.absent(),
    this.defaultCategoryId = const Value.absent(),
    this.defaultPlaceId = const Value.absent(),
    this.isOnline = const Value.absent(),
    this.confirmations = const Value.absent(),
    this.placeConfirmations = const Value.absent(),
  });
  MerchantsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.aliases = const Value.absent(),
    this.defaultCategoryId = const Value.absent(),
    this.defaultPlaceId = const Value.absent(),
    this.isOnline = const Value.absent(),
    this.confirmations = const Value.absent(),
    this.placeConfirmations = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Merchant> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? aliases,
    Expression<int>? defaultCategoryId,
    Expression<int>? defaultPlaceId,
    Expression<bool>? isOnline,
    Expression<int>? confirmations,
    Expression<int>? placeConfirmations,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (aliases != null) 'aliases': aliases,
      if (defaultCategoryId != null) 'default_category_id': defaultCategoryId,
      if (defaultPlaceId != null) 'default_place_id': defaultPlaceId,
      if (isOnline != null) 'is_online': isOnline,
      if (confirmations != null) 'confirmations': confirmations,
      if (placeConfirmations != null) 'place_confirmations': placeConfirmations,
    });
  }

  MerchantsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? aliases,
    Value<int?>? defaultCategoryId,
    Value<int?>? defaultPlaceId,
    Value<bool>? isOnline,
    Value<int>? confirmations,
    Value<int>? placeConfirmations,
  }) {
    return MerchantsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      aliases: aliases ?? this.aliases,
      defaultCategoryId: defaultCategoryId ?? this.defaultCategoryId,
      defaultPlaceId: defaultPlaceId ?? this.defaultPlaceId,
      isOnline: isOnline ?? this.isOnline,
      confirmations: confirmations ?? this.confirmations,
      placeConfirmations: placeConfirmations ?? this.placeConfirmations,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (aliases.present) {
      map['aliases'] = Variable<String>(aliases.value);
    }
    if (defaultCategoryId.present) {
      map['default_category_id'] = Variable<int>(defaultCategoryId.value);
    }
    if (defaultPlaceId.present) {
      map['default_place_id'] = Variable<int>(defaultPlaceId.value);
    }
    if (isOnline.present) {
      map['is_online'] = Variable<bool>(isOnline.value);
    }
    if (confirmations.present) {
      map['confirmations'] = Variable<int>(confirmations.value);
    }
    if (placeConfirmations.present) {
      map['place_confirmations'] = Variable<int>(placeConfirmations.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MerchantsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('aliases: $aliases, ')
          ..write('defaultCategoryId: $defaultCategoryId, ')
          ..write('defaultPlaceId: $defaultPlaceId, ')
          ..write('isOnline: $isOnline, ')
          ..write('confirmations: $confirmations, ')
          ..write('placeConfirmations: $placeConfirmations')
          ..write(')'))
        .toString();
  }
}

class $PlacesTable extends Places with TableInfo<$PlacesTable, Place> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlacesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lngMeta = const VerificationMeta('lng');
  @override
  late final GeneratedColumn<double> lng = GeneratedColumn<double>(
    'lng',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accuracyMeta = const VerificationMeta(
    'accuracy',
  );
  @override
  late final GeneratedColumn<double> accuracy = GeneratedColumn<double>(
    'accuracy',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _districtCodeMeta = const VerificationMeta(
    'districtCode',
  );
  @override
  late final GeneratedColumn<String> districtCode = GeneratedColumn<String>(
    'district_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stateCodeMeta = const VerificationMeta(
    'stateCode',
  );
  @override
  late final GeneratedColumn<String> stateCode = GeneratedColumn<String>(
    'state_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hexIdMeta = const VerificationMeta('hexId');
  @override
  late final GeneratedColumn<String> hexId = GeneratedColumn<String>(
    'hex_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    lat,
    lng,
    accuracy,
    label,
    districtCode,
    stateCode,
    hexId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'places';
  @override
  VerificationContext validateIntegrity(
    Insertable<Place> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    } else if (isInserting) {
      context.missing(_latMeta);
    }
    if (data.containsKey('lng')) {
      context.handle(
        _lngMeta,
        lng.isAcceptableOrUnknown(data['lng']!, _lngMeta),
      );
    } else if (isInserting) {
      context.missing(_lngMeta);
    }
    if (data.containsKey('accuracy')) {
      context.handle(
        _accuracyMeta,
        accuracy.isAcceptableOrUnknown(data['accuracy']!, _accuracyMeta),
      );
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('district_code')) {
      context.handle(
        _districtCodeMeta,
        districtCode.isAcceptableOrUnknown(
          data['district_code']!,
          _districtCodeMeta,
        ),
      );
    }
    if (data.containsKey('state_code')) {
      context.handle(
        _stateCodeMeta,
        stateCode.isAcceptableOrUnknown(data['state_code']!, _stateCodeMeta),
      );
    }
    if (data.containsKey('hex_id')) {
      context.handle(
        _hexIdMeta,
        hexId.isAcceptableOrUnknown(data['hex_id']!, _hexIdMeta),
      );
    } else if (isInserting) {
      context.missing(_hexIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Place map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Place(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      )!,
      lng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lng'],
      )!,
      accuracy: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}accuracy'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      districtCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}district_code'],
      ),
      stateCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state_code'],
      ),
      hexId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hex_id'],
      )!,
    );
  }

  @override
  $PlacesTable createAlias(String alias) {
    return $PlacesTable(attachedDatabase, alias);
  }
}

class Place extends DataClass implements Insertable<Place> {
  final int id;
  final double lat;
  final double lng;
  final double accuracy;
  final String label;
  final String? districtCode;
  final String? stateCode;
  final String hexId;
  const Place({
    required this.id,
    required this.lat,
    required this.lng,
    required this.accuracy,
    required this.label,
    this.districtCode,
    this.stateCode,
    required this.hexId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['lat'] = Variable<double>(lat);
    map['lng'] = Variable<double>(lng);
    map['accuracy'] = Variable<double>(accuracy);
    map['label'] = Variable<String>(label);
    if (!nullToAbsent || districtCode != null) {
      map['district_code'] = Variable<String>(districtCode);
    }
    if (!nullToAbsent || stateCode != null) {
      map['state_code'] = Variable<String>(stateCode);
    }
    map['hex_id'] = Variable<String>(hexId);
    return map;
  }

  PlacesCompanion toCompanion(bool nullToAbsent) {
    return PlacesCompanion(
      id: Value(id),
      lat: Value(lat),
      lng: Value(lng),
      accuracy: Value(accuracy),
      label: Value(label),
      districtCode: districtCode == null && nullToAbsent
          ? const Value.absent()
          : Value(districtCode),
      stateCode: stateCode == null && nullToAbsent
          ? const Value.absent()
          : Value(stateCode),
      hexId: Value(hexId),
    );
  }

  factory Place.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Place(
      id: serializer.fromJson<int>(json['id']),
      lat: serializer.fromJson<double>(json['lat']),
      lng: serializer.fromJson<double>(json['lng']),
      accuracy: serializer.fromJson<double>(json['accuracy']),
      label: serializer.fromJson<String>(json['label']),
      districtCode: serializer.fromJson<String?>(json['districtCode']),
      stateCode: serializer.fromJson<String?>(json['stateCode']),
      hexId: serializer.fromJson<String>(json['hexId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'lat': serializer.toJson<double>(lat),
      'lng': serializer.toJson<double>(lng),
      'accuracy': serializer.toJson<double>(accuracy),
      'label': serializer.toJson<String>(label),
      'districtCode': serializer.toJson<String?>(districtCode),
      'stateCode': serializer.toJson<String?>(stateCode),
      'hexId': serializer.toJson<String>(hexId),
    };
  }

  Place copyWith({
    int? id,
    double? lat,
    double? lng,
    double? accuracy,
    String? label,
    Value<String?> districtCode = const Value.absent(),
    Value<String?> stateCode = const Value.absent(),
    String? hexId,
  }) => Place(
    id: id ?? this.id,
    lat: lat ?? this.lat,
    lng: lng ?? this.lng,
    accuracy: accuracy ?? this.accuracy,
    label: label ?? this.label,
    districtCode: districtCode.present ? districtCode.value : this.districtCode,
    stateCode: stateCode.present ? stateCode.value : this.stateCode,
    hexId: hexId ?? this.hexId,
  );
  Place copyWithCompanion(PlacesCompanion data) {
    return Place(
      id: data.id.present ? data.id.value : this.id,
      lat: data.lat.present ? data.lat.value : this.lat,
      lng: data.lng.present ? data.lng.value : this.lng,
      accuracy: data.accuracy.present ? data.accuracy.value : this.accuracy,
      label: data.label.present ? data.label.value : this.label,
      districtCode: data.districtCode.present
          ? data.districtCode.value
          : this.districtCode,
      stateCode: data.stateCode.present ? data.stateCode.value : this.stateCode,
      hexId: data.hexId.present ? data.hexId.value : this.hexId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Place(')
          ..write('id: $id, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('accuracy: $accuracy, ')
          ..write('label: $label, ')
          ..write('districtCode: $districtCode, ')
          ..write('stateCode: $stateCode, ')
          ..write('hexId: $hexId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    lat,
    lng,
    accuracy,
    label,
    districtCode,
    stateCode,
    hexId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Place &&
          other.id == this.id &&
          other.lat == this.lat &&
          other.lng == this.lng &&
          other.accuracy == this.accuracy &&
          other.label == this.label &&
          other.districtCode == this.districtCode &&
          other.stateCode == this.stateCode &&
          other.hexId == this.hexId);
}

class PlacesCompanion extends UpdateCompanion<Place> {
  final Value<int> id;
  final Value<double> lat;
  final Value<double> lng;
  final Value<double> accuracy;
  final Value<String> label;
  final Value<String?> districtCode;
  final Value<String?> stateCode;
  final Value<String> hexId;
  const PlacesCompanion({
    this.id = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.accuracy = const Value.absent(),
    this.label = const Value.absent(),
    this.districtCode = const Value.absent(),
    this.stateCode = const Value.absent(),
    this.hexId = const Value.absent(),
  });
  PlacesCompanion.insert({
    this.id = const Value.absent(),
    required double lat,
    required double lng,
    this.accuracy = const Value.absent(),
    this.label = const Value.absent(),
    this.districtCode = const Value.absent(),
    this.stateCode = const Value.absent(),
    required String hexId,
  }) : lat = Value(lat),
       lng = Value(lng),
       hexId = Value(hexId);
  static Insertable<Place> custom({
    Expression<int>? id,
    Expression<double>? lat,
    Expression<double>? lng,
    Expression<double>? accuracy,
    Expression<String>? label,
    Expression<String>? districtCode,
    Expression<String>? stateCode,
    Expression<String>? hexId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (accuracy != null) 'accuracy': accuracy,
      if (label != null) 'label': label,
      if (districtCode != null) 'district_code': districtCode,
      if (stateCode != null) 'state_code': stateCode,
      if (hexId != null) 'hex_id': hexId,
    });
  }

  PlacesCompanion copyWith({
    Value<int>? id,
    Value<double>? lat,
    Value<double>? lng,
    Value<double>? accuracy,
    Value<String>? label,
    Value<String?>? districtCode,
    Value<String?>? stateCode,
    Value<String>? hexId,
  }) {
    return PlacesCompanion(
      id: id ?? this.id,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      accuracy: accuracy ?? this.accuracy,
      label: label ?? this.label,
      districtCode: districtCode ?? this.districtCode,
      stateCode: stateCode ?? this.stateCode,
      hexId: hexId ?? this.hexId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lng.present) {
      map['lng'] = Variable<double>(lng.value);
    }
    if (accuracy.present) {
      map['accuracy'] = Variable<double>(accuracy.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (districtCode.present) {
      map['district_code'] = Variable<String>(districtCode.value);
    }
    if (stateCode.present) {
      map['state_code'] = Variable<String>(stateCode.value);
    }
    if (hexId.present) {
      map['hex_id'] = Variable<String>(hexId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlacesCompanion(')
          ..write('id: $id, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('accuracy: $accuracy, ')
          ..write('label: $label, ')
          ..write('districtCode: $districtCode, ')
          ..write('stateCode: $stateCode, ')
          ..write('hexId: $hexId')
          ..write(')'))
        .toString();
  }
}

class $AccountsTable extends Accounts with TableInfo<$AccountsTable, Account> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastDigitsMeta = const VerificationMeta(
    'lastDigits',
  );
  @override
  late final GeneratedColumn<String> lastDigits = GeneratedColumn<String>(
    'last_digits',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [id, label, kind, lastDigits];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Account> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('last_digits')) {
      context.handle(
        _lastDigitsMeta,
        lastDigits.isAcceptableOrUnknown(data['last_digits']!, _lastDigitsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Account map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Account(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      lastDigits: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_digits'],
      )!,
    );
  }

  @override
  $AccountsTable createAlias(String alias) {
    return $AccountsTable(attachedDatabase, alias);
  }
}

class Account extends DataClass implements Insertable<Account> {
  final int id;
  final String label;

  /// bank, card, wallet, cash.
  final String kind;
  final String lastDigits;
  const Account({
    required this.id,
    required this.label,
    required this.kind,
    required this.lastDigits,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['label'] = Variable<String>(label);
    map['kind'] = Variable<String>(kind);
    map['last_digits'] = Variable<String>(lastDigits);
    return map;
  }

  AccountsCompanion toCompanion(bool nullToAbsent) {
    return AccountsCompanion(
      id: Value(id),
      label: Value(label),
      kind: Value(kind),
      lastDigits: Value(lastDigits),
    );
  }

  factory Account.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Account(
      id: serializer.fromJson<int>(json['id']),
      label: serializer.fromJson<String>(json['label']),
      kind: serializer.fromJson<String>(json['kind']),
      lastDigits: serializer.fromJson<String>(json['lastDigits']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'label': serializer.toJson<String>(label),
      'kind': serializer.toJson<String>(kind),
      'lastDigits': serializer.toJson<String>(lastDigits),
    };
  }

  Account copyWith({
    int? id,
    String? label,
    String? kind,
    String? lastDigits,
  }) => Account(
    id: id ?? this.id,
    label: label ?? this.label,
    kind: kind ?? this.kind,
    lastDigits: lastDigits ?? this.lastDigits,
  );
  Account copyWithCompanion(AccountsCompanion data) {
    return Account(
      id: data.id.present ? data.id.value : this.id,
      label: data.label.present ? data.label.value : this.label,
      kind: data.kind.present ? data.kind.value : this.kind,
      lastDigits: data.lastDigits.present
          ? data.lastDigits.value
          : this.lastDigits,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Account(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('kind: $kind, ')
          ..write('lastDigits: $lastDigits')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, label, kind, lastDigits);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Account &&
          other.id == this.id &&
          other.label == this.label &&
          other.kind == this.kind &&
          other.lastDigits == this.lastDigits);
}

class AccountsCompanion extends UpdateCompanion<Account> {
  final Value<int> id;
  final Value<String> label;
  final Value<String> kind;
  final Value<String> lastDigits;
  const AccountsCompanion({
    this.id = const Value.absent(),
    this.label = const Value.absent(),
    this.kind = const Value.absent(),
    this.lastDigits = const Value.absent(),
  });
  AccountsCompanion.insert({
    this.id = const Value.absent(),
    required String label,
    required String kind,
    this.lastDigits = const Value.absent(),
  }) : label = Value(label),
       kind = Value(kind);
  static Insertable<Account> custom({
    Expression<int>? id,
    Expression<String>? label,
    Expression<String>? kind,
    Expression<String>? lastDigits,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (label != null) 'label': label,
      if (kind != null) 'kind': kind,
      if (lastDigits != null) 'last_digits': lastDigits,
    });
  }

  AccountsCompanion copyWith({
    Value<int>? id,
    Value<String>? label,
    Value<String>? kind,
    Value<String>? lastDigits,
  }) {
    return AccountsCompanion(
      id: id ?? this.id,
      label: label ?? this.label,
      kind: kind ?? this.kind,
      lastDigits: lastDigits ?? this.lastDigits,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (lastDigits.present) {
      map['last_digits'] = Variable<String>(lastDigits.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountsCompanion(')
          ..write('id: $id, ')
          ..write('label: $label, ')
          ..write('kind: $kind, ')
          ..write('lastDigits: $lastDigits')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, Category> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creatureIdMeta = const VerificationMeta(
    'creatureId',
  );
  @override
  late final GeneratedColumn<String> creatureId = GeneratedColumn<String>(
    'creature_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creatureNameMeta = const VerificationMeta(
    'creatureName',
  );
  @override
  late final GeneratedColumn<String> creatureName = GeneratedColumn<String>(
    'creature_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _planPaiseMeta = const VerificationMeta(
    'planPaise',
  );
  @override
  late final GeneratedColumn<int> planPaise = GeneratedColumn<int>(
    'plan_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _colourMeta = const VerificationMeta('colour');
  @override
  late final GeneratedColumn<int> colour = GeneratedColumn<int>(
    'colour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<int> sort = GeneratedColumn<int>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _adoptedMeta = const VerificationMeta(
    'adopted',
  );
  @override
  late final GeneratedColumn<bool> adopted = GeneratedColumn<bool>(
    'adopted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("adopted" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _customMeta = const VerificationMeta('custom');
  @override
  late final GeneratedColumn<bool> custom = GeneratedColumn<bool>(
    'custom',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("custom" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    creatureId,
    creatureName,
    planPaise,
    colour,
    sort,
    adopted,
    custom,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<Category> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('creature_id')) {
      context.handle(
        _creatureIdMeta,
        creatureId.isAcceptableOrUnknown(data['creature_id']!, _creatureIdMeta),
      );
    } else if (isInserting) {
      context.missing(_creatureIdMeta);
    }
    if (data.containsKey('creature_name')) {
      context.handle(
        _creatureNameMeta,
        creatureName.isAcceptableOrUnknown(
          data['creature_name']!,
          _creatureNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_creatureNameMeta);
    }
    if (data.containsKey('plan_paise')) {
      context.handle(
        _planPaiseMeta,
        planPaise.isAcceptableOrUnknown(data['plan_paise']!, _planPaiseMeta),
      );
    }
    if (data.containsKey('colour')) {
      context.handle(
        _colourMeta,
        colour.isAcceptableOrUnknown(data['colour']!, _colourMeta),
      );
    } else if (isInserting) {
      context.missing(_colourMeta);
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    } else if (isInserting) {
      context.missing(_sortMeta);
    }
    if (data.containsKey('adopted')) {
      context.handle(
        _adoptedMeta,
        adopted.isAcceptableOrUnknown(data['adopted']!, _adoptedMeta),
      );
    }
    if (data.containsKey('custom')) {
      context.handle(
        _customMeta,
        custom.isAcceptableOrUnknown(data['custom']!, _customMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Category map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Category(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      creatureId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}creature_id'],
      )!,
      creatureName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}creature_name'],
      )!,
      planPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}plan_paise'],
      )!,
      colour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}colour'],
      )!,
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort'],
      )!,
      adopted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}adopted'],
      )!,
      custom: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}custom'],
      )!,
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class Category extends DataClass implements Insertable<Category> {
  final int id;
  final String name;

  /// Sprite name of the creature.
  final String creatureId;
  final String creatureName;
  final int planPaise;
  final int colour;
  final int sort;
  final bool adopted;
  final bool custom;
  const Category({
    required this.id,
    required this.name,
    required this.creatureId,
    required this.creatureName,
    required this.planPaise,
    required this.colour,
    required this.sort,
    required this.adopted,
    required this.custom,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['creature_id'] = Variable<String>(creatureId);
    map['creature_name'] = Variable<String>(creatureName);
    map['plan_paise'] = Variable<int>(planPaise);
    map['colour'] = Variable<int>(colour);
    map['sort'] = Variable<int>(sort);
    map['adopted'] = Variable<bool>(adopted);
    map['custom'] = Variable<bool>(custom);
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      name: Value(name),
      creatureId: Value(creatureId),
      creatureName: Value(creatureName),
      planPaise: Value(planPaise),
      colour: Value(colour),
      sort: Value(sort),
      adopted: Value(adopted),
      custom: Value(custom),
    );
  }

  factory Category.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Category(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      creatureId: serializer.fromJson<String>(json['creatureId']),
      creatureName: serializer.fromJson<String>(json['creatureName']),
      planPaise: serializer.fromJson<int>(json['planPaise']),
      colour: serializer.fromJson<int>(json['colour']),
      sort: serializer.fromJson<int>(json['sort']),
      adopted: serializer.fromJson<bool>(json['adopted']),
      custom: serializer.fromJson<bool>(json['custom']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'creatureId': serializer.toJson<String>(creatureId),
      'creatureName': serializer.toJson<String>(creatureName),
      'planPaise': serializer.toJson<int>(planPaise),
      'colour': serializer.toJson<int>(colour),
      'sort': serializer.toJson<int>(sort),
      'adopted': serializer.toJson<bool>(adopted),
      'custom': serializer.toJson<bool>(custom),
    };
  }

  Category copyWith({
    int? id,
    String? name,
    String? creatureId,
    String? creatureName,
    int? planPaise,
    int? colour,
    int? sort,
    bool? adopted,
    bool? custom,
  }) => Category(
    id: id ?? this.id,
    name: name ?? this.name,
    creatureId: creatureId ?? this.creatureId,
    creatureName: creatureName ?? this.creatureName,
    planPaise: planPaise ?? this.planPaise,
    colour: colour ?? this.colour,
    sort: sort ?? this.sort,
    adopted: adopted ?? this.adopted,
    custom: custom ?? this.custom,
  );
  Category copyWithCompanion(CategoriesCompanion data) {
    return Category(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      creatureId: data.creatureId.present
          ? data.creatureId.value
          : this.creatureId,
      creatureName: data.creatureName.present
          ? data.creatureName.value
          : this.creatureName,
      planPaise: data.planPaise.present ? data.planPaise.value : this.planPaise,
      colour: data.colour.present ? data.colour.value : this.colour,
      sort: data.sort.present ? data.sort.value : this.sort,
      adopted: data.adopted.present ? data.adopted.value : this.adopted,
      custom: data.custom.present ? data.custom.value : this.custom,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Category(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('creatureId: $creatureId, ')
          ..write('creatureName: $creatureName, ')
          ..write('planPaise: $planPaise, ')
          ..write('colour: $colour, ')
          ..write('sort: $sort, ')
          ..write('adopted: $adopted, ')
          ..write('custom: $custom')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    creatureId,
    creatureName,
    planPaise,
    colour,
    sort,
    adopted,
    custom,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Category &&
          other.id == this.id &&
          other.name == this.name &&
          other.creatureId == this.creatureId &&
          other.creatureName == this.creatureName &&
          other.planPaise == this.planPaise &&
          other.colour == this.colour &&
          other.sort == this.sort &&
          other.adopted == this.adopted &&
          other.custom == this.custom);
}

class CategoriesCompanion extends UpdateCompanion<Category> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> creatureId;
  final Value<String> creatureName;
  final Value<int> planPaise;
  final Value<int> colour;
  final Value<int> sort;
  final Value<bool> adopted;
  final Value<bool> custom;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.creatureId = const Value.absent(),
    this.creatureName = const Value.absent(),
    this.planPaise = const Value.absent(),
    this.colour = const Value.absent(),
    this.sort = const Value.absent(),
    this.adopted = const Value.absent(),
    this.custom = const Value.absent(),
  });
  CategoriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String creatureId,
    required String creatureName,
    this.planPaise = const Value.absent(),
    required int colour,
    required int sort,
    this.adopted = const Value.absent(),
    this.custom = const Value.absent(),
  }) : name = Value(name),
       creatureId = Value(creatureId),
       creatureName = Value(creatureName),
       colour = Value(colour),
       sort = Value(sort);
  static Insertable<Category> createCustom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? creatureId,
    Expression<String>? creatureName,
    Expression<int>? planPaise,
    Expression<int>? colour,
    Expression<int>? sort,
    Expression<bool>? adopted,
    Expression<bool>? custom,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (creatureId != null) 'creature_id': creatureId,
      if (creatureName != null) 'creature_name': creatureName,
      if (planPaise != null) 'plan_paise': planPaise,
      if (colour != null) 'colour': colour,
      if (sort != null) 'sort': sort,
      if (adopted != null) 'adopted': adopted,
      if (custom != null) 'custom': custom,
    });
  }

  CategoriesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? creatureId,
    Value<String>? creatureName,
    Value<int>? planPaise,
    Value<int>? colour,
    Value<int>? sort,
    Value<bool>? adopted,
    Value<bool>? custom,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      creatureId: creatureId ?? this.creatureId,
      creatureName: creatureName ?? this.creatureName,
      planPaise: planPaise ?? this.planPaise,
      colour: colour ?? this.colour,
      sort: sort ?? this.sort,
      adopted: adopted ?? this.adopted,
      custom: custom ?? this.custom,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (creatureId.present) {
      map['creature_id'] = Variable<String>(creatureId.value);
    }
    if (creatureName.present) {
      map['creature_name'] = Variable<String>(creatureName.value);
    }
    if (planPaise.present) {
      map['plan_paise'] = Variable<int>(planPaise.value);
    }
    if (colour.present) {
      map['colour'] = Variable<int>(colour.value);
    }
    if (sort.present) {
      map['sort'] = Variable<int>(sort.value);
    }
    if (adopted.present) {
      map['adopted'] = Variable<bool>(adopted.value);
    }
    if (custom.present) {
      map['custom'] = Variable<bool>(custom.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('creatureId: $creatureId, ')
          ..write('creatureName: $creatureName, ')
          ..write('planPaise: $planPaise, ')
          ..write('colour: $colour, ')
          ..write('sort: $sort, ')
          ..write('adopted: $adopted, ')
          ..write('custom: $custom')
          ..write(')'))
        .toString();
  }
}

class $CommitmentsTable extends Commitments
    with TableInfo<$CommitmentsTable, Commitment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CommitmentsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountPaiseMeta = const VerificationMeta(
    'amountPaise',
  );
  @override
  late final GeneratedColumn<int> amountPaise = GeneratedColumn<int>(
    'amount_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueRuleMeta = const VerificationMeta(
    'dueRule',
  );
  @override
  late final GeneratedColumn<String> dueRule = GeneratedColumn<String>(
    'due_rule',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDayMeta = const VerificationMeta(
    'startDay',
  );
  @override
  late final GeneratedColumn<int> startDay = GeneratedColumn<int>(
    'start_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDayMeta = const VerificationMeta('endDay');
  @override
  late final GeneratedColumn<int> endDay = GeneratedColumn<int>(
    'end_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _principalPaiseMeta = const VerificationMeta(
    'principalPaise',
  );
  @override
  late final GeneratedColumn<int> principalPaise = GeneratedColumn<int>(
    'principal_paise',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rateBpMeta = const VerificationMeta('rateBp');
  @override
  late final GeneratedColumn<int> rateBp = GeneratedColumn<int>(
    'rate_bp',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _outstandingPaiseMeta = const VerificationMeta(
    'outstandingPaise',
  );
  @override
  late final GeneratedColumn<int> outstandingPaise = GeneratedColumn<int>(
    'outstanding_paise',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _outstandingDayMeta = const VerificationMeta(
    'outstandingDay',
  );
  @override
  late final GeneratedColumn<int> outstandingDay = GeneratedColumn<int>(
    'outstanding_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('item'),
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    name,
    amountPaise,
    dueRule,
    startDay,
    endDay,
    principalPaise,
    rateBp,
    outstandingPaise,
    outstandingDay,
    categoryId,
    model,
    active,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'commitments';
  @override
  VerificationContext validateIntegrity(
    Insertable<Commitment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('amount_paise')) {
      context.handle(
        _amountPaiseMeta,
        amountPaise.isAcceptableOrUnknown(
          data['amount_paise']!,
          _amountPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountPaiseMeta);
    }
    if (data.containsKey('due_rule')) {
      context.handle(
        _dueRuleMeta,
        dueRule.isAcceptableOrUnknown(data['due_rule']!, _dueRuleMeta),
      );
    } else if (isInserting) {
      context.missing(_dueRuleMeta);
    }
    if (data.containsKey('start_day')) {
      context.handle(
        _startDayMeta,
        startDay.isAcceptableOrUnknown(data['start_day']!, _startDayMeta),
      );
    } else if (isInserting) {
      context.missing(_startDayMeta);
    }
    if (data.containsKey('end_day')) {
      context.handle(
        _endDayMeta,
        endDay.isAcceptableOrUnknown(data['end_day']!, _endDayMeta),
      );
    }
    if (data.containsKey('principal_paise')) {
      context.handle(
        _principalPaiseMeta,
        principalPaise.isAcceptableOrUnknown(
          data['principal_paise']!,
          _principalPaiseMeta,
        ),
      );
    }
    if (data.containsKey('rate_bp')) {
      context.handle(
        _rateBpMeta,
        rateBp.isAcceptableOrUnknown(data['rate_bp']!, _rateBpMeta),
      );
    }
    if (data.containsKey('outstanding_paise')) {
      context.handle(
        _outstandingPaiseMeta,
        outstandingPaise.isAcceptableOrUnknown(
          data['outstanding_paise']!,
          _outstandingPaiseMeta,
        ),
      );
    }
    if (data.containsKey('outstanding_day')) {
      context.handle(
        _outstandingDayMeta,
        outstandingDay.isAcceptableOrUnknown(
          data['outstanding_day']!,
          _outstandingDayMeta,
        ),
      );
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('model')) {
      context.handle(
        _modelMeta,
        model.isAcceptableOrUnknown(data['model']!, _modelMeta),
      );
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Commitment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Commitment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      amountPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_paise'],
      )!,
      dueRule: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}due_rule'],
      )!,
      startDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_day'],
      )!,
      endDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_day'],
      ),
      principalPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}principal_paise'],
      ),
      rateBp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rate_bp'],
      ),
      outstandingPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}outstanding_paise'],
      ),
      outstandingDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}outstanding_day'],
      ),
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      ),
      model: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model'],
      )!,
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
    );
  }

  @override
  $CommitmentsTable createAlias(String alias) {
    return $CommitmentsTable(attachedDatabase, alias);
  }
}

class Commitment extends DataClass implements Insertable<Commitment> {
  final int id;

  /// emi, bill, subscription.
  final String kind;
  final String name;
  final int amountPaise;

  /// 'monthly:D' or 'yearly:M-D'.
  final String dueRule;

  /// Days since 1970-01-01.
  final int startDay;
  final int? endDay;
  final int? principalPaise;

  /// Hundredths of a percent: 975 is 9.75% a year.
  final int? rateBp;
  final int? outstandingPaise;

  /// Day on which [outstandingPaise] was true.
  final int? outstandingDay;
  final int? categoryId;

  /// scooter, car, item.
  final String model;
  final bool active;
  const Commitment({
    required this.id,
    required this.kind,
    required this.name,
    required this.amountPaise,
    required this.dueRule,
    required this.startDay,
    this.endDay,
    this.principalPaise,
    this.rateBp,
    this.outstandingPaise,
    this.outstandingDay,
    this.categoryId,
    required this.model,
    required this.active,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['kind'] = Variable<String>(kind);
    map['name'] = Variable<String>(name);
    map['amount_paise'] = Variable<int>(amountPaise);
    map['due_rule'] = Variable<String>(dueRule);
    map['start_day'] = Variable<int>(startDay);
    if (!nullToAbsent || endDay != null) {
      map['end_day'] = Variable<int>(endDay);
    }
    if (!nullToAbsent || principalPaise != null) {
      map['principal_paise'] = Variable<int>(principalPaise);
    }
    if (!nullToAbsent || rateBp != null) {
      map['rate_bp'] = Variable<int>(rateBp);
    }
    if (!nullToAbsent || outstandingPaise != null) {
      map['outstanding_paise'] = Variable<int>(outstandingPaise);
    }
    if (!nullToAbsent || outstandingDay != null) {
      map['outstanding_day'] = Variable<int>(outstandingDay);
    }
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<int>(categoryId);
    }
    map['model'] = Variable<String>(model);
    map['active'] = Variable<bool>(active);
    return map;
  }

  CommitmentsCompanion toCompanion(bool nullToAbsent) {
    return CommitmentsCompanion(
      id: Value(id),
      kind: Value(kind),
      name: Value(name),
      amountPaise: Value(amountPaise),
      dueRule: Value(dueRule),
      startDay: Value(startDay),
      endDay: endDay == null && nullToAbsent
          ? const Value.absent()
          : Value(endDay),
      principalPaise: principalPaise == null && nullToAbsent
          ? const Value.absent()
          : Value(principalPaise),
      rateBp: rateBp == null && nullToAbsent
          ? const Value.absent()
          : Value(rateBp),
      outstandingPaise: outstandingPaise == null && nullToAbsent
          ? const Value.absent()
          : Value(outstandingPaise),
      outstandingDay: outstandingDay == null && nullToAbsent
          ? const Value.absent()
          : Value(outstandingDay),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      model: Value(model),
      active: Value(active),
    );
  }

  factory Commitment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Commitment(
      id: serializer.fromJson<int>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      name: serializer.fromJson<String>(json['name']),
      amountPaise: serializer.fromJson<int>(json['amountPaise']),
      dueRule: serializer.fromJson<String>(json['dueRule']),
      startDay: serializer.fromJson<int>(json['startDay']),
      endDay: serializer.fromJson<int?>(json['endDay']),
      principalPaise: serializer.fromJson<int?>(json['principalPaise']),
      rateBp: serializer.fromJson<int?>(json['rateBp']),
      outstandingPaise: serializer.fromJson<int?>(json['outstandingPaise']),
      outstandingDay: serializer.fromJson<int?>(json['outstandingDay']),
      categoryId: serializer.fromJson<int?>(json['categoryId']),
      model: serializer.fromJson<String>(json['model']),
      active: serializer.fromJson<bool>(json['active']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>(kind),
      'name': serializer.toJson<String>(name),
      'amountPaise': serializer.toJson<int>(amountPaise),
      'dueRule': serializer.toJson<String>(dueRule),
      'startDay': serializer.toJson<int>(startDay),
      'endDay': serializer.toJson<int?>(endDay),
      'principalPaise': serializer.toJson<int?>(principalPaise),
      'rateBp': serializer.toJson<int?>(rateBp),
      'outstandingPaise': serializer.toJson<int?>(outstandingPaise),
      'outstandingDay': serializer.toJson<int?>(outstandingDay),
      'categoryId': serializer.toJson<int?>(categoryId),
      'model': serializer.toJson<String>(model),
      'active': serializer.toJson<bool>(active),
    };
  }

  Commitment copyWith({
    int? id,
    String? kind,
    String? name,
    int? amountPaise,
    String? dueRule,
    int? startDay,
    Value<int?> endDay = const Value.absent(),
    Value<int?> principalPaise = const Value.absent(),
    Value<int?> rateBp = const Value.absent(),
    Value<int?> outstandingPaise = const Value.absent(),
    Value<int?> outstandingDay = const Value.absent(),
    Value<int?> categoryId = const Value.absent(),
    String? model,
    bool? active,
  }) => Commitment(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    name: name ?? this.name,
    amountPaise: amountPaise ?? this.amountPaise,
    dueRule: dueRule ?? this.dueRule,
    startDay: startDay ?? this.startDay,
    endDay: endDay.present ? endDay.value : this.endDay,
    principalPaise: principalPaise.present
        ? principalPaise.value
        : this.principalPaise,
    rateBp: rateBp.present ? rateBp.value : this.rateBp,
    outstandingPaise: outstandingPaise.present
        ? outstandingPaise.value
        : this.outstandingPaise,
    outstandingDay: outstandingDay.present
        ? outstandingDay.value
        : this.outstandingDay,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    model: model ?? this.model,
    active: active ?? this.active,
  );
  Commitment copyWithCompanion(CommitmentsCompanion data) {
    return Commitment(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      name: data.name.present ? data.name.value : this.name,
      amountPaise: data.amountPaise.present
          ? data.amountPaise.value
          : this.amountPaise,
      dueRule: data.dueRule.present ? data.dueRule.value : this.dueRule,
      startDay: data.startDay.present ? data.startDay.value : this.startDay,
      endDay: data.endDay.present ? data.endDay.value : this.endDay,
      principalPaise: data.principalPaise.present
          ? data.principalPaise.value
          : this.principalPaise,
      rateBp: data.rateBp.present ? data.rateBp.value : this.rateBp,
      outstandingPaise: data.outstandingPaise.present
          ? data.outstandingPaise.value
          : this.outstandingPaise,
      outstandingDay: data.outstandingDay.present
          ? data.outstandingDay.value
          : this.outstandingDay,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      model: data.model.present ? data.model.value : this.model,
      active: data.active.present ? data.active.value : this.active,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Commitment(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('dueRule: $dueRule, ')
          ..write('startDay: $startDay, ')
          ..write('endDay: $endDay, ')
          ..write('principalPaise: $principalPaise, ')
          ..write('rateBp: $rateBp, ')
          ..write('outstandingPaise: $outstandingPaise, ')
          ..write('outstandingDay: $outstandingDay, ')
          ..write('categoryId: $categoryId, ')
          ..write('model: $model, ')
          ..write('active: $active')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    name,
    amountPaise,
    dueRule,
    startDay,
    endDay,
    principalPaise,
    rateBp,
    outstandingPaise,
    outstandingDay,
    categoryId,
    model,
    active,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Commitment &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.name == this.name &&
          other.amountPaise == this.amountPaise &&
          other.dueRule == this.dueRule &&
          other.startDay == this.startDay &&
          other.endDay == this.endDay &&
          other.principalPaise == this.principalPaise &&
          other.rateBp == this.rateBp &&
          other.outstandingPaise == this.outstandingPaise &&
          other.outstandingDay == this.outstandingDay &&
          other.categoryId == this.categoryId &&
          other.model == this.model &&
          other.active == this.active);
}

class CommitmentsCompanion extends UpdateCompanion<Commitment> {
  final Value<int> id;
  final Value<String> kind;
  final Value<String> name;
  final Value<int> amountPaise;
  final Value<String> dueRule;
  final Value<int> startDay;
  final Value<int?> endDay;
  final Value<int?> principalPaise;
  final Value<int?> rateBp;
  final Value<int?> outstandingPaise;
  final Value<int?> outstandingDay;
  final Value<int?> categoryId;
  final Value<String> model;
  final Value<bool> active;
  const CommitmentsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.name = const Value.absent(),
    this.amountPaise = const Value.absent(),
    this.dueRule = const Value.absent(),
    this.startDay = const Value.absent(),
    this.endDay = const Value.absent(),
    this.principalPaise = const Value.absent(),
    this.rateBp = const Value.absent(),
    this.outstandingPaise = const Value.absent(),
    this.outstandingDay = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.model = const Value.absent(),
    this.active = const Value.absent(),
  });
  CommitmentsCompanion.insert({
    this.id = const Value.absent(),
    required String kind,
    required String name,
    required int amountPaise,
    required String dueRule,
    required int startDay,
    this.endDay = const Value.absent(),
    this.principalPaise = const Value.absent(),
    this.rateBp = const Value.absent(),
    this.outstandingPaise = const Value.absent(),
    this.outstandingDay = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.model = const Value.absent(),
    this.active = const Value.absent(),
  }) : kind = Value(kind),
       name = Value(name),
       amountPaise = Value(amountPaise),
       dueRule = Value(dueRule),
       startDay = Value(startDay);
  static Insertable<Commitment> custom({
    Expression<int>? id,
    Expression<String>? kind,
    Expression<String>? name,
    Expression<int>? amountPaise,
    Expression<String>? dueRule,
    Expression<int>? startDay,
    Expression<int>? endDay,
    Expression<int>? principalPaise,
    Expression<int>? rateBp,
    Expression<int>? outstandingPaise,
    Expression<int>? outstandingDay,
    Expression<int>? categoryId,
    Expression<String>? model,
    Expression<bool>? active,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (name != null) 'name': name,
      if (amountPaise != null) 'amount_paise': amountPaise,
      if (dueRule != null) 'due_rule': dueRule,
      if (startDay != null) 'start_day': startDay,
      if (endDay != null) 'end_day': endDay,
      if (principalPaise != null) 'principal_paise': principalPaise,
      if (rateBp != null) 'rate_bp': rateBp,
      if (outstandingPaise != null) 'outstanding_paise': outstandingPaise,
      if (outstandingDay != null) 'outstanding_day': outstandingDay,
      if (categoryId != null) 'category_id': categoryId,
      if (model != null) 'model': model,
      if (active != null) 'active': active,
    });
  }

  CommitmentsCompanion copyWith({
    Value<int>? id,
    Value<String>? kind,
    Value<String>? name,
    Value<int>? amountPaise,
    Value<String>? dueRule,
    Value<int>? startDay,
    Value<int?>? endDay,
    Value<int?>? principalPaise,
    Value<int?>? rateBp,
    Value<int?>? outstandingPaise,
    Value<int?>? outstandingDay,
    Value<int?>? categoryId,
    Value<String>? model,
    Value<bool>? active,
  }) {
    return CommitmentsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      name: name ?? this.name,
      amountPaise: amountPaise ?? this.amountPaise,
      dueRule: dueRule ?? this.dueRule,
      startDay: startDay ?? this.startDay,
      endDay: endDay ?? this.endDay,
      principalPaise: principalPaise ?? this.principalPaise,
      rateBp: rateBp ?? this.rateBp,
      outstandingPaise: outstandingPaise ?? this.outstandingPaise,
      outstandingDay: outstandingDay ?? this.outstandingDay,
      categoryId: categoryId ?? this.categoryId,
      model: model ?? this.model,
      active: active ?? this.active,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (amountPaise.present) {
      map['amount_paise'] = Variable<int>(amountPaise.value);
    }
    if (dueRule.present) {
      map['due_rule'] = Variable<String>(dueRule.value);
    }
    if (startDay.present) {
      map['start_day'] = Variable<int>(startDay.value);
    }
    if (endDay.present) {
      map['end_day'] = Variable<int>(endDay.value);
    }
    if (principalPaise.present) {
      map['principal_paise'] = Variable<int>(principalPaise.value);
    }
    if (rateBp.present) {
      map['rate_bp'] = Variable<int>(rateBp.value);
    }
    if (outstandingPaise.present) {
      map['outstanding_paise'] = Variable<int>(outstandingPaise.value);
    }
    if (outstandingDay.present) {
      map['outstanding_day'] = Variable<int>(outstandingDay.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CommitmentsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('dueRule: $dueRule, ')
          ..write('startDay: $startDay, ')
          ..write('endDay: $endDay, ')
          ..write('principalPaise: $principalPaise, ')
          ..write('rateBp: $rateBp, ')
          ..write('outstandingPaise: $outstandingPaise, ')
          ..write('outstandingDay: $outstandingDay, ')
          ..write('categoryId: $categoryId, ')
          ..write('model: $model, ')
          ..write('active: $active')
          ..write(')'))
        .toString();
  }
}

class $CommitmentPaymentsTable extends CommitmentPayments
    with TableInfo<$CommitmentPaymentsTable, CommitmentPayment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CommitmentPaymentsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _commitmentIdMeta = const VerificationMeta(
    'commitmentId',
  );
  @override
  late final GeneratedColumn<int> commitmentId = GeneratedColumn<int>(
    'commitment_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  @override
  late final GeneratedColumn<int> transactionId = GeneratedColumn<int>(
    'transaction_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountPaiseMeta = const VerificationMeta(
    'amountPaise',
  );
  @override
  late final GeneratedColumn<int> amountPaise = GeneratedColumn<int>(
    'amount_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _principalPaiseMeta = const VerificationMeta(
    'principalPaise',
  );
  @override
  late final GeneratedColumn<int> principalPaise = GeneratedColumn<int>(
    'principal_paise',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _interestPaiseMeta = const VerificationMeta(
    'interestPaise',
  );
  @override
  late final GeneratedColumn<int> interestPaise = GeneratedColumn<int>(
    'interest_paise',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueDayMeta = const VerificationMeta('dueDay');
  @override
  late final GeneratedColumn<int> dueDay = GeneratedColumn<int>(
    'due_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _extraMeta = const VerificationMeta('extra');
  @override
  late final GeneratedColumn<bool> extra = GeneratedColumn<bool>(
    'extra',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("extra" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    commitmentId,
    transactionId,
    amountPaise,
    principalPaise,
    interestPaise,
    dueDay,
    extra,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'commitment_payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<CommitmentPayment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('commitment_id')) {
      context.handle(
        _commitmentIdMeta,
        commitmentId.isAcceptableOrUnknown(
          data['commitment_id']!,
          _commitmentIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_commitmentIdMeta);
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    }
    if (data.containsKey('amount_paise')) {
      context.handle(
        _amountPaiseMeta,
        amountPaise.isAcceptableOrUnknown(
          data['amount_paise']!,
          _amountPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountPaiseMeta);
    }
    if (data.containsKey('principal_paise')) {
      context.handle(
        _principalPaiseMeta,
        principalPaise.isAcceptableOrUnknown(
          data['principal_paise']!,
          _principalPaiseMeta,
        ),
      );
    }
    if (data.containsKey('interest_paise')) {
      context.handle(
        _interestPaiseMeta,
        interestPaise.isAcceptableOrUnknown(
          data['interest_paise']!,
          _interestPaiseMeta,
        ),
      );
    }
    if (data.containsKey('due_day')) {
      context.handle(
        _dueDayMeta,
        dueDay.isAcceptableOrUnknown(data['due_day']!, _dueDayMeta),
      );
    } else if (isInserting) {
      context.missing(_dueDayMeta);
    }
    if (data.containsKey('extra')) {
      context.handle(
        _extraMeta,
        extra.isAcceptableOrUnknown(data['extra']!, _extraMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CommitmentPayment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CommitmentPayment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      commitmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}commitment_id'],
      )!,
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}transaction_id'],
      ),
      amountPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_paise'],
      )!,
      principalPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}principal_paise'],
      ),
      interestPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interest_paise'],
      ),
      dueDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_day'],
      )!,
      extra: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}extra'],
      )!,
    );
  }

  @override
  $CommitmentPaymentsTable createAlias(String alias) {
    return $CommitmentPaymentsTable(attachedDatabase, alias);
  }
}

class CommitmentPayment extends DataClass
    implements Insertable<CommitmentPayment> {
  final int id;
  final int commitmentId;
  final int? transactionId;
  final int amountPaise;
  final int? principalPaise;
  final int? interestPaise;
  final int dueDay;
  final bool extra;
  const CommitmentPayment({
    required this.id,
    required this.commitmentId,
    this.transactionId,
    required this.amountPaise,
    this.principalPaise,
    this.interestPaise,
    required this.dueDay,
    required this.extra,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['commitment_id'] = Variable<int>(commitmentId);
    if (!nullToAbsent || transactionId != null) {
      map['transaction_id'] = Variable<int>(transactionId);
    }
    map['amount_paise'] = Variable<int>(amountPaise);
    if (!nullToAbsent || principalPaise != null) {
      map['principal_paise'] = Variable<int>(principalPaise);
    }
    if (!nullToAbsent || interestPaise != null) {
      map['interest_paise'] = Variable<int>(interestPaise);
    }
    map['due_day'] = Variable<int>(dueDay);
    map['extra'] = Variable<bool>(extra);
    return map;
  }

  CommitmentPaymentsCompanion toCompanion(bool nullToAbsent) {
    return CommitmentPaymentsCompanion(
      id: Value(id),
      commitmentId: Value(commitmentId),
      transactionId: transactionId == null && nullToAbsent
          ? const Value.absent()
          : Value(transactionId),
      amountPaise: Value(amountPaise),
      principalPaise: principalPaise == null && nullToAbsent
          ? const Value.absent()
          : Value(principalPaise),
      interestPaise: interestPaise == null && nullToAbsent
          ? const Value.absent()
          : Value(interestPaise),
      dueDay: Value(dueDay),
      extra: Value(extra),
    );
  }

  factory CommitmentPayment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CommitmentPayment(
      id: serializer.fromJson<int>(json['id']),
      commitmentId: serializer.fromJson<int>(json['commitmentId']),
      transactionId: serializer.fromJson<int?>(json['transactionId']),
      amountPaise: serializer.fromJson<int>(json['amountPaise']),
      principalPaise: serializer.fromJson<int?>(json['principalPaise']),
      interestPaise: serializer.fromJson<int?>(json['interestPaise']),
      dueDay: serializer.fromJson<int>(json['dueDay']),
      extra: serializer.fromJson<bool>(json['extra']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'commitmentId': serializer.toJson<int>(commitmentId),
      'transactionId': serializer.toJson<int?>(transactionId),
      'amountPaise': serializer.toJson<int>(amountPaise),
      'principalPaise': serializer.toJson<int?>(principalPaise),
      'interestPaise': serializer.toJson<int?>(interestPaise),
      'dueDay': serializer.toJson<int>(dueDay),
      'extra': serializer.toJson<bool>(extra),
    };
  }

  CommitmentPayment copyWith({
    int? id,
    int? commitmentId,
    Value<int?> transactionId = const Value.absent(),
    int? amountPaise,
    Value<int?> principalPaise = const Value.absent(),
    Value<int?> interestPaise = const Value.absent(),
    int? dueDay,
    bool? extra,
  }) => CommitmentPayment(
    id: id ?? this.id,
    commitmentId: commitmentId ?? this.commitmentId,
    transactionId: transactionId.present
        ? transactionId.value
        : this.transactionId,
    amountPaise: amountPaise ?? this.amountPaise,
    principalPaise: principalPaise.present
        ? principalPaise.value
        : this.principalPaise,
    interestPaise: interestPaise.present
        ? interestPaise.value
        : this.interestPaise,
    dueDay: dueDay ?? this.dueDay,
    extra: extra ?? this.extra,
  );
  CommitmentPayment copyWithCompanion(CommitmentPaymentsCompanion data) {
    return CommitmentPayment(
      id: data.id.present ? data.id.value : this.id,
      commitmentId: data.commitmentId.present
          ? data.commitmentId.value
          : this.commitmentId,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      amountPaise: data.amountPaise.present
          ? data.amountPaise.value
          : this.amountPaise,
      principalPaise: data.principalPaise.present
          ? data.principalPaise.value
          : this.principalPaise,
      interestPaise: data.interestPaise.present
          ? data.interestPaise.value
          : this.interestPaise,
      dueDay: data.dueDay.present ? data.dueDay.value : this.dueDay,
      extra: data.extra.present ? data.extra.value : this.extra,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CommitmentPayment(')
          ..write('id: $id, ')
          ..write('commitmentId: $commitmentId, ')
          ..write('transactionId: $transactionId, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('principalPaise: $principalPaise, ')
          ..write('interestPaise: $interestPaise, ')
          ..write('dueDay: $dueDay, ')
          ..write('extra: $extra')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    commitmentId,
    transactionId,
    amountPaise,
    principalPaise,
    interestPaise,
    dueDay,
    extra,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CommitmentPayment &&
          other.id == this.id &&
          other.commitmentId == this.commitmentId &&
          other.transactionId == this.transactionId &&
          other.amountPaise == this.amountPaise &&
          other.principalPaise == this.principalPaise &&
          other.interestPaise == this.interestPaise &&
          other.dueDay == this.dueDay &&
          other.extra == this.extra);
}

class CommitmentPaymentsCompanion extends UpdateCompanion<CommitmentPayment> {
  final Value<int> id;
  final Value<int> commitmentId;
  final Value<int?> transactionId;
  final Value<int> amountPaise;
  final Value<int?> principalPaise;
  final Value<int?> interestPaise;
  final Value<int> dueDay;
  final Value<bool> extra;
  const CommitmentPaymentsCompanion({
    this.id = const Value.absent(),
    this.commitmentId = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.amountPaise = const Value.absent(),
    this.principalPaise = const Value.absent(),
    this.interestPaise = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.extra = const Value.absent(),
  });
  CommitmentPaymentsCompanion.insert({
    this.id = const Value.absent(),
    required int commitmentId,
    this.transactionId = const Value.absent(),
    required int amountPaise,
    this.principalPaise = const Value.absent(),
    this.interestPaise = const Value.absent(),
    required int dueDay,
    this.extra = const Value.absent(),
  }) : commitmentId = Value(commitmentId),
       amountPaise = Value(amountPaise),
       dueDay = Value(dueDay);
  static Insertable<CommitmentPayment> custom({
    Expression<int>? id,
    Expression<int>? commitmentId,
    Expression<int>? transactionId,
    Expression<int>? amountPaise,
    Expression<int>? principalPaise,
    Expression<int>? interestPaise,
    Expression<int>? dueDay,
    Expression<bool>? extra,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (commitmentId != null) 'commitment_id': commitmentId,
      if (transactionId != null) 'transaction_id': transactionId,
      if (amountPaise != null) 'amount_paise': amountPaise,
      if (principalPaise != null) 'principal_paise': principalPaise,
      if (interestPaise != null) 'interest_paise': interestPaise,
      if (dueDay != null) 'due_day': dueDay,
      if (extra != null) 'extra': extra,
    });
  }

  CommitmentPaymentsCompanion copyWith({
    Value<int>? id,
    Value<int>? commitmentId,
    Value<int?>? transactionId,
    Value<int>? amountPaise,
    Value<int?>? principalPaise,
    Value<int?>? interestPaise,
    Value<int>? dueDay,
    Value<bool>? extra,
  }) {
    return CommitmentPaymentsCompanion(
      id: id ?? this.id,
      commitmentId: commitmentId ?? this.commitmentId,
      transactionId: transactionId ?? this.transactionId,
      amountPaise: amountPaise ?? this.amountPaise,
      principalPaise: principalPaise ?? this.principalPaise,
      interestPaise: interestPaise ?? this.interestPaise,
      dueDay: dueDay ?? this.dueDay,
      extra: extra ?? this.extra,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (commitmentId.present) {
      map['commitment_id'] = Variable<int>(commitmentId.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<int>(transactionId.value);
    }
    if (amountPaise.present) {
      map['amount_paise'] = Variable<int>(amountPaise.value);
    }
    if (principalPaise.present) {
      map['principal_paise'] = Variable<int>(principalPaise.value);
    }
    if (interestPaise.present) {
      map['interest_paise'] = Variable<int>(interestPaise.value);
    }
    if (dueDay.present) {
      map['due_day'] = Variable<int>(dueDay.value);
    }
    if (extra.present) {
      map['extra'] = Variable<bool>(extra.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CommitmentPaymentsCompanion(')
          ..write('id: $id, ')
          ..write('commitmentId: $commitmentId, ')
          ..write('transactionId: $transactionId, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('principalPaise: $principalPaise, ')
          ..write('interestPaise: $interestPaise, ')
          ..write('dueDay: $dueDay, ')
          ..write('extra: $extra')
          ..write(')'))
        .toString();
  }
}

class $CyclesTable extends Cycles with TableInfo<$CyclesTable, CycleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CyclesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _startDayMeta = const VerificationMeta(
    'startDay',
  );
  @override
  late final GeneratedColumn<int> startDay = GeneratedColumn<int>(
    'start_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expectedIncomePaiseMeta =
      const VerificationMeta('expectedIncomePaise');
  @override
  late final GeneratedColumn<int> expectedIncomePaise = GeneratedColumn<int>(
    'expected_income_paise',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _carryOverPaiseMeta = const VerificationMeta(
    'carryOverPaise',
  );
  @override
  late final GeneratedColumn<int> carryOverPaise = GeneratedColumn<int>(
    'carry_over_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _savingsPaiseMeta = const VerificationMeta(
    'savingsPaise',
  );
  @override
  late final GeneratedColumn<int> savingsPaise = GeneratedColumn<int>(
    'savings_paise',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reviewedMeta = const VerificationMeta(
    'reviewed',
  );
  @override
  late final GeneratedColumn<bool> reviewed = GeneratedColumn<bool>(
    'reviewed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reviewed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    startDay,
    expectedIncomePaise,
    carryOverPaise,
    savingsPaise,
    reviewed,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cycles';
  @override
  VerificationContext validateIntegrity(
    Insertable<CycleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('start_day')) {
      context.handle(
        _startDayMeta,
        startDay.isAcceptableOrUnknown(data['start_day']!, _startDayMeta),
      );
    }
    if (data.containsKey('expected_income_paise')) {
      context.handle(
        _expectedIncomePaiseMeta,
        expectedIncomePaise.isAcceptableOrUnknown(
          data['expected_income_paise']!,
          _expectedIncomePaiseMeta,
        ),
      );
    }
    if (data.containsKey('carry_over_paise')) {
      context.handle(
        _carryOverPaiseMeta,
        carryOverPaise.isAcceptableOrUnknown(
          data['carry_over_paise']!,
          _carryOverPaiseMeta,
        ),
      );
    }
    if (data.containsKey('savings_paise')) {
      context.handle(
        _savingsPaiseMeta,
        savingsPaise.isAcceptableOrUnknown(
          data['savings_paise']!,
          _savingsPaiseMeta,
        ),
      );
    }
    if (data.containsKey('reviewed')) {
      context.handle(
        _reviewedMeta,
        reviewed.isAcceptableOrUnknown(data['reviewed']!, _reviewedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {startDay};
  @override
  CycleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CycleRow(
      startDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_day'],
      )!,
      expectedIncomePaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expected_income_paise'],
      ),
      carryOverPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}carry_over_paise'],
      )!,
      savingsPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}savings_paise'],
      ),
      reviewed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reviewed'],
      )!,
    );
  }

  @override
  $CyclesTable createAlias(String alias) {
    return $CyclesTable(attachedDatabase, alias);
  }
}

class CycleRow extends DataClass implements Insertable<CycleRow> {
  final int startDay;
  final int? expectedIncomePaise;
  final int carryOverPaise;
  final int? savingsPaise;
  final bool reviewed;
  const CycleRow({
    required this.startDay,
    this.expectedIncomePaise,
    required this.carryOverPaise,
    this.savingsPaise,
    required this.reviewed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['start_day'] = Variable<int>(startDay);
    if (!nullToAbsent || expectedIncomePaise != null) {
      map['expected_income_paise'] = Variable<int>(expectedIncomePaise);
    }
    map['carry_over_paise'] = Variable<int>(carryOverPaise);
    if (!nullToAbsent || savingsPaise != null) {
      map['savings_paise'] = Variable<int>(savingsPaise);
    }
    map['reviewed'] = Variable<bool>(reviewed);
    return map;
  }

  CyclesCompanion toCompanion(bool nullToAbsent) {
    return CyclesCompanion(
      startDay: Value(startDay),
      expectedIncomePaise: expectedIncomePaise == null && nullToAbsent
          ? const Value.absent()
          : Value(expectedIncomePaise),
      carryOverPaise: Value(carryOverPaise),
      savingsPaise: savingsPaise == null && nullToAbsent
          ? const Value.absent()
          : Value(savingsPaise),
      reviewed: Value(reviewed),
    );
  }

  factory CycleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CycleRow(
      startDay: serializer.fromJson<int>(json['startDay']),
      expectedIncomePaise: serializer.fromJson<int?>(
        json['expectedIncomePaise'],
      ),
      carryOverPaise: serializer.fromJson<int>(json['carryOverPaise']),
      savingsPaise: serializer.fromJson<int?>(json['savingsPaise']),
      reviewed: serializer.fromJson<bool>(json['reviewed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'startDay': serializer.toJson<int>(startDay),
      'expectedIncomePaise': serializer.toJson<int?>(expectedIncomePaise),
      'carryOverPaise': serializer.toJson<int>(carryOverPaise),
      'savingsPaise': serializer.toJson<int?>(savingsPaise),
      'reviewed': serializer.toJson<bool>(reviewed),
    };
  }

  CycleRow copyWith({
    int? startDay,
    Value<int?> expectedIncomePaise = const Value.absent(),
    int? carryOverPaise,
    Value<int?> savingsPaise = const Value.absent(),
    bool? reviewed,
  }) => CycleRow(
    startDay: startDay ?? this.startDay,
    expectedIncomePaise: expectedIncomePaise.present
        ? expectedIncomePaise.value
        : this.expectedIncomePaise,
    carryOverPaise: carryOverPaise ?? this.carryOverPaise,
    savingsPaise: savingsPaise.present ? savingsPaise.value : this.savingsPaise,
    reviewed: reviewed ?? this.reviewed,
  );
  CycleRow copyWithCompanion(CyclesCompanion data) {
    return CycleRow(
      startDay: data.startDay.present ? data.startDay.value : this.startDay,
      expectedIncomePaise: data.expectedIncomePaise.present
          ? data.expectedIncomePaise.value
          : this.expectedIncomePaise,
      carryOverPaise: data.carryOverPaise.present
          ? data.carryOverPaise.value
          : this.carryOverPaise,
      savingsPaise: data.savingsPaise.present
          ? data.savingsPaise.value
          : this.savingsPaise,
      reviewed: data.reviewed.present ? data.reviewed.value : this.reviewed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CycleRow(')
          ..write('startDay: $startDay, ')
          ..write('expectedIncomePaise: $expectedIncomePaise, ')
          ..write('carryOverPaise: $carryOverPaise, ')
          ..write('savingsPaise: $savingsPaise, ')
          ..write('reviewed: $reviewed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    startDay,
    expectedIncomePaise,
    carryOverPaise,
    savingsPaise,
    reviewed,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CycleRow &&
          other.startDay == this.startDay &&
          other.expectedIncomePaise == this.expectedIncomePaise &&
          other.carryOverPaise == this.carryOverPaise &&
          other.savingsPaise == this.savingsPaise &&
          other.reviewed == this.reviewed);
}

class CyclesCompanion extends UpdateCompanion<CycleRow> {
  final Value<int> startDay;
  final Value<int?> expectedIncomePaise;
  final Value<int> carryOverPaise;
  final Value<int?> savingsPaise;
  final Value<bool> reviewed;
  const CyclesCompanion({
    this.startDay = const Value.absent(),
    this.expectedIncomePaise = const Value.absent(),
    this.carryOverPaise = const Value.absent(),
    this.savingsPaise = const Value.absent(),
    this.reviewed = const Value.absent(),
  });
  CyclesCompanion.insert({
    this.startDay = const Value.absent(),
    this.expectedIncomePaise = const Value.absent(),
    this.carryOverPaise = const Value.absent(),
    this.savingsPaise = const Value.absent(),
    this.reviewed = const Value.absent(),
  });
  static Insertable<CycleRow> custom({
    Expression<int>? startDay,
    Expression<int>? expectedIncomePaise,
    Expression<int>? carryOverPaise,
    Expression<int>? savingsPaise,
    Expression<bool>? reviewed,
  }) {
    return RawValuesInsertable({
      if (startDay != null) 'start_day': startDay,
      if (expectedIncomePaise != null)
        'expected_income_paise': expectedIncomePaise,
      if (carryOverPaise != null) 'carry_over_paise': carryOverPaise,
      if (savingsPaise != null) 'savings_paise': savingsPaise,
      if (reviewed != null) 'reviewed': reviewed,
    });
  }

  CyclesCompanion copyWith({
    Value<int>? startDay,
    Value<int?>? expectedIncomePaise,
    Value<int>? carryOverPaise,
    Value<int?>? savingsPaise,
    Value<bool>? reviewed,
  }) {
    return CyclesCompanion(
      startDay: startDay ?? this.startDay,
      expectedIncomePaise: expectedIncomePaise ?? this.expectedIncomePaise,
      carryOverPaise: carryOverPaise ?? this.carryOverPaise,
      savingsPaise: savingsPaise ?? this.savingsPaise,
      reviewed: reviewed ?? this.reviewed,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (startDay.present) {
      map['start_day'] = Variable<int>(startDay.value);
    }
    if (expectedIncomePaise.present) {
      map['expected_income_paise'] = Variable<int>(expectedIncomePaise.value);
    }
    if (carryOverPaise.present) {
      map['carry_over_paise'] = Variable<int>(carryOverPaise.value);
    }
    if (savingsPaise.present) {
      map['savings_paise'] = Variable<int>(savingsPaise.value);
    }
    if (reviewed.present) {
      map['reviewed'] = Variable<bool>(reviewed.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CyclesCompanion(')
          ..write('startDay: $startDay, ')
          ..write('expectedIncomePaise: $expectedIncomePaise, ')
          ..write('carryOverPaise: $carryOverPaise, ')
          ..write('savingsPaise: $savingsPaise, ')
          ..write('reviewed: $reviewed')
          ..write(')'))
        .toString();
  }
}

class $GoalsTable extends Goals with TableInfo<$GoalsTable, Goal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetPaiseMeta = const VerificationMeta(
    'targetPaise',
  );
  @override
  late final GeneratedColumn<int> targetPaise = GeneratedColumn<int>(
    'target_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdDayMeta = const VerificationMeta(
    'createdDay',
  );
  @override
  late final GeneratedColumn<int> createdDay = GeneratedColumn<int>(
    'created_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _doneMeta = const VerificationMeta('done');
  @override
  late final GeneratedColumn<bool> done = GeneratedColumn<bool>(
    'done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    targetPaise,
    createdDay,
    done,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<Goal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('target_paise')) {
      context.handle(
        _targetPaiseMeta,
        targetPaise.isAcceptableOrUnknown(
          data['target_paise']!,
          _targetPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetPaiseMeta);
    }
    if (data.containsKey('created_day')) {
      context.handle(
        _createdDayMeta,
        createdDay.isAcceptableOrUnknown(data['created_day']!, _createdDayMeta),
      );
    } else if (isInserting) {
      context.missing(_createdDayMeta);
    }
    if (data.containsKey('done')) {
      context.handle(
        _doneMeta,
        done.isAcceptableOrUnknown(data['done']!, _doneMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Goal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Goal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      targetPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_paise'],
      )!,
      createdDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_day'],
      )!,
      done: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}done'],
      )!,
    );
  }

  @override
  $GoalsTable createAlias(String alias) {
    return $GoalsTable(attachedDatabase, alias);
  }
}

class Goal extends DataClass implements Insertable<Goal> {
  final int id;
  final String name;
  final int targetPaise;
  final int createdDay;
  final bool done;
  const Goal({
    required this.id,
    required this.name,
    required this.targetPaise,
    required this.createdDay,
    required this.done,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['target_paise'] = Variable<int>(targetPaise);
    map['created_day'] = Variable<int>(createdDay);
    map['done'] = Variable<bool>(done);
    return map;
  }

  GoalsCompanion toCompanion(bool nullToAbsent) {
    return GoalsCompanion(
      id: Value(id),
      name: Value(name),
      targetPaise: Value(targetPaise),
      createdDay: Value(createdDay),
      done: Value(done),
    );
  }

  factory Goal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Goal(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      targetPaise: serializer.fromJson<int>(json['targetPaise']),
      createdDay: serializer.fromJson<int>(json['createdDay']),
      done: serializer.fromJson<bool>(json['done']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'targetPaise': serializer.toJson<int>(targetPaise),
      'createdDay': serializer.toJson<int>(createdDay),
      'done': serializer.toJson<bool>(done),
    };
  }

  Goal copyWith({
    int? id,
    String? name,
    int? targetPaise,
    int? createdDay,
    bool? done,
  }) => Goal(
    id: id ?? this.id,
    name: name ?? this.name,
    targetPaise: targetPaise ?? this.targetPaise,
    createdDay: createdDay ?? this.createdDay,
    done: done ?? this.done,
  );
  Goal copyWithCompanion(GoalsCompanion data) {
    return Goal(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      targetPaise: data.targetPaise.present
          ? data.targetPaise.value
          : this.targetPaise,
      createdDay: data.createdDay.present
          ? data.createdDay.value
          : this.createdDay,
      done: data.done.present ? data.done.value : this.done,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Goal(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('targetPaise: $targetPaise, ')
          ..write('createdDay: $createdDay, ')
          ..write('done: $done')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, targetPaise, createdDay, done);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Goal &&
          other.id == this.id &&
          other.name == this.name &&
          other.targetPaise == this.targetPaise &&
          other.createdDay == this.createdDay &&
          other.done == this.done);
}

class GoalsCompanion extends UpdateCompanion<Goal> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> targetPaise;
  final Value<int> createdDay;
  final Value<bool> done;
  const GoalsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.targetPaise = const Value.absent(),
    this.createdDay = const Value.absent(),
    this.done = const Value.absent(),
  });
  GoalsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int targetPaise,
    required int createdDay,
    this.done = const Value.absent(),
  }) : name = Value(name),
       targetPaise = Value(targetPaise),
       createdDay = Value(createdDay);
  static Insertable<Goal> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? targetPaise,
    Expression<int>? createdDay,
    Expression<bool>? done,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (targetPaise != null) 'target_paise': targetPaise,
      if (createdDay != null) 'created_day': createdDay,
      if (done != null) 'done': done,
    });
  }

  GoalsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? targetPaise,
    Value<int>? createdDay,
    Value<bool>? done,
  }) {
    return GoalsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      targetPaise: targetPaise ?? this.targetPaise,
      createdDay: createdDay ?? this.createdDay,
      done: done ?? this.done,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (targetPaise.present) {
      map['target_paise'] = Variable<int>(targetPaise.value);
    }
    if (createdDay.present) {
      map['created_day'] = Variable<int>(createdDay.value);
    }
    if (done.present) {
      map['done'] = Variable<bool>(done.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('targetPaise: $targetPaise, ')
          ..write('createdDay: $createdDay, ')
          ..write('done: $done')
          ..write(')'))
        .toString();
  }
}

class $XpEventsTable extends XpEvents with TableInfo<$XpEventsTable, XpEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $XpEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pointsMeta = const VerificationMeta('points');
  @override
  late final GeneratedColumn<int> points = GeneratedColumn<int>(
    'points',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<int> day = GeneratedColumn<int>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, categoryId, points, day];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'xp_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<XpEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('points')) {
      context.handle(
        _pointsMeta,
        points.isAcceptableOrUnknown(data['points']!, _pointsMeta),
      );
    } else if (isInserting) {
      context.missing(_pointsMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  XpEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return XpEvent(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      ),
      points: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}points'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day'],
      )!,
    );
  }

  @override
  $XpEventsTable createAlias(String alias) {
    return $XpEventsTable(attachedDatabase, alias);
  }
}

class XpEvent extends DataClass implements Insertable<XpEvent> {
  final String key;
  final int? categoryId;
  final int points;
  final int day;
  const XpEvent({
    required this.key,
    this.categoryId,
    required this.points,
    required this.day,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<int>(categoryId);
    }
    map['points'] = Variable<int>(points);
    map['day'] = Variable<int>(day);
    return map;
  }

  XpEventsCompanion toCompanion(bool nullToAbsent) {
    return XpEventsCompanion(
      key: Value(key),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      points: Value(points),
      day: Value(day),
    );
  }

  factory XpEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return XpEvent(
      key: serializer.fromJson<String>(json['key']),
      categoryId: serializer.fromJson<int?>(json['categoryId']),
      points: serializer.fromJson<int>(json['points']),
      day: serializer.fromJson<int>(json['day']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'categoryId': serializer.toJson<int?>(categoryId),
      'points': serializer.toJson<int>(points),
      'day': serializer.toJson<int>(day),
    };
  }

  XpEvent copyWith({
    String? key,
    Value<int?> categoryId = const Value.absent(),
    int? points,
    int? day,
  }) => XpEvent(
    key: key ?? this.key,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    points: points ?? this.points,
    day: day ?? this.day,
  );
  XpEvent copyWithCompanion(XpEventsCompanion data) {
    return XpEvent(
      key: data.key.present ? data.key.value : this.key,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      points: data.points.present ? data.points.value : this.points,
      day: data.day.present ? data.day.value : this.day,
    );
  }

  @override
  String toString() {
    return (StringBuffer('XpEvent(')
          ..write('key: $key, ')
          ..write('categoryId: $categoryId, ')
          ..write('points: $points, ')
          ..write('day: $day')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, categoryId, points, day);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is XpEvent &&
          other.key == this.key &&
          other.categoryId == this.categoryId &&
          other.points == this.points &&
          other.day == this.day);
}

class XpEventsCompanion extends UpdateCompanion<XpEvent> {
  final Value<String> key;
  final Value<int?> categoryId;
  final Value<int> points;
  final Value<int> day;
  final Value<int> rowid;
  const XpEventsCompanion({
    this.key = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.points = const Value.absent(),
    this.day = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  XpEventsCompanion.insert({
    required String key,
    this.categoryId = const Value.absent(),
    required int points,
    required int day,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       points = Value(points),
       day = Value(day);
  static Insertable<XpEvent> custom({
    Expression<String>? key,
    Expression<int>? categoryId,
    Expression<int>? points,
    Expression<int>? day,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (categoryId != null) 'category_id': categoryId,
      if (points != null) 'points': points,
      if (day != null) 'day': day,
      if (rowid != null) 'rowid': rowid,
    });
  }

  XpEventsCompanion copyWith({
    Value<String>? key,
    Value<int?>? categoryId,
    Value<int>? points,
    Value<int>? day,
    Value<int>? rowid,
  }) {
    return XpEventsCompanion(
      key: key ?? this.key,
      categoryId: categoryId ?? this.categoryId,
      points: points ?? this.points,
      day: day ?? this.day,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (points.present) {
      map['points'] = Variable<int>(points.value);
    }
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('XpEventsCompanion(')
          ..write('key: $key, ')
          ..write('categoryId: $categoryId, ')
          ..write('points: $points, ')
          ..write('day: $day, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RewardsTable extends Rewards with TableInfo<$RewardsTable, Reward> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RewardsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _itemMeta = const VerificationMeta('item');
  @override
  late final GeneratedColumn<String> item = GeneratedColumn<String>(
    'item',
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
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<int> day = GeneratedColumn<int>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _placedMeta = const VerificationMeta('placed');
  @override
  late final GeneratedColumn<bool> placed = GeneratedColumn<bool>(
    'placed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("placed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, item, source, day, placed];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rewards';
  @override
  VerificationContext validateIntegrity(
    Insertable<Reward> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('item')) {
      context.handle(
        _itemMeta,
        item.isAcceptableOrUnknown(data['item']!, _itemMeta),
      );
    } else if (isInserting) {
      context.missing(_itemMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('placed')) {
      context.handle(
        _placedMeta,
        placed.isAcceptableOrUnknown(data['placed']!, _placedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Reward map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Reward(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      item: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day'],
      )!,
      placed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}placed'],
      )!,
    );
  }

  @override
  $RewardsTable createAlias(String alias) {
    return $RewardsTable(attachedDatabase, alias);
  }
}

class Reward extends DataClass implements Insertable<Reward> {
  final int id;
  final String item;

  /// egg, game, quiz, stamp.
  final String source;
  final int day;
  final bool placed;
  const Reward({
    required this.id,
    required this.item,
    required this.source,
    required this.day,
    required this.placed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['item'] = Variable<String>(item);
    map['source'] = Variable<String>(source);
    map['day'] = Variable<int>(day);
    map['placed'] = Variable<bool>(placed);
    return map;
  }

  RewardsCompanion toCompanion(bool nullToAbsent) {
    return RewardsCompanion(
      id: Value(id),
      item: Value(item),
      source: Value(source),
      day: Value(day),
      placed: Value(placed),
    );
  }

  factory Reward.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Reward(
      id: serializer.fromJson<int>(json['id']),
      item: serializer.fromJson<String>(json['item']),
      source: serializer.fromJson<String>(json['source']),
      day: serializer.fromJson<int>(json['day']),
      placed: serializer.fromJson<bool>(json['placed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'item': serializer.toJson<String>(item),
      'source': serializer.toJson<String>(source),
      'day': serializer.toJson<int>(day),
      'placed': serializer.toJson<bool>(placed),
    };
  }

  Reward copyWith({
    int? id,
    String? item,
    String? source,
    int? day,
    bool? placed,
  }) => Reward(
    id: id ?? this.id,
    item: item ?? this.item,
    source: source ?? this.source,
    day: day ?? this.day,
    placed: placed ?? this.placed,
  );
  Reward copyWithCompanion(RewardsCompanion data) {
    return Reward(
      id: data.id.present ? data.id.value : this.id,
      item: data.item.present ? data.item.value : this.item,
      source: data.source.present ? data.source.value : this.source,
      day: data.day.present ? data.day.value : this.day,
      placed: data.placed.present ? data.placed.value : this.placed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Reward(')
          ..write('id: $id, ')
          ..write('item: $item, ')
          ..write('source: $source, ')
          ..write('day: $day, ')
          ..write('placed: $placed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, item, source, day, placed);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Reward &&
          other.id == this.id &&
          other.item == this.item &&
          other.source == this.source &&
          other.day == this.day &&
          other.placed == this.placed);
}

class RewardsCompanion extends UpdateCompanion<Reward> {
  final Value<int> id;
  final Value<String> item;
  final Value<String> source;
  final Value<int> day;
  final Value<bool> placed;
  const RewardsCompanion({
    this.id = const Value.absent(),
    this.item = const Value.absent(),
    this.source = const Value.absent(),
    this.day = const Value.absent(),
    this.placed = const Value.absent(),
  });
  RewardsCompanion.insert({
    this.id = const Value.absent(),
    required String item,
    required String source,
    required int day,
    this.placed = const Value.absent(),
  }) : item = Value(item),
       source = Value(source),
       day = Value(day);
  static Insertable<Reward> custom({
    Expression<int>? id,
    Expression<String>? item,
    Expression<String>? source,
    Expression<int>? day,
    Expression<bool>? placed,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (item != null) 'item': item,
      if (source != null) 'source': source,
      if (day != null) 'day': day,
      if (placed != null) 'placed': placed,
    });
  }

  RewardsCompanion copyWith({
    Value<int>? id,
    Value<String>? item,
    Value<String>? source,
    Value<int>? day,
    Value<bool>? placed,
  }) {
    return RewardsCompanion(
      id: id ?? this.id,
      item: item ?? this.item,
      source: source ?? this.source,
      day: day ?? this.day,
      placed: placed ?? this.placed,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (item.present) {
      map['item'] = Variable<String>(item.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    if (placed.present) {
      map['placed'] = Variable<bool>(placed.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RewardsCompanion(')
          ..write('id: $id, ')
          ..write('item: $item, ')
          ..write('source: $source, ')
          ..write('day: $day, ')
          ..write('placed: $placed')
          ..write(')'))
        .toString();
  }
}

class $QuizHistoryTable extends QuizHistory
    with TableInfo<$QuizHistoryTable, QuizHistoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuizHistoryTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _questionKeyMeta = const VerificationMeta(
    'questionKey',
  );
  @override
  late final GeneratedColumn<String> questionKey = GeneratedColumn<String>(
    'question_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<int> day = GeneratedColumn<int>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctMeta = const VerificationMeta(
    'correct',
  );
  @override
  late final GeneratedColumn<bool> correct = GeneratedColumn<bool>(
    'correct',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("correct" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [id, questionKey, day, correct];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'quiz_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuizHistoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('question_key')) {
      context.handle(
        _questionKeyMeta,
        questionKey.isAcceptableOrUnknown(
          data['question_key']!,
          _questionKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_questionKeyMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('correct')) {
      context.handle(
        _correctMeta,
        correct.isAcceptableOrUnknown(data['correct']!, _correctMeta),
      );
    } else if (isInserting) {
      context.missing(_correctMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QuizHistoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuizHistoryData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      questionKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_key'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day'],
      )!,
      correct: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}correct'],
      )!,
    );
  }

  @override
  $QuizHistoryTable createAlias(String alias) {
    return $QuizHistoryTable(attachedDatabase, alias);
  }
}

class QuizHistoryData extends DataClass implements Insertable<QuizHistoryData> {
  final int id;
  final String questionKey;
  final int day;
  final bool correct;
  const QuizHistoryData({
    required this.id,
    required this.questionKey,
    required this.day,
    required this.correct,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['question_key'] = Variable<String>(questionKey);
    map['day'] = Variable<int>(day);
    map['correct'] = Variable<bool>(correct);
    return map;
  }

  QuizHistoryCompanion toCompanion(bool nullToAbsent) {
    return QuizHistoryCompanion(
      id: Value(id),
      questionKey: Value(questionKey),
      day: Value(day),
      correct: Value(correct),
    );
  }

  factory QuizHistoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuizHistoryData(
      id: serializer.fromJson<int>(json['id']),
      questionKey: serializer.fromJson<String>(json['questionKey']),
      day: serializer.fromJson<int>(json['day']),
      correct: serializer.fromJson<bool>(json['correct']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'questionKey': serializer.toJson<String>(questionKey),
      'day': serializer.toJson<int>(day),
      'correct': serializer.toJson<bool>(correct),
    };
  }

  QuizHistoryData copyWith({
    int? id,
    String? questionKey,
    int? day,
    bool? correct,
  }) => QuizHistoryData(
    id: id ?? this.id,
    questionKey: questionKey ?? this.questionKey,
    day: day ?? this.day,
    correct: correct ?? this.correct,
  );
  QuizHistoryData copyWithCompanion(QuizHistoryCompanion data) {
    return QuizHistoryData(
      id: data.id.present ? data.id.value : this.id,
      questionKey: data.questionKey.present
          ? data.questionKey.value
          : this.questionKey,
      day: data.day.present ? data.day.value : this.day,
      correct: data.correct.present ? data.correct.value : this.correct,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuizHistoryData(')
          ..write('id: $id, ')
          ..write('questionKey: $questionKey, ')
          ..write('day: $day, ')
          ..write('correct: $correct')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, questionKey, day, correct);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuizHistoryData &&
          other.id == this.id &&
          other.questionKey == this.questionKey &&
          other.day == this.day &&
          other.correct == this.correct);
}

class QuizHistoryCompanion extends UpdateCompanion<QuizHistoryData> {
  final Value<int> id;
  final Value<String> questionKey;
  final Value<int> day;
  final Value<bool> correct;
  const QuizHistoryCompanion({
    this.id = const Value.absent(),
    this.questionKey = const Value.absent(),
    this.day = const Value.absent(),
    this.correct = const Value.absent(),
  });
  QuizHistoryCompanion.insert({
    this.id = const Value.absent(),
    required String questionKey,
    required int day,
    required bool correct,
  }) : questionKey = Value(questionKey),
       day = Value(day),
       correct = Value(correct);
  static Insertable<QuizHistoryData> custom({
    Expression<int>? id,
    Expression<String>? questionKey,
    Expression<int>? day,
    Expression<bool>? correct,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (questionKey != null) 'question_key': questionKey,
      if (day != null) 'day': day,
      if (correct != null) 'correct': correct,
    });
  }

  QuizHistoryCompanion copyWith({
    Value<int>? id,
    Value<String>? questionKey,
    Value<int>? day,
    Value<bool>? correct,
  }) {
    return QuizHistoryCompanion(
      id: id ?? this.id,
      questionKey: questionKey ?? this.questionKey,
      day: day ?? this.day,
      correct: correct ?? this.correct,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (questionKey.present) {
      map['question_key'] = Variable<String>(questionKey.value);
    }
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    if (correct.present) {
      map['correct'] = Variable<bool>(correct.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuizHistoryCompanion(')
          ..write('id: $id, ')
          ..write('questionKey: $questionKey, ')
          ..write('day: $day, ')
          ..write('correct: $correct')
          ..write(')'))
        .toString();
  }
}

class $EpisodesTable extends Episodes with TableInfo<$EpisodesTable, Episode> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EpisodesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seenMeta = const VerificationMeta('seen');
  @override
  late final GeneratedColumn<bool> seen = GeneratedColumn<bool>(
    'seen',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("seen" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [key, content, seen];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'episodes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Episode> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('seen')) {
      context.handle(
        _seenMeta,
        seen.isAcceptableOrUnknown(data['seen']!, _seenMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Episode map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Episode(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      seen: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}seen'],
      )!,
    );
  }

  @override
  $EpisodesTable createAlias(String alias) {
    return $EpisodesTable(attachedDatabase, alias);
  }
}

class Episode extends DataClass implements Insertable<Episode> {
  /// 'week:DAY' or 'cycle:DAY'.
  final String key;
  final String content;
  final bool seen;
  const Episode({required this.key, required this.content, required this.seen});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['content'] = Variable<String>(content);
    map['seen'] = Variable<bool>(seen);
    return map;
  }

  EpisodesCompanion toCompanion(bool nullToAbsent) {
    return EpisodesCompanion(
      key: Value(key),
      content: Value(content),
      seen: Value(seen),
    );
  }

  factory Episode.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Episode(
      key: serializer.fromJson<String>(json['key']),
      content: serializer.fromJson<String>(json['content']),
      seen: serializer.fromJson<bool>(json['seen']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'content': serializer.toJson<String>(content),
      'seen': serializer.toJson<bool>(seen),
    };
  }

  Episode copyWith({String? key, String? content, bool? seen}) => Episode(
    key: key ?? this.key,
    content: content ?? this.content,
    seen: seen ?? this.seen,
  );
  Episode copyWithCompanion(EpisodesCompanion data) {
    return Episode(
      key: data.key.present ? data.key.value : this.key,
      content: data.content.present ? data.content.value : this.content,
      seen: data.seen.present ? data.seen.value : this.seen,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Episode(')
          ..write('key: $key, ')
          ..write('content: $content, ')
          ..write('seen: $seen')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, content, seen);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Episode &&
          other.key == this.key &&
          other.content == this.content &&
          other.seen == this.seen);
}

class EpisodesCompanion extends UpdateCompanion<Episode> {
  final Value<String> key;
  final Value<String> content;
  final Value<bool> seen;
  final Value<int> rowid;
  const EpisodesCompanion({
    this.key = const Value.absent(),
    this.content = const Value.absent(),
    this.seen = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EpisodesCompanion.insert({
    required String key,
    required String content,
    this.seen = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       content = Value(content);
  static Insertable<Episode> custom({
    Expression<String>? key,
    Expression<String>? content,
    Expression<bool>? seen,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (content != null) 'content': content,
      if (seen != null) 'seen': seen,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EpisodesCompanion copyWith({
    Value<String>? key,
    Value<String>? content,
    Value<bool>? seen,
    Value<int>? rowid,
  }) {
    return EpisodesCompanion(
      key: key ?? this.key,
      content: content ?? this.content,
      seen: seen ?? this.seen,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (seen.present) {
      map['seen'] = Variable<bool>(seen.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EpisodesCompanion(')
          ..write('key: $key, ')
          ..write('content: $content, ')
          ..write('seen: $seen, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReviewsTable extends Reviews with TableInfo<$ReviewsTable, Review> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<int> day = GeneratedColumn<int>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [day];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reviews';
  @override
  VerificationContext validateIntegrity(
    Insertable<Review> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day};
  @override
  Review map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Review(
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day'],
      )!,
    );
  }

  @override
  $ReviewsTable createAlias(String alias) {
    return $ReviewsTable(attachedDatabase, alias);
  }
}

class Review extends DataClass implements Insertable<Review> {
  final int day;
  const Review({required this.day});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<int>(day);
    return map;
  }

  ReviewsCompanion toCompanion(bool nullToAbsent) {
    return ReviewsCompanion(day: Value(day));
  }

  factory Review.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Review(day: serializer.fromJson<int>(json['day']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'day': serializer.toJson<int>(day)};
  }

  Review copyWith({int? day}) => Review(day: day ?? this.day);
  Review copyWithCompanion(ReviewsCompanion data) {
    return Review(day: data.day.present ? data.day.value : this.day);
  }

  @override
  String toString() {
    return (StringBuffer('Review(')
          ..write('day: $day')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => day.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Review && other.day == this.day);
}

class ReviewsCompanion extends UpdateCompanion<Review> {
  final Value<int> day;
  const ReviewsCompanion({this.day = const Value.absent()});
  ReviewsCompanion.insert({this.day = const Value.absent()});
  static Insertable<Review> custom({Expression<int>? day}) {
    return RawValuesInsertable({if (day != null) 'day': day});
  }

  ReviewsCompanion copyWith({Value<int>? day}) {
    return ReviewsCompanion(day: day ?? this.day);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewsCompanion(')
          ..write('day: $day')
          ..write(')'))
        .toString();
  }
}

class $OdometerTable extends Odometer
    with TableInfo<$OdometerTable, OdometerData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OdometerTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _commitmentIdMeta = const VerificationMeta(
    'commitmentId',
  );
  @override
  late final GeneratedColumn<int> commitmentId = GeneratedColumn<int>(
    'commitment_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<int> day = GeneratedColumn<int>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kmMeta = const VerificationMeta('km');
  @override
  late final GeneratedColumn<int> km = GeneratedColumn<int>(
    'km',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, commitmentId, day, km];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'odometer';
  @override
  VerificationContext validateIntegrity(
    Insertable<OdometerData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('commitment_id')) {
      context.handle(
        _commitmentIdMeta,
        commitmentId.isAcceptableOrUnknown(
          data['commitment_id']!,
          _commitmentIdMeta,
        ),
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
    if (data.containsKey('km')) {
      context.handle(_kmMeta, km.isAcceptableOrUnknown(data['km']!, _kmMeta));
    } else if (isInserting) {
      context.missing(_kmMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OdometerData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OdometerData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      commitmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}commitment_id'],
      ),
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day'],
      )!,
      km: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}km'],
      )!,
    );
  }

  @override
  $OdometerTable createAlias(String alias) {
    return $OdometerTable(attachedDatabase, alias);
  }
}

class OdometerData extends DataClass implements Insertable<OdometerData> {
  final int id;
  final int? commitmentId;
  final int day;
  final int km;
  const OdometerData({
    required this.id,
    this.commitmentId,
    required this.day,
    required this.km,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || commitmentId != null) {
      map['commitment_id'] = Variable<int>(commitmentId);
    }
    map['day'] = Variable<int>(day);
    map['km'] = Variable<int>(km);
    return map;
  }

  OdometerCompanion toCompanion(bool nullToAbsent) {
    return OdometerCompanion(
      id: Value(id),
      commitmentId: commitmentId == null && nullToAbsent
          ? const Value.absent()
          : Value(commitmentId),
      day: Value(day),
      km: Value(km),
    );
  }

  factory OdometerData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OdometerData(
      id: serializer.fromJson<int>(json['id']),
      commitmentId: serializer.fromJson<int?>(json['commitmentId']),
      day: serializer.fromJson<int>(json['day']),
      km: serializer.fromJson<int>(json['km']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'commitmentId': serializer.toJson<int?>(commitmentId),
      'day': serializer.toJson<int>(day),
      'km': serializer.toJson<int>(km),
    };
  }

  OdometerData copyWith({
    int? id,
    Value<int?> commitmentId = const Value.absent(),
    int? day,
    int? km,
  }) => OdometerData(
    id: id ?? this.id,
    commitmentId: commitmentId.present ? commitmentId.value : this.commitmentId,
    day: day ?? this.day,
    km: km ?? this.km,
  );
  OdometerData copyWithCompanion(OdometerCompanion data) {
    return OdometerData(
      id: data.id.present ? data.id.value : this.id,
      commitmentId: data.commitmentId.present
          ? data.commitmentId.value
          : this.commitmentId,
      day: data.day.present ? data.day.value : this.day,
      km: data.km.present ? data.km.value : this.km,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OdometerData(')
          ..write('id: $id, ')
          ..write('commitmentId: $commitmentId, ')
          ..write('day: $day, ')
          ..write('km: $km')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, commitmentId, day, km);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OdometerData &&
          other.id == this.id &&
          other.commitmentId == this.commitmentId &&
          other.day == this.day &&
          other.km == this.km);
}

class OdometerCompanion extends UpdateCompanion<OdometerData> {
  final Value<int> id;
  final Value<int?> commitmentId;
  final Value<int> day;
  final Value<int> km;
  const OdometerCompanion({
    this.id = const Value.absent(),
    this.commitmentId = const Value.absent(),
    this.day = const Value.absent(),
    this.km = const Value.absent(),
  });
  OdometerCompanion.insert({
    this.id = const Value.absent(),
    this.commitmentId = const Value.absent(),
    required int day,
    required int km,
  }) : day = Value(day),
       km = Value(km);
  static Insertable<OdometerData> custom({
    Expression<int>? id,
    Expression<int>? commitmentId,
    Expression<int>? day,
    Expression<int>? km,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (commitmentId != null) 'commitment_id': commitmentId,
      if (day != null) 'day': day,
      if (km != null) 'km': km,
    });
  }

  OdometerCompanion copyWith({
    Value<int>? id,
    Value<int?>? commitmentId,
    Value<int>? day,
    Value<int>? km,
  }) {
    return OdometerCompanion(
      id: id ?? this.id,
      commitmentId: commitmentId ?? this.commitmentId,
      day: day ?? this.day,
      km: km ?? this.km,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (commitmentId.present) {
      map['commitment_id'] = Variable<int>(commitmentId.value);
    }
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    if (km.present) {
      map['km'] = Variable<int>(km.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OdometerCompanion(')
          ..write('id: $id, ')
          ..write('commitmentId: $commitmentId, ')
          ..write('day: $day, ')
          ..write('km: $km')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String value;
  const Setting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  Setting copyWith({String? key, String? value}) =>
      Setting(key: key ?? this.key, value: value ?? this.value);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting && other.key == this.key && other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<Setting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DebtsTable extends Debts with TableInfo<$DebtsTable, Debt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DebtsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _friendMeta = const VerificationMeta('friend');
  @override
  late final GeneratedColumn<String> friend = GeneratedColumn<String>(
    'friend',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountPaiseMeta = const VerificationMeta(
    'amountPaise',
  );
  @override
  late final GeneratedColumn<int> amountPaise = GeneratedColumn<int>(
    'amount_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  @override
  late final GeneratedColumn<int> transactionId = GeneratedColumn<int>(
    'transaction_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdDayMeta = const VerificationMeta(
    'createdDay',
  );
  @override
  late final GeneratedColumn<int> createdDay = GeneratedColumn<int>(
    'created_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _closedDayMeta = const VerificationMeta(
    'closedDay',
  );
  @override
  late final GeneratedColumn<int> closedDay = GeneratedColumn<int>(
    'closed_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    friend,
    amountPaise,
    transactionId,
    createdDay,
    closedDay,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'debts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Debt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('friend')) {
      context.handle(
        _friendMeta,
        friend.isAcceptableOrUnknown(data['friend']!, _friendMeta),
      );
    } else if (isInserting) {
      context.missing(_friendMeta);
    }
    if (data.containsKey('amount_paise')) {
      context.handle(
        _amountPaiseMeta,
        amountPaise.isAcceptableOrUnknown(
          data['amount_paise']!,
          _amountPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountPaiseMeta);
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transactionIdMeta);
    }
    if (data.containsKey('created_day')) {
      context.handle(
        _createdDayMeta,
        createdDay.isAcceptableOrUnknown(data['created_day']!, _createdDayMeta),
      );
    } else if (isInserting) {
      context.missing(_createdDayMeta);
    }
    if (data.containsKey('closed_day')) {
      context.handle(
        _closedDayMeta,
        closedDay.isAcceptableOrUnknown(data['closed_day']!, _closedDayMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Debt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Debt(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      friend: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}friend'],
      )!,
      amountPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_paise'],
      )!,
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}transaction_id'],
      )!,
      createdDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_day'],
      )!,
      closedDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}closed_day'],
      ),
    );
  }

  @override
  $DebtsTable createAlias(String alias) {
    return $DebtsTable(attachedDatabase, alias);
  }
}

class Debt extends DataClass implements Insertable<Debt> {
  final int id;
  final String friend;
  final int amountPaise;

  /// The payment the share belongs to.
  final int transactionId;
  final int createdDay;

  /// Set when it was let go without being paid.
  final int? closedDay;
  const Debt({
    required this.id,
    required this.friend,
    required this.amountPaise,
    required this.transactionId,
    required this.createdDay,
    this.closedDay,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['friend'] = Variable<String>(friend);
    map['amount_paise'] = Variable<int>(amountPaise);
    map['transaction_id'] = Variable<int>(transactionId);
    map['created_day'] = Variable<int>(createdDay);
    if (!nullToAbsent || closedDay != null) {
      map['closed_day'] = Variable<int>(closedDay);
    }
    return map;
  }

  DebtsCompanion toCompanion(bool nullToAbsent) {
    return DebtsCompanion(
      id: Value(id),
      friend: Value(friend),
      amountPaise: Value(amountPaise),
      transactionId: Value(transactionId),
      createdDay: Value(createdDay),
      closedDay: closedDay == null && nullToAbsent
          ? const Value.absent()
          : Value(closedDay),
    );
  }

  factory Debt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Debt(
      id: serializer.fromJson<int>(json['id']),
      friend: serializer.fromJson<String>(json['friend']),
      amountPaise: serializer.fromJson<int>(json['amountPaise']),
      transactionId: serializer.fromJson<int>(json['transactionId']),
      createdDay: serializer.fromJson<int>(json['createdDay']),
      closedDay: serializer.fromJson<int?>(json['closedDay']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'friend': serializer.toJson<String>(friend),
      'amountPaise': serializer.toJson<int>(amountPaise),
      'transactionId': serializer.toJson<int>(transactionId),
      'createdDay': serializer.toJson<int>(createdDay),
      'closedDay': serializer.toJson<int?>(closedDay),
    };
  }

  Debt copyWith({
    int? id,
    String? friend,
    int? amountPaise,
    int? transactionId,
    int? createdDay,
    Value<int?> closedDay = const Value.absent(),
  }) => Debt(
    id: id ?? this.id,
    friend: friend ?? this.friend,
    amountPaise: amountPaise ?? this.amountPaise,
    transactionId: transactionId ?? this.transactionId,
    createdDay: createdDay ?? this.createdDay,
    closedDay: closedDay.present ? closedDay.value : this.closedDay,
  );
  Debt copyWithCompanion(DebtsCompanion data) {
    return Debt(
      id: data.id.present ? data.id.value : this.id,
      friend: data.friend.present ? data.friend.value : this.friend,
      amountPaise: data.amountPaise.present
          ? data.amountPaise.value
          : this.amountPaise,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      createdDay: data.createdDay.present
          ? data.createdDay.value
          : this.createdDay,
      closedDay: data.closedDay.present ? data.closedDay.value : this.closedDay,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Debt(')
          ..write('id: $id, ')
          ..write('friend: $friend, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('transactionId: $transactionId, ')
          ..write('createdDay: $createdDay, ')
          ..write('closedDay: $closedDay')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    friend,
    amountPaise,
    transactionId,
    createdDay,
    closedDay,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Debt &&
          other.id == this.id &&
          other.friend == this.friend &&
          other.amountPaise == this.amountPaise &&
          other.transactionId == this.transactionId &&
          other.createdDay == this.createdDay &&
          other.closedDay == this.closedDay);
}

class DebtsCompanion extends UpdateCompanion<Debt> {
  final Value<int> id;
  final Value<String> friend;
  final Value<int> amountPaise;
  final Value<int> transactionId;
  final Value<int> createdDay;
  final Value<int?> closedDay;
  const DebtsCompanion({
    this.id = const Value.absent(),
    this.friend = const Value.absent(),
    this.amountPaise = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.createdDay = const Value.absent(),
    this.closedDay = const Value.absent(),
  });
  DebtsCompanion.insert({
    this.id = const Value.absent(),
    required String friend,
    required int amountPaise,
    required int transactionId,
    required int createdDay,
    this.closedDay = const Value.absent(),
  }) : friend = Value(friend),
       amountPaise = Value(amountPaise),
       transactionId = Value(transactionId),
       createdDay = Value(createdDay);
  static Insertable<Debt> custom({
    Expression<int>? id,
    Expression<String>? friend,
    Expression<int>? amountPaise,
    Expression<int>? transactionId,
    Expression<int>? createdDay,
    Expression<int>? closedDay,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (friend != null) 'friend': friend,
      if (amountPaise != null) 'amount_paise': amountPaise,
      if (transactionId != null) 'transaction_id': transactionId,
      if (createdDay != null) 'created_day': createdDay,
      if (closedDay != null) 'closed_day': closedDay,
    });
  }

  DebtsCompanion copyWith({
    Value<int>? id,
    Value<String>? friend,
    Value<int>? amountPaise,
    Value<int>? transactionId,
    Value<int>? createdDay,
    Value<int?>? closedDay,
  }) {
    return DebtsCompanion(
      id: id ?? this.id,
      friend: friend ?? this.friend,
      amountPaise: amountPaise ?? this.amountPaise,
      transactionId: transactionId ?? this.transactionId,
      createdDay: createdDay ?? this.createdDay,
      closedDay: closedDay ?? this.closedDay,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (friend.present) {
      map['friend'] = Variable<String>(friend.value);
    }
    if (amountPaise.present) {
      map['amount_paise'] = Variable<int>(amountPaise.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<int>(transactionId.value);
    }
    if (createdDay.present) {
      map['created_day'] = Variable<int>(createdDay.value);
    }
    if (closedDay.present) {
      map['closed_day'] = Variable<int>(closedDay.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DebtsCompanion(')
          ..write('id: $id, ')
          ..write('friend: $friend, ')
          ..write('amountPaise: $amountPaise, ')
          ..write('transactionId: $transactionId, ')
          ..write('createdDay: $createdDay, ')
          ..write('closedDay: $closedDay')
          ..write(')'))
        .toString();
  }
}

class $DebtPaymentsTable extends DebtPayments
    with TableInfo<$DebtPaymentsTable, DebtPayment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DebtPaymentsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _debtIdMeta = const VerificationMeta('debtId');
  @override
  late final GeneratedColumn<int> debtId = GeneratedColumn<int>(
    'debt_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  @override
  late final GeneratedColumn<int> transactionId = GeneratedColumn<int>(
    'transaction_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountPaiseMeta = const VerificationMeta(
    'amountPaise',
  );
  @override
  late final GeneratedColumn<int> amountPaise = GeneratedColumn<int>(
    'amount_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    debtId,
    transactionId,
    amountPaise,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'debt_payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<DebtPayment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('debt_id')) {
      context.handle(
        _debtIdMeta,
        debtId.isAcceptableOrUnknown(data['debt_id']!, _debtIdMeta),
      );
    } else if (isInserting) {
      context.missing(_debtIdMeta);
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transactionIdMeta);
    }
    if (data.containsKey('amount_paise')) {
      context.handle(
        _amountPaiseMeta,
        amountPaise.isAcceptableOrUnknown(
          data['amount_paise']!,
          _amountPaiseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountPaiseMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DebtPayment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DebtPayment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      debtId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}debt_id'],
      )!,
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}transaction_id'],
      )!,
      amountPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_paise'],
      )!,
    );
  }

  @override
  $DebtPaymentsTable createAlias(String alias) {
    return $DebtPaymentsTable(attachedDatabase, alias);
  }
}

class DebtPayment extends DataClass implements Insertable<DebtPayment> {
  final int id;
  final int debtId;
  final int transactionId;
  final int amountPaise;
  const DebtPayment({
    required this.id,
    required this.debtId,
    required this.transactionId,
    required this.amountPaise,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['debt_id'] = Variable<int>(debtId);
    map['transaction_id'] = Variable<int>(transactionId);
    map['amount_paise'] = Variable<int>(amountPaise);
    return map;
  }

  DebtPaymentsCompanion toCompanion(bool nullToAbsent) {
    return DebtPaymentsCompanion(
      id: Value(id),
      debtId: Value(debtId),
      transactionId: Value(transactionId),
      amountPaise: Value(amountPaise),
    );
  }

  factory DebtPayment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DebtPayment(
      id: serializer.fromJson<int>(json['id']),
      debtId: serializer.fromJson<int>(json['debtId']),
      transactionId: serializer.fromJson<int>(json['transactionId']),
      amountPaise: serializer.fromJson<int>(json['amountPaise']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'debtId': serializer.toJson<int>(debtId),
      'transactionId': serializer.toJson<int>(transactionId),
      'amountPaise': serializer.toJson<int>(amountPaise),
    };
  }

  DebtPayment copyWith({
    int? id,
    int? debtId,
    int? transactionId,
    int? amountPaise,
  }) => DebtPayment(
    id: id ?? this.id,
    debtId: debtId ?? this.debtId,
    transactionId: transactionId ?? this.transactionId,
    amountPaise: amountPaise ?? this.amountPaise,
  );
  DebtPayment copyWithCompanion(DebtPaymentsCompanion data) {
    return DebtPayment(
      id: data.id.present ? data.id.value : this.id,
      debtId: data.debtId.present ? data.debtId.value : this.debtId,
      transactionId: data.transactionId.present
          ? data.transactionId.value
          : this.transactionId,
      amountPaise: data.amountPaise.present
          ? data.amountPaise.value
          : this.amountPaise,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DebtPayment(')
          ..write('id: $id, ')
          ..write('debtId: $debtId, ')
          ..write('transactionId: $transactionId, ')
          ..write('amountPaise: $amountPaise')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, debtId, transactionId, amountPaise);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DebtPayment &&
          other.id == this.id &&
          other.debtId == this.debtId &&
          other.transactionId == this.transactionId &&
          other.amountPaise == this.amountPaise);
}

class DebtPaymentsCompanion extends UpdateCompanion<DebtPayment> {
  final Value<int> id;
  final Value<int> debtId;
  final Value<int> transactionId;
  final Value<int> amountPaise;
  const DebtPaymentsCompanion({
    this.id = const Value.absent(),
    this.debtId = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.amountPaise = const Value.absent(),
  });
  DebtPaymentsCompanion.insert({
    this.id = const Value.absent(),
    required int debtId,
    required int transactionId,
    required int amountPaise,
  }) : debtId = Value(debtId),
       transactionId = Value(transactionId),
       amountPaise = Value(amountPaise);
  static Insertable<DebtPayment> custom({
    Expression<int>? id,
    Expression<int>? debtId,
    Expression<int>? transactionId,
    Expression<int>? amountPaise,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (debtId != null) 'debt_id': debtId,
      if (transactionId != null) 'transaction_id': transactionId,
      if (amountPaise != null) 'amount_paise': amountPaise,
    });
  }

  DebtPaymentsCompanion copyWith({
    Value<int>? id,
    Value<int>? debtId,
    Value<int>? transactionId,
    Value<int>? amountPaise,
  }) {
    return DebtPaymentsCompanion(
      id: id ?? this.id,
      debtId: debtId ?? this.debtId,
      transactionId: transactionId ?? this.transactionId,
      amountPaise: amountPaise ?? this.amountPaise,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (debtId.present) {
      map['debt_id'] = Variable<int>(debtId.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<int>(transactionId.value);
    }
    if (amountPaise.present) {
      map['amount_paise'] = Variable<int>(amountPaise.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DebtPaymentsCompanion(')
          ..write('id: $id, ')
          ..write('debtId: $debtId, ')
          ..write('transactionId: $transactionId, ')
          ..write('amountPaise: $amountPaise')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDb extends GeneratedDatabase {
  _$AppDb(QueryExecutor e) : super(e);
  $AppDbManager get managers => $AppDbManager(this);
  late final $TransactionsTable transactions = $TransactionsTable(this);
  late final $SplitItemsTable splitItems = $SplitItemsTable(this);
  late final $MerchantsTable merchants = $MerchantsTable(this);
  late final $PlacesTable places = $PlacesTable(this);
  late final $AccountsTable accounts = $AccountsTable(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $CommitmentsTable commitments = $CommitmentsTable(this);
  late final $CommitmentPaymentsTable commitmentPayments =
      $CommitmentPaymentsTable(this);
  late final $CyclesTable cycles = $CyclesTable(this);
  late final $GoalsTable goals = $GoalsTable(this);
  late final $XpEventsTable xpEvents = $XpEventsTable(this);
  late final $RewardsTable rewards = $RewardsTable(this);
  late final $QuizHistoryTable quizHistory = $QuizHistoryTable(this);
  late final $EpisodesTable episodes = $EpisodesTable(this);
  late final $ReviewsTable reviews = $ReviewsTable(this);
  late final $OdometerTable odometer = $OdometerTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $DebtsTable debts = $DebtsTable(this);
  late final $DebtPaymentsTable debtPayments = $DebtPaymentsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    transactions,
    splitItems,
    merchants,
    places,
    accounts,
    categories,
    commitments,
    commitmentPayments,
    cycles,
    goals,
    xpEvents,
    rewards,
    quizHistory,
    episodes,
    reviews,
    odometer,
    settings,
    debts,
    debtPayments,
  ];
}

typedef $$TransactionsTableCreateCompanionBuilder =
    TransactionsCompanion Function({
      Value<int> id,
      required int amountPaise,
      required String direction,
      required String type,
      Value<int?> categoryId,
      Value<int?> merchantId,
      Value<int?> accountId,
      required int occurredAt,
      required int tzOffset,
      Value<String> source,
      Value<String?> upiRef,
      Value<int?> placeId,
      Value<int?> commitmentId,
      Value<String> note,
      Value<String> status,
      Value<String?> uniqueKey,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
    });
typedef $$TransactionsTableUpdateCompanionBuilder =
    TransactionsCompanion Function({
      Value<int> id,
      Value<int> amountPaise,
      Value<String> direction,
      Value<String> type,
      Value<int?> categoryId,
      Value<int?> merchantId,
      Value<int?> accountId,
      Value<int> occurredAt,
      Value<int> tzOffset,
      Value<String> source,
      Value<String?> upiRef,
      Value<int?> placeId,
      Value<int?> commitmentId,
      Value<String> note,
      Value<String> status,
      Value<String?> uniqueKey,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
    });

class $$TransactionsTableFilterComposer
    extends Composer<_$AppDb, $TransactionsTable> {
  $$TransactionsTableFilterComposer({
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

  ColumnFilters<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get merchantId => $composableBuilder(
    column: $table.merchantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tzOffset => $composableBuilder(
    column: $table.tzOffset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get upiRef => $composableBuilder(
    column: $table.upiRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get placeId => $composableBuilder(
    column: $table.placeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get commitmentId => $composableBuilder(
    column: $table.commitmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uniqueKey => $composableBuilder(
    column: $table.uniqueKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TransactionsTableOrderingComposer
    extends Composer<_$AppDb, $TransactionsTable> {
  $$TransactionsTableOrderingComposer({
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

  ColumnOrderings<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get merchantId => $composableBuilder(
    column: $table.merchantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tzOffset => $composableBuilder(
    column: $table.tzOffset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get upiRef => $composableBuilder(
    column: $table.upiRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get placeId => $composableBuilder(
    column: $table.placeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get commitmentId => $composableBuilder(
    column: $table.commitmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uniqueKey => $composableBuilder(
    column: $table.uniqueKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TransactionsTableAnnotationComposer
    extends Composer<_$AppDb, $TransactionsTable> {
  $$TransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => column,
  );

  GeneratedColumn<String> get direction =>
      $composableBuilder(column: $table.direction, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get merchantId => $composableBuilder(
    column: $table.merchantId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get tzOffset =>
      $composableBuilder(column: $table.tzOffset, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get upiRef =>
      $composableBuilder(column: $table.upiRef, builder: (column) => column);

  GeneratedColumn<int> get placeId =>
      $composableBuilder(column: $table.placeId, builder: (column) => column);

  GeneratedColumn<int> get commitmentId => $composableBuilder(
    column: $table.commitmentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get uniqueKey =>
      $composableBuilder(column: $table.uniqueKey, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$TransactionsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $TransactionsTable,
          Tx,
          $$TransactionsTableFilterComposer,
          $$TransactionsTableOrderingComposer,
          $$TransactionsTableAnnotationComposer,
          $$TransactionsTableCreateCompanionBuilder,
          $$TransactionsTableUpdateCompanionBuilder,
          (Tx, BaseReferences<_$AppDb, $TransactionsTable, Tx>),
          Tx,
          PrefetchHooks Function()
        > {
  $$TransactionsTableTableManager(_$AppDb db, $TransactionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> amountPaise = const Value.absent(),
                Value<String> direction = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int?> categoryId = const Value.absent(),
                Value<int?> merchantId = const Value.absent(),
                Value<int?> accountId = const Value.absent(),
                Value<int> occurredAt = const Value.absent(),
                Value<int> tzOffset = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> upiRef = const Value.absent(),
                Value<int?> placeId = const Value.absent(),
                Value<int?> commitmentId = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> uniqueKey = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
              }) => TransactionsCompanion(
                id: id,
                amountPaise: amountPaise,
                direction: direction,
                type: type,
                categoryId: categoryId,
                merchantId: merchantId,
                accountId: accountId,
                occurredAt: occurredAt,
                tzOffset: tzOffset,
                source: source,
                upiRef: upiRef,
                placeId: placeId,
                commitmentId: commitmentId,
                note: note,
                status: status,
                uniqueKey: uniqueKey,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int amountPaise,
                required String direction,
                required String type,
                Value<int?> categoryId = const Value.absent(),
                Value<int?> merchantId = const Value.absent(),
                Value<int?> accountId = const Value.absent(),
                required int occurredAt,
                required int tzOffset,
                Value<String> source = const Value.absent(),
                Value<String?> upiRef = const Value.absent(),
                Value<int?> placeId = const Value.absent(),
                Value<int?> commitmentId = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> uniqueKey = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
              }) => TransactionsCompanion.insert(
                id: id,
                amountPaise: amountPaise,
                direction: direction,
                type: type,
                categoryId: categoryId,
                merchantId: merchantId,
                accountId: accountId,
                occurredAt: occurredAt,
                tzOffset: tzOffset,
                source: source,
                upiRef: upiRef,
                placeId: placeId,
                commitmentId: commitmentId,
                note: note,
                status: status,
                uniqueKey: uniqueKey,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TransactionsTable, Tx>(table),
                  BaseReferences<_$AppDb, $TransactionsTable, Tx>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $TransactionsTable,
      Tx,
      $$TransactionsTableFilterComposer,
      $$TransactionsTableOrderingComposer,
      $$TransactionsTableAnnotationComposer,
      $$TransactionsTableCreateCompanionBuilder,
      $$TransactionsTableUpdateCompanionBuilder,
      (Tx, BaseReferences<_$AppDb, $TransactionsTable, Tx>),
      Tx,
      PrefetchHooks Function()
    >;
typedef $$SplitItemsTableCreateCompanionBuilder = SplitItemsCompanion Function({
  Value<int> id,
  required int transactionId,
  required int categoryId,
  required int amountPaise,
});
typedef $$SplitItemsTableUpdateCompanionBuilder = SplitItemsCompanion Function({
  Value<int> id,
  Value<int> transactionId,
  Value<int> categoryId,
  Value<int> amountPaise,
});

class $$SplitItemsTableFilterComposer
    extends Composer<_$AppDb, $SplitItemsTable> {
  $$SplitItemsTableFilterComposer({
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

  ColumnFilters<int> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SplitItemsTableOrderingComposer
    extends Composer<_$AppDb, $SplitItemsTable> {
  $$SplitItemsTableOrderingComposer({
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

  ColumnOrderings<int> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SplitItemsTableAnnotationComposer
    extends Composer<_$AppDb, $SplitItemsTable> {
  $$SplitItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => column,
  );
}

class $$SplitItemsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $SplitItemsTable,
          SplitItem,
          $$SplitItemsTableFilterComposer,
          $$SplitItemsTableOrderingComposer,
          $$SplitItemsTableAnnotationComposer,
          $$SplitItemsTableCreateCompanionBuilder,
          $$SplitItemsTableUpdateCompanionBuilder,
          (SplitItem, BaseReferences<_$AppDb, $SplitItemsTable, SplitItem>),
          SplitItem,
          PrefetchHooks Function()
        > {
  $$SplitItemsTableTableManager(_$AppDb db, $SplitItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SplitItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SplitItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SplitItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> transactionId = const Value.absent(),
                Value<int> categoryId = const Value.absent(),
                Value<int> amountPaise = const Value.absent(),
              }) => SplitItemsCompanion(
                id: id,
                transactionId: transactionId,
                categoryId: categoryId,
                amountPaise: amountPaise,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int transactionId,
                required int categoryId,
                required int amountPaise,
              }) => SplitItemsCompanion.insert(
                id: id,
                transactionId: transactionId,
                categoryId: categoryId,
                amountPaise: amountPaise,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SplitItemsTable, SplitItem>(table),
                  BaseReferences<_$AppDb, $SplitItemsTable, SplitItem>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SplitItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $SplitItemsTable,
      SplitItem,
      $$SplitItemsTableFilterComposer,
      $$SplitItemsTableOrderingComposer,
      $$SplitItemsTableAnnotationComposer,
      $$SplitItemsTableCreateCompanionBuilder,
      $$SplitItemsTableUpdateCompanionBuilder,
      (SplitItem, BaseReferences<_$AppDb, $SplitItemsTable, SplitItem>),
      SplitItem,
      PrefetchHooks Function()
    >;
typedef $$MerchantsTableCreateCompanionBuilder = MerchantsCompanion Function({
  Value<int> id,
  required String name,
  Value<String> aliases,
  Value<int?> defaultCategoryId,
  Value<int?> defaultPlaceId,
  Value<bool> isOnline,
  Value<int> confirmations,
  Value<int> placeConfirmations,
});
typedef $$MerchantsTableUpdateCompanionBuilder = MerchantsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> aliases,
  Value<int?> defaultCategoryId,
  Value<int?> defaultPlaceId,
  Value<bool> isOnline,
  Value<int> confirmations,
  Value<int> placeConfirmations,
});

class $$MerchantsTableFilterComposer
    extends Composer<_$AppDb, $MerchantsTable> {
  $$MerchantsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aliases => $composableBuilder(
    column: $table.aliases,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultCategoryId => $composableBuilder(
    column: $table.defaultCategoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultPlaceId => $composableBuilder(
    column: $table.defaultPlaceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isOnline => $composableBuilder(
    column: $table.isOnline,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get confirmations => $composableBuilder(
    column: $table.confirmations,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get placeConfirmations => $composableBuilder(
    column: $table.placeConfirmations,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MerchantsTableOrderingComposer
    extends Composer<_$AppDb, $MerchantsTable> {
  $$MerchantsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aliases => $composableBuilder(
    column: $table.aliases,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultCategoryId => $composableBuilder(
    column: $table.defaultCategoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultPlaceId => $composableBuilder(
    column: $table.defaultPlaceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isOnline => $composableBuilder(
    column: $table.isOnline,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get confirmations => $composableBuilder(
    column: $table.confirmations,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get placeConfirmations => $composableBuilder(
    column: $table.placeConfirmations,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MerchantsTableAnnotationComposer
    extends Composer<_$AppDb, $MerchantsTable> {
  $$MerchantsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get aliases =>
      $composableBuilder(column: $table.aliases, builder: (column) => column);

  GeneratedColumn<int> get defaultCategoryId => $composableBuilder(
    column: $table.defaultCategoryId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get defaultPlaceId => $composableBuilder(
    column: $table.defaultPlaceId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isOnline =>
      $composableBuilder(column: $table.isOnline, builder: (column) => column);

  GeneratedColumn<int> get confirmations => $composableBuilder(
    column: $table.confirmations,
    builder: (column) => column,
  );

  GeneratedColumn<int> get placeConfirmations => $composableBuilder(
    column: $table.placeConfirmations,
    builder: (column) => column,
  );
}

class $$MerchantsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $MerchantsTable,
          Merchant,
          $$MerchantsTableFilterComposer,
          $$MerchantsTableOrderingComposer,
          $$MerchantsTableAnnotationComposer,
          $$MerchantsTableCreateCompanionBuilder,
          $$MerchantsTableUpdateCompanionBuilder,
          (Merchant, BaseReferences<_$AppDb, $MerchantsTable, Merchant>),
          Merchant,
          PrefetchHooks Function()
        > {
  $$MerchantsTableTableManager(_$AppDb db, $MerchantsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MerchantsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MerchantsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MerchantsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> aliases = const Value.absent(),
                Value<int?> defaultCategoryId = const Value.absent(),
                Value<int?> defaultPlaceId = const Value.absent(),
                Value<bool> isOnline = const Value.absent(),
                Value<int> confirmations = const Value.absent(),
                Value<int> placeConfirmations = const Value.absent(),
              }) => MerchantsCompanion(
                id: id,
                name: name,
                aliases: aliases,
                defaultCategoryId: defaultCategoryId,
                defaultPlaceId: defaultPlaceId,
                isOnline: isOnline,
                confirmations: confirmations,
                placeConfirmations: placeConfirmations,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String> aliases = const Value.absent(),
                Value<int?> defaultCategoryId = const Value.absent(),
                Value<int?> defaultPlaceId = const Value.absent(),
                Value<bool> isOnline = const Value.absent(),
                Value<int> confirmations = const Value.absent(),
                Value<int> placeConfirmations = const Value.absent(),
              }) => MerchantsCompanion.insert(
                id: id,
                name: name,
                aliases: aliases,
                defaultCategoryId: defaultCategoryId,
                defaultPlaceId: defaultPlaceId,
                isOnline: isOnline,
                confirmations: confirmations,
                placeConfirmations: placeConfirmations,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MerchantsTable, Merchant>(table),
                  BaseReferences<_$AppDb, $MerchantsTable, Merchant>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MerchantsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $MerchantsTable,
      Merchant,
      $$MerchantsTableFilterComposer,
      $$MerchantsTableOrderingComposer,
      $$MerchantsTableAnnotationComposer,
      $$MerchantsTableCreateCompanionBuilder,
      $$MerchantsTableUpdateCompanionBuilder,
      (Merchant, BaseReferences<_$AppDb, $MerchantsTable, Merchant>),
      Merchant,
      PrefetchHooks Function()
    >;
typedef $$PlacesTableCreateCompanionBuilder = PlacesCompanion Function({
  Value<int> id,
  required double lat,
  required double lng,
  Value<double> accuracy,
  Value<String> label,
  Value<String?> districtCode,
  Value<String?> stateCode,
  required String hexId,
});
typedef $$PlacesTableUpdateCompanionBuilder = PlacesCompanion Function({
  Value<int> id,
  Value<double> lat,
  Value<double> lng,
  Value<double> accuracy,
  Value<String> label,
  Value<String?> districtCode,
  Value<String?> stateCode,
  Value<String> hexId,
});

class $$PlacesTableFilterComposer extends Composer<_$AppDb, $PlacesTable> {
  $$PlacesTableFilterComposer({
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

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get accuracy => $composableBuilder(
    column: $table.accuracy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get districtCode => $composableBuilder(
    column: $table.districtCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stateCode => $composableBuilder(
    column: $table.stateCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hexId => $composableBuilder(
    column: $table.hexId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlacesTableOrderingComposer extends Composer<_$AppDb, $PlacesTable> {
  $$PlacesTableOrderingComposer({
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

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get accuracy => $composableBuilder(
    column: $table.accuracy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get districtCode => $composableBuilder(
    column: $table.districtCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stateCode => $composableBuilder(
    column: $table.stateCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hexId => $composableBuilder(
    column: $table.hexId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlacesTableAnnotationComposer extends Composer<_$AppDb, $PlacesTable> {
  $$PlacesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lng =>
      $composableBuilder(column: $table.lng, builder: (column) => column);

  GeneratedColumn<double> get accuracy =>
      $composableBuilder(column: $table.accuracy, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get districtCode => $composableBuilder(
    column: $table.districtCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get stateCode =>
      $composableBuilder(column: $table.stateCode, builder: (column) => column);

  GeneratedColumn<String> get hexId =>
      $composableBuilder(column: $table.hexId, builder: (column) => column);
}

class $$PlacesTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $PlacesTable,
          Place,
          $$PlacesTableFilterComposer,
          $$PlacesTableOrderingComposer,
          $$PlacesTableAnnotationComposer,
          $$PlacesTableCreateCompanionBuilder,
          $$PlacesTableUpdateCompanionBuilder,
          (Place, BaseReferences<_$AppDb, $PlacesTable, Place>),
          Place,
          PrefetchHooks Function()
        > {
  $$PlacesTableTableManager(_$AppDb db, $PlacesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlacesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlacesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlacesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<double> lat = const Value.absent(),
                Value<double> lng = const Value.absent(),
                Value<double> accuracy = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String?> districtCode = const Value.absent(),
                Value<String?> stateCode = const Value.absent(),
                Value<String> hexId = const Value.absent(),
              }) => PlacesCompanion(
                id: id,
                lat: lat,
                lng: lng,
                accuracy: accuracy,
                label: label,
                districtCode: districtCode,
                stateCode: stateCode,
                hexId: hexId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required double lat,
                required double lng,
                Value<double> accuracy = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String?> districtCode = const Value.absent(),
                Value<String?> stateCode = const Value.absent(),
                required String hexId,
              }) => PlacesCompanion.insert(
                id: id,
                lat: lat,
                lng: lng,
                accuracy: accuracy,
                label: label,
                districtCode: districtCode,
                stateCode: stateCode,
                hexId: hexId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlacesTable, Place>(table),
                  BaseReferences<_$AppDb, $PlacesTable, Place>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlacesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $PlacesTable,
      Place,
      $$PlacesTableFilterComposer,
      $$PlacesTableOrderingComposer,
      $$PlacesTableAnnotationComposer,
      $$PlacesTableCreateCompanionBuilder,
      $$PlacesTableUpdateCompanionBuilder,
      (Place, BaseReferences<_$AppDb, $PlacesTable, Place>),
      Place,
      PrefetchHooks Function()
    >;
typedef $$AccountsTableCreateCompanionBuilder = AccountsCompanion Function({
  Value<int> id,
  required String label,
  required String kind,
  Value<String> lastDigits,
});
typedef $$AccountsTableUpdateCompanionBuilder = AccountsCompanion Function({
  Value<int> id,
  Value<String> label,
  Value<String> kind,
  Value<String> lastDigits,
});

class $$AccountsTableFilterComposer extends Composer<_$AppDb, $AccountsTable> {
  $$AccountsTableFilterComposer({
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

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastDigits => $composableBuilder(
    column: $table.lastDigits,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AccountsTableOrderingComposer
    extends Composer<_$AppDb, $AccountsTable> {
  $$AccountsTableOrderingComposer({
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

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastDigits => $composableBuilder(
    column: $table.lastDigits,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AccountsTableAnnotationComposer
    extends Composer<_$AppDb, $AccountsTable> {
  $$AccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get lastDigits => $composableBuilder(
    column: $table.lastDigits,
    builder: (column) => column,
  );
}

class $$AccountsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $AccountsTable,
          Account,
          $$AccountsTableFilterComposer,
          $$AccountsTableOrderingComposer,
          $$AccountsTableAnnotationComposer,
          $$AccountsTableCreateCompanionBuilder,
          $$AccountsTableUpdateCompanionBuilder,
          (Account, BaseReferences<_$AppDb, $AccountsTable, Account>),
          Account,
          PrefetchHooks Function()
        > {
  $$AccountsTableTableManager(_$AppDb db, $AccountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> lastDigits = const Value.absent(),
              }) => AccountsCompanion(
                id: id,
                label: label,
                kind: kind,
                lastDigits: lastDigits,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String label,
                required String kind,
                Value<String> lastDigits = const Value.absent(),
              }) => AccountsCompanion.insert(
                id: id,
                label: label,
                kind: kind,
                lastDigits: lastDigits,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AccountsTable, Account>(table),
                  BaseReferences<_$AppDb, $AccountsTable, Account>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $AccountsTable,
      Account,
      $$AccountsTableFilterComposer,
      $$AccountsTableOrderingComposer,
      $$AccountsTableAnnotationComposer,
      $$AccountsTableCreateCompanionBuilder,
      $$AccountsTableUpdateCompanionBuilder,
      (Account, BaseReferences<_$AppDb, $AccountsTable, Account>),
      Account,
      PrefetchHooks Function()
    >;
typedef $$CategoriesTableCreateCompanionBuilder = CategoriesCompanion Function({
  Value<int> id,
  required String name,
  required String creatureId,
  required String creatureName,
  Value<int> planPaise,
  required int colour,
  required int sort,
  Value<bool> adopted,
  Value<bool> custom,
});
typedef $$CategoriesTableUpdateCompanionBuilder = CategoriesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> creatureId,
  Value<String> creatureName,
  Value<int> planPaise,
  Value<int> colour,
  Value<int> sort,
  Value<bool> adopted,
  Value<bool> custom,
});

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDb, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get creatureId => $composableBuilder(
    column: $table.creatureId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get creatureName => $composableBuilder(
    column: $table.creatureName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get planPaise => $composableBuilder(
    column: $table.planPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get adopted => $composableBuilder(
    column: $table.adopted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get custom => $composableBuilder(
    column: $table.custom,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDb, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get creatureId => $composableBuilder(
    column: $table.creatureId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get creatureName => $composableBuilder(
    column: $table.creatureName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get planPaise => $composableBuilder(
    column: $table.planPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colour => $composableBuilder(
    column: $table.colour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get adopted => $composableBuilder(
    column: $table.adopted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get custom => $composableBuilder(
    column: $table.custom,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDb, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get creatureId => $composableBuilder(
    column: $table.creatureId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get creatureName => $composableBuilder(
    column: $table.creatureName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get planPaise =>
      $composableBuilder(column: $table.planPaise, builder: (column) => column);

  GeneratedColumn<int> get colour =>
      $composableBuilder(column: $table.colour, builder: (column) => column);

  GeneratedColumn<int> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);

  GeneratedColumn<bool> get adopted =>
      $composableBuilder(column: $table.adopted, builder: (column) => column);

  GeneratedColumn<bool> get custom =>
      $composableBuilder(column: $table.custom, builder: (column) => column);
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $CategoriesTable,
          Category,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (Category, BaseReferences<_$AppDb, $CategoriesTable, Category>),
          Category,
          PrefetchHooks Function()
        > {
  $$CategoriesTableTableManager(_$AppDb db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> creatureId = const Value.absent(),
                Value<String> creatureName = const Value.absent(),
                Value<int> planPaise = const Value.absent(),
                Value<int> colour = const Value.absent(),
                Value<int> sort = const Value.absent(),
                Value<bool> adopted = const Value.absent(),
                Value<bool> custom = const Value.absent(),
              }) => CategoriesCompanion(
                id: id,
                name: name,
                creatureId: creatureId,
                creatureName: creatureName,
                planPaise: planPaise,
                colour: colour,
                sort: sort,
                adopted: adopted,
                custom: custom,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String creatureId,
                required String creatureName,
                Value<int> planPaise = const Value.absent(),
                required int colour,
                required int sort,
                Value<bool> adopted = const Value.absent(),
                Value<bool> custom = const Value.absent(),
              }) => CategoriesCompanion.insert(
                id: id,
                name: name,
                creatureId: creatureId,
                creatureName: creatureName,
                planPaise: planPaise,
                colour: colour,
                sort: sort,
                adopted: adopted,
                custom: custom,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriesTable, Category>(table),
                  BaseReferences<_$AppDb, $CategoriesTable, Category>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $CategoriesTable,
      Category,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (Category, BaseReferences<_$AppDb, $CategoriesTable, Category>),
      Category,
      PrefetchHooks Function()
    >;
typedef $$CommitmentsTableCreateCompanionBuilder =
    CommitmentsCompanion Function({
      Value<int> id,
      required String kind,
      required String name,
      required int amountPaise,
      required String dueRule,
      required int startDay,
      Value<int?> endDay,
      Value<int?> principalPaise,
      Value<int?> rateBp,
      Value<int?> outstandingPaise,
      Value<int?> outstandingDay,
      Value<int?> categoryId,
      Value<String> model,
      Value<bool> active,
    });
typedef $$CommitmentsTableUpdateCompanionBuilder =
    CommitmentsCompanion Function({
      Value<int> id,
      Value<String> kind,
      Value<String> name,
      Value<int> amountPaise,
      Value<String> dueRule,
      Value<int> startDay,
      Value<int?> endDay,
      Value<int?> principalPaise,
      Value<int?> rateBp,
      Value<int?> outstandingPaise,
      Value<int?> outstandingDay,
      Value<int?> categoryId,
      Value<String> model,
      Value<bool> active,
    });

class $$CommitmentsTableFilterComposer
    extends Composer<_$AppDb, $CommitmentsTable> {
  $$CommitmentsTableFilterComposer({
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

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dueRule => $composableBuilder(
    column: $table.dueRule,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startDay => $composableBuilder(
    column: $table.startDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endDay => $composableBuilder(
    column: $table.endDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get principalPaise => $composableBuilder(
    column: $table.principalPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rateBp => $composableBuilder(
    column: $table.rateBp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get outstandingPaise => $composableBuilder(
    column: $table.outstandingPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get outstandingDay => $composableBuilder(
    column: $table.outstandingDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CommitmentsTableOrderingComposer
    extends Composer<_$AppDb, $CommitmentsTable> {
  $$CommitmentsTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dueRule => $composableBuilder(
    column: $table.dueRule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startDay => $composableBuilder(
    column: $table.startDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endDay => $composableBuilder(
    column: $table.endDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get principalPaise => $composableBuilder(
    column: $table.principalPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rateBp => $composableBuilder(
    column: $table.rateBp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get outstandingPaise => $composableBuilder(
    column: $table.outstandingPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get outstandingDay => $composableBuilder(
    column: $table.outstandingDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CommitmentsTableAnnotationComposer
    extends Composer<_$AppDb, $CommitmentsTable> {
  $$CommitmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dueRule =>
      $composableBuilder(column: $table.dueRule, builder: (column) => column);

  GeneratedColumn<int> get startDay =>
      $composableBuilder(column: $table.startDay, builder: (column) => column);

  GeneratedColumn<int> get endDay =>
      $composableBuilder(column: $table.endDay, builder: (column) => column);

  GeneratedColumn<int> get principalPaise => $composableBuilder(
    column: $table.principalPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rateBp =>
      $composableBuilder(column: $table.rateBp, builder: (column) => column);

  GeneratedColumn<int> get outstandingPaise => $composableBuilder(
    column: $table.outstandingPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get outstandingDay => $composableBuilder(
    column: $table.outstandingDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);
}

class $$CommitmentsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $CommitmentsTable,
          Commitment,
          $$CommitmentsTableFilterComposer,
          $$CommitmentsTableOrderingComposer,
          $$CommitmentsTableAnnotationComposer,
          $$CommitmentsTableCreateCompanionBuilder,
          $$CommitmentsTableUpdateCompanionBuilder,
          (Commitment, BaseReferences<_$AppDb, $CommitmentsTable, Commitment>),
          Commitment,
          PrefetchHooks Function()
        > {
  $$CommitmentsTableTableManager(_$AppDb db, $CommitmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CommitmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CommitmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CommitmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> amountPaise = const Value.absent(),
                Value<String> dueRule = const Value.absent(),
                Value<int> startDay = const Value.absent(),
                Value<int?> endDay = const Value.absent(),
                Value<int?> principalPaise = const Value.absent(),
                Value<int?> rateBp = const Value.absent(),
                Value<int?> outstandingPaise = const Value.absent(),
                Value<int?> outstandingDay = const Value.absent(),
                Value<int?> categoryId = const Value.absent(),
                Value<String> model = const Value.absent(),
                Value<bool> active = const Value.absent(),
              }) => CommitmentsCompanion(
                id: id,
                kind: kind,
                name: name,
                amountPaise: amountPaise,
                dueRule: dueRule,
                startDay: startDay,
                endDay: endDay,
                principalPaise: principalPaise,
                rateBp: rateBp,
                outstandingPaise: outstandingPaise,
                outstandingDay: outstandingDay,
                categoryId: categoryId,
                model: model,
                active: active,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String kind,
                required String name,
                required int amountPaise,
                required String dueRule,
                required int startDay,
                Value<int?> endDay = const Value.absent(),
                Value<int?> principalPaise = const Value.absent(),
                Value<int?> rateBp = const Value.absent(),
                Value<int?> outstandingPaise = const Value.absent(),
                Value<int?> outstandingDay = const Value.absent(),
                Value<int?> categoryId = const Value.absent(),
                Value<String> model = const Value.absent(),
                Value<bool> active = const Value.absent(),
              }) => CommitmentsCompanion.insert(
                id: id,
                kind: kind,
                name: name,
                amountPaise: amountPaise,
                dueRule: dueRule,
                startDay: startDay,
                endDay: endDay,
                principalPaise: principalPaise,
                rateBp: rateBp,
                outstandingPaise: outstandingPaise,
                outstandingDay: outstandingDay,
                categoryId: categoryId,
                model: model,
                active: active,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CommitmentsTable, Commitment>(table),
                  BaseReferences<_$AppDb, $CommitmentsTable, Commitment>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CommitmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $CommitmentsTable,
      Commitment,
      $$CommitmentsTableFilterComposer,
      $$CommitmentsTableOrderingComposer,
      $$CommitmentsTableAnnotationComposer,
      $$CommitmentsTableCreateCompanionBuilder,
      $$CommitmentsTableUpdateCompanionBuilder,
      (Commitment, BaseReferences<_$AppDb, $CommitmentsTable, Commitment>),
      Commitment,
      PrefetchHooks Function()
    >;
typedef $$CommitmentPaymentsTableCreateCompanionBuilder =
    CommitmentPaymentsCompanion Function({
      Value<int> id,
      required int commitmentId,
      Value<int?> transactionId,
      required int amountPaise,
      Value<int?> principalPaise,
      Value<int?> interestPaise,
      required int dueDay,
      Value<bool> extra,
    });
typedef $$CommitmentPaymentsTableUpdateCompanionBuilder =
    CommitmentPaymentsCompanion Function({
      Value<int> id,
      Value<int> commitmentId,
      Value<int?> transactionId,
      Value<int> amountPaise,
      Value<int?> principalPaise,
      Value<int?> interestPaise,
      Value<int> dueDay,
      Value<bool> extra,
    });

class $$CommitmentPaymentsTableFilterComposer
    extends Composer<_$AppDb, $CommitmentPaymentsTable> {
  $$CommitmentPaymentsTableFilterComposer({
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

  ColumnFilters<int> get commitmentId => $composableBuilder(
    column: $table.commitmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get principalPaise => $composableBuilder(
    column: $table.principalPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get interestPaise => $composableBuilder(
    column: $table.interestPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get extra => $composableBuilder(
    column: $table.extra,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CommitmentPaymentsTableOrderingComposer
    extends Composer<_$AppDb, $CommitmentPaymentsTable> {
  $$CommitmentPaymentsTableOrderingComposer({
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

  ColumnOrderings<int> get commitmentId => $composableBuilder(
    column: $table.commitmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get principalPaise => $composableBuilder(
    column: $table.principalPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get interestPaise => $composableBuilder(
    column: $table.interestPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get extra => $composableBuilder(
    column: $table.extra,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CommitmentPaymentsTableAnnotationComposer
    extends Composer<_$AppDb, $CommitmentPaymentsTable> {
  $$CommitmentPaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get commitmentId => $composableBuilder(
    column: $table.commitmentId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get principalPaise => $composableBuilder(
    column: $table.principalPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get interestPaise => $composableBuilder(
    column: $table.interestPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dueDay =>
      $composableBuilder(column: $table.dueDay, builder: (column) => column);

  GeneratedColumn<bool> get extra =>
      $composableBuilder(column: $table.extra, builder: (column) => column);
}

class $$CommitmentPaymentsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $CommitmentPaymentsTable,
          CommitmentPayment,
          $$CommitmentPaymentsTableFilterComposer,
          $$CommitmentPaymentsTableOrderingComposer,
          $$CommitmentPaymentsTableAnnotationComposer,
          $$CommitmentPaymentsTableCreateCompanionBuilder,
          $$CommitmentPaymentsTableUpdateCompanionBuilder,
          (
            CommitmentPayment,
            BaseReferences<
              _$AppDb,
              $CommitmentPaymentsTable,
              CommitmentPayment
            >,
          ),
          CommitmentPayment,
          PrefetchHooks Function()
        > {
  $$CommitmentPaymentsTableTableManager(
    _$AppDb db,
    $CommitmentPaymentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CommitmentPaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CommitmentPaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CommitmentPaymentsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> commitmentId = const Value.absent(),
                Value<int?> transactionId = const Value.absent(),
                Value<int> amountPaise = const Value.absent(),
                Value<int?> principalPaise = const Value.absent(),
                Value<int?> interestPaise = const Value.absent(),
                Value<int> dueDay = const Value.absent(),
                Value<bool> extra = const Value.absent(),
              }) => CommitmentPaymentsCompanion(
                id: id,
                commitmentId: commitmentId,
                transactionId: transactionId,
                amountPaise: amountPaise,
                principalPaise: principalPaise,
                interestPaise: interestPaise,
                dueDay: dueDay,
                extra: extra,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int commitmentId,
                Value<int?> transactionId = const Value.absent(),
                required int amountPaise,
                Value<int?> principalPaise = const Value.absent(),
                Value<int?> interestPaise = const Value.absent(),
                required int dueDay,
                Value<bool> extra = const Value.absent(),
              }) => CommitmentPaymentsCompanion.insert(
                id: id,
                commitmentId: commitmentId,
                transactionId: transactionId,
                amountPaise: amountPaise,
                principalPaise: principalPaise,
                interestPaise: interestPaise,
                dueDay: dueDay,
                extra: extra,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CommitmentPaymentsTable, CommitmentPayment>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDb,
                    $CommitmentPaymentsTable,
                    CommitmentPayment
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CommitmentPaymentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $CommitmentPaymentsTable,
      CommitmentPayment,
      $$CommitmentPaymentsTableFilterComposer,
      $$CommitmentPaymentsTableOrderingComposer,
      $$CommitmentPaymentsTableAnnotationComposer,
      $$CommitmentPaymentsTableCreateCompanionBuilder,
      $$CommitmentPaymentsTableUpdateCompanionBuilder,
      (
        CommitmentPayment,
        BaseReferences<_$AppDb, $CommitmentPaymentsTable, CommitmentPayment>,
      ),
      CommitmentPayment,
      PrefetchHooks Function()
    >;
typedef $$CyclesTableCreateCompanionBuilder = CyclesCompanion Function({
  Value<int> startDay,
  Value<int?> expectedIncomePaise,
  Value<int> carryOverPaise,
  Value<int?> savingsPaise,
  Value<bool> reviewed,
});
typedef $$CyclesTableUpdateCompanionBuilder = CyclesCompanion Function({
  Value<int> startDay,
  Value<int?> expectedIncomePaise,
  Value<int> carryOverPaise,
  Value<int?> savingsPaise,
  Value<bool> reviewed,
});

class $$CyclesTableFilterComposer extends Composer<_$AppDb, $CyclesTable> {
  $$CyclesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get startDay => $composableBuilder(
    column: $table.startDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expectedIncomePaise => $composableBuilder(
    column: $table.expectedIncomePaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get carryOverPaise => $composableBuilder(
    column: $table.carryOverPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get savingsPaise => $composableBuilder(
    column: $table.savingsPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reviewed => $composableBuilder(
    column: $table.reviewed,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CyclesTableOrderingComposer extends Composer<_$AppDb, $CyclesTable> {
  $$CyclesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get startDay => $composableBuilder(
    column: $table.startDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expectedIncomePaise => $composableBuilder(
    column: $table.expectedIncomePaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get carryOverPaise => $composableBuilder(
    column: $table.carryOverPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get savingsPaise => $composableBuilder(
    column: $table.savingsPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reviewed => $composableBuilder(
    column: $table.reviewed,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CyclesTableAnnotationComposer extends Composer<_$AppDb, $CyclesTable> {
  $$CyclesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get startDay =>
      $composableBuilder(column: $table.startDay, builder: (column) => column);

  GeneratedColumn<int> get expectedIncomePaise => $composableBuilder(
    column: $table.expectedIncomePaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get carryOverPaise => $composableBuilder(
    column: $table.carryOverPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get savingsPaise => $composableBuilder(
    column: $table.savingsPaise,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get reviewed =>
      $composableBuilder(column: $table.reviewed, builder: (column) => column);
}

class $$CyclesTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $CyclesTable,
          CycleRow,
          $$CyclesTableFilterComposer,
          $$CyclesTableOrderingComposer,
          $$CyclesTableAnnotationComposer,
          $$CyclesTableCreateCompanionBuilder,
          $$CyclesTableUpdateCompanionBuilder,
          (CycleRow, BaseReferences<_$AppDb, $CyclesTable, CycleRow>),
          CycleRow,
          PrefetchHooks Function()
        > {
  $$CyclesTableTableManager(_$AppDb db, $CyclesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CyclesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CyclesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CyclesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> startDay = const Value.absent(),
                Value<int?> expectedIncomePaise = const Value.absent(),
                Value<int> carryOverPaise = const Value.absent(),
                Value<int?> savingsPaise = const Value.absent(),
                Value<bool> reviewed = const Value.absent(),
              }) => CyclesCompanion(
                startDay: startDay,
                expectedIncomePaise: expectedIncomePaise,
                carryOverPaise: carryOverPaise,
                savingsPaise: savingsPaise,
                reviewed: reviewed,
              ),
          createCompanionCallback:
              ({
                Value<int> startDay = const Value.absent(),
                Value<int?> expectedIncomePaise = const Value.absent(),
                Value<int> carryOverPaise = const Value.absent(),
                Value<int?> savingsPaise = const Value.absent(),
                Value<bool> reviewed = const Value.absent(),
              }) => CyclesCompanion.insert(
                startDay: startDay,
                expectedIncomePaise: expectedIncomePaise,
                carryOverPaise: carryOverPaise,
                savingsPaise: savingsPaise,
                reviewed: reviewed,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CyclesTable, CycleRow>(table),
                  BaseReferences<_$AppDb, $CyclesTable, CycleRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CyclesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $CyclesTable,
      CycleRow,
      $$CyclesTableFilterComposer,
      $$CyclesTableOrderingComposer,
      $$CyclesTableAnnotationComposer,
      $$CyclesTableCreateCompanionBuilder,
      $$CyclesTableUpdateCompanionBuilder,
      (CycleRow, BaseReferences<_$AppDb, $CyclesTable, CycleRow>),
      CycleRow,
      PrefetchHooks Function()
    >;
typedef $$GoalsTableCreateCompanionBuilder = GoalsCompanion Function({
  Value<int> id,
  required String name,
  required int targetPaise,
  required int createdDay,
  Value<bool> done,
});
typedef $$GoalsTableUpdateCompanionBuilder = GoalsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<int> targetPaise,
  Value<int> createdDay,
  Value<bool> done,
});

class $$GoalsTableFilterComposer extends Composer<_$AppDb, $GoalsTable> {
  $$GoalsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetPaise => $composableBuilder(
    column: $table.targetPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdDay => $composableBuilder(
    column: $table.createdDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GoalsTableOrderingComposer extends Composer<_$AppDb, $GoalsTable> {
  $$GoalsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetPaise => $composableBuilder(
    column: $table.targetPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdDay => $composableBuilder(
    column: $table.createdDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GoalsTableAnnotationComposer extends Composer<_$AppDb, $GoalsTable> {
  $$GoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get targetPaise => $composableBuilder(
    column: $table.targetPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdDay => $composableBuilder(
    column: $table.createdDay,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get done =>
      $composableBuilder(column: $table.done, builder: (column) => column);
}

class $$GoalsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $GoalsTable,
          Goal,
          $$GoalsTableFilterComposer,
          $$GoalsTableOrderingComposer,
          $$GoalsTableAnnotationComposer,
          $$GoalsTableCreateCompanionBuilder,
          $$GoalsTableUpdateCompanionBuilder,
          (Goal, BaseReferences<_$AppDb, $GoalsTable, Goal>),
          Goal,
          PrefetchHooks Function()
        > {
  $$GoalsTableTableManager(_$AppDb db, $GoalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> targetPaise = const Value.absent(),
                Value<int> createdDay = const Value.absent(),
                Value<bool> done = const Value.absent(),
              }) => GoalsCompanion(
                id: id,
                name: name,
                targetPaise: targetPaise,
                createdDay: createdDay,
                done: done,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int targetPaise,
                required int createdDay,
                Value<bool> done = const Value.absent(),
              }) => GoalsCompanion.insert(
                id: id,
                name: name,
                targetPaise: targetPaise,
                createdDay: createdDay,
                done: done,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GoalsTable, Goal>(table),
                  BaseReferences<_$AppDb, $GoalsTable, Goal>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $GoalsTable,
      Goal,
      $$GoalsTableFilterComposer,
      $$GoalsTableOrderingComposer,
      $$GoalsTableAnnotationComposer,
      $$GoalsTableCreateCompanionBuilder,
      $$GoalsTableUpdateCompanionBuilder,
      (Goal, BaseReferences<_$AppDb, $GoalsTable, Goal>),
      Goal,
      PrefetchHooks Function()
    >;
typedef $$XpEventsTableCreateCompanionBuilder = XpEventsCompanion Function({
  required String key,
  Value<int?> categoryId,
  required int points,
  required int day,
  Value<int> rowid,
});
typedef $$XpEventsTableUpdateCompanionBuilder = XpEventsCompanion Function({
  Value<String> key,
  Value<int?> categoryId,
  Value<int> points,
  Value<int> day,
  Value<int> rowid,
});

class $$XpEventsTableFilterComposer extends Composer<_$AppDb, $XpEventsTable> {
  $$XpEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get points => $composableBuilder(
    column: $table.points,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );
}

class $$XpEventsTableOrderingComposer
    extends Composer<_$AppDb, $XpEventsTable> {
  $$XpEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get points => $composableBuilder(
    column: $table.points,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$XpEventsTableAnnotationComposer
    extends Composer<_$AppDb, $XpEventsTable> {
  $$XpEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get points =>
      $composableBuilder(column: $table.points, builder: (column) => column);

  GeneratedColumn<int> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);
}

class $$XpEventsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $XpEventsTable,
          XpEvent,
          $$XpEventsTableFilterComposer,
          $$XpEventsTableOrderingComposer,
          $$XpEventsTableAnnotationComposer,
          $$XpEventsTableCreateCompanionBuilder,
          $$XpEventsTableUpdateCompanionBuilder,
          (XpEvent, BaseReferences<_$AppDb, $XpEventsTable, XpEvent>),
          XpEvent,
          PrefetchHooks Function()
        > {
  $$XpEventsTableTableManager(_$AppDb db, $XpEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$XpEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$XpEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$XpEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<int?> categoryId = const Value.absent(),
                Value<int> points = const Value.absent(),
                Value<int> day = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => XpEventsCompanion(
                key: key,
                categoryId: categoryId,
                points: points,
                day: day,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                Value<int?> categoryId = const Value.absent(),
                required int points,
                required int day,
                Value<int> rowid = const Value.absent(),
              }) => XpEventsCompanion.insert(
                key: key,
                categoryId: categoryId,
                points: points,
                day: day,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$XpEventsTable, XpEvent>(table),
                  BaseReferences<_$AppDb, $XpEventsTable, XpEvent>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$XpEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $XpEventsTable,
      XpEvent,
      $$XpEventsTableFilterComposer,
      $$XpEventsTableOrderingComposer,
      $$XpEventsTableAnnotationComposer,
      $$XpEventsTableCreateCompanionBuilder,
      $$XpEventsTableUpdateCompanionBuilder,
      (XpEvent, BaseReferences<_$AppDb, $XpEventsTable, XpEvent>),
      XpEvent,
      PrefetchHooks Function()
    >;
typedef $$RewardsTableCreateCompanionBuilder = RewardsCompanion Function({
  Value<int> id,
  required String item,
  required String source,
  required int day,
  Value<bool> placed,
});
typedef $$RewardsTableUpdateCompanionBuilder = RewardsCompanion Function({
  Value<int> id,
  Value<String> item,
  Value<String> source,
  Value<int> day,
  Value<bool> placed,
});

class $$RewardsTableFilterComposer extends Composer<_$AppDb, $RewardsTable> {
  $$RewardsTableFilterComposer({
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

  ColumnFilters<String> get item => $composableBuilder(
    column: $table.item,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get placed => $composableBuilder(
    column: $table.placed,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RewardsTableOrderingComposer extends Composer<_$AppDb, $RewardsTable> {
  $$RewardsTableOrderingComposer({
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

  ColumnOrderings<String> get item => $composableBuilder(
    column: $table.item,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get placed => $composableBuilder(
    column: $table.placed,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RewardsTableAnnotationComposer
    extends Composer<_$AppDb, $RewardsTable> {
  $$RewardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get item =>
      $composableBuilder(column: $table.item, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<int> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<bool> get placed =>
      $composableBuilder(column: $table.placed, builder: (column) => column);
}

class $$RewardsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $RewardsTable,
          Reward,
          $$RewardsTableFilterComposer,
          $$RewardsTableOrderingComposer,
          $$RewardsTableAnnotationComposer,
          $$RewardsTableCreateCompanionBuilder,
          $$RewardsTableUpdateCompanionBuilder,
          (Reward, BaseReferences<_$AppDb, $RewardsTable, Reward>),
          Reward,
          PrefetchHooks Function()
        > {
  $$RewardsTableTableManager(_$AppDb db, $RewardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RewardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RewardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RewardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> item = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> day = const Value.absent(),
                Value<bool> placed = const Value.absent(),
              }) => RewardsCompanion(
                id: id,
                item: item,
                source: source,
                day: day,
                placed: placed,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String item,
                required String source,
                required int day,
                Value<bool> placed = const Value.absent(),
              }) => RewardsCompanion.insert(
                id: id,
                item: item,
                source: source,
                day: day,
                placed: placed,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RewardsTable, Reward>(table),
                  BaseReferences<_$AppDb, $RewardsTable, Reward>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RewardsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $RewardsTable,
      Reward,
      $$RewardsTableFilterComposer,
      $$RewardsTableOrderingComposer,
      $$RewardsTableAnnotationComposer,
      $$RewardsTableCreateCompanionBuilder,
      $$RewardsTableUpdateCompanionBuilder,
      (Reward, BaseReferences<_$AppDb, $RewardsTable, Reward>),
      Reward,
      PrefetchHooks Function()
    >;
typedef $$QuizHistoryTableCreateCompanionBuilder =
    QuizHistoryCompanion Function({
      Value<int> id,
      required String questionKey,
      required int day,
      required bool correct,
    });
typedef $$QuizHistoryTableUpdateCompanionBuilder =
    QuizHistoryCompanion Function({
      Value<int> id,
      Value<String> questionKey,
      Value<int> day,
      Value<bool> correct,
    });

class $$QuizHistoryTableFilterComposer
    extends Composer<_$AppDb, $QuizHistoryTable> {
  $$QuizHistoryTableFilterComposer({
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

  ColumnFilters<String> get questionKey => $composableBuilder(
    column: $table.questionKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnFilters(column),
  );
}

class $$QuizHistoryTableOrderingComposer
    extends Composer<_$AppDb, $QuizHistoryTable> {
  $$QuizHistoryTableOrderingComposer({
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

  ColumnOrderings<String> get questionKey => $composableBuilder(
    column: $table.questionKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QuizHistoryTableAnnotationComposer
    extends Composer<_$AppDb, $QuizHistoryTable> {
  $$QuizHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get questionKey => $composableBuilder(
    column: $table.questionKey,
    builder: (column) => column,
  );

  GeneratedColumn<int> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<bool> get correct =>
      $composableBuilder(column: $table.correct, builder: (column) => column);
}

class $$QuizHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $QuizHistoryTable,
          QuizHistoryData,
          $$QuizHistoryTableFilterComposer,
          $$QuizHistoryTableOrderingComposer,
          $$QuizHistoryTableAnnotationComposer,
          $$QuizHistoryTableCreateCompanionBuilder,
          $$QuizHistoryTableUpdateCompanionBuilder,
          (
            QuizHistoryData,
            BaseReferences<_$AppDb, $QuizHistoryTable, QuizHistoryData>,
          ),
          QuizHistoryData,
          PrefetchHooks Function()
        > {
  $$QuizHistoryTableTableManager(_$AppDb db, $QuizHistoryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuizHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuizHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuizHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> questionKey = const Value.absent(),
                Value<int> day = const Value.absent(),
                Value<bool> correct = const Value.absent(),
              }) => QuizHistoryCompanion(
                id: id,
                questionKey: questionKey,
                day: day,
                correct: correct,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String questionKey,
                required int day,
                required bool correct,
              }) => QuizHistoryCompanion.insert(
                id: id,
                questionKey: questionKey,
                day: day,
                correct: correct,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$QuizHistoryTable, QuizHistoryData>(table),
                  BaseReferences<_$AppDb, $QuizHistoryTable, QuizHistoryData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$QuizHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $QuizHistoryTable,
      QuizHistoryData,
      $$QuizHistoryTableFilterComposer,
      $$QuizHistoryTableOrderingComposer,
      $$QuizHistoryTableAnnotationComposer,
      $$QuizHistoryTableCreateCompanionBuilder,
      $$QuizHistoryTableUpdateCompanionBuilder,
      (
        QuizHistoryData,
        BaseReferences<_$AppDb, $QuizHistoryTable, QuizHistoryData>,
      ),
      QuizHistoryData,
      PrefetchHooks Function()
    >;
typedef $$EpisodesTableCreateCompanionBuilder = EpisodesCompanion Function({
  required String key,
  required String content,
  Value<bool> seen,
  Value<int> rowid,
});
typedef $$EpisodesTableUpdateCompanionBuilder = EpisodesCompanion Function({
  Value<String> key,
  Value<String> content,
  Value<bool> seen,
  Value<int> rowid,
});

class $$EpisodesTableFilterComposer extends Composer<_$AppDb, $EpisodesTable> {
  $$EpisodesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get seen => $composableBuilder(
    column: $table.seen,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EpisodesTableOrderingComposer
    extends Composer<_$AppDb, $EpisodesTable> {
  $$EpisodesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get seen => $composableBuilder(
    column: $table.seen,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EpisodesTableAnnotationComposer
    extends Composer<_$AppDb, $EpisodesTable> {
  $$EpisodesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<bool> get seen =>
      $composableBuilder(column: $table.seen, builder: (column) => column);
}

class $$EpisodesTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $EpisodesTable,
          Episode,
          $$EpisodesTableFilterComposer,
          $$EpisodesTableOrderingComposer,
          $$EpisodesTableAnnotationComposer,
          $$EpisodesTableCreateCompanionBuilder,
          $$EpisodesTableUpdateCompanionBuilder,
          (Episode, BaseReferences<_$AppDb, $EpisodesTable, Episode>),
          Episode,
          PrefetchHooks Function()
        > {
  $$EpisodesTableTableManager(_$AppDb db, $EpisodesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EpisodesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EpisodesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EpisodesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<bool> seen = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EpisodesCompanion(
                key: key,
                content: content,
                seen: seen,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String content,
                Value<bool> seen = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EpisodesCompanion.insert(
                key: key,
                content: content,
                seen: seen,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EpisodesTable, Episode>(table),
                  BaseReferences<_$AppDb, $EpisodesTable, Episode>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EpisodesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $EpisodesTable,
      Episode,
      $$EpisodesTableFilterComposer,
      $$EpisodesTableOrderingComposer,
      $$EpisodesTableAnnotationComposer,
      $$EpisodesTableCreateCompanionBuilder,
      $$EpisodesTableUpdateCompanionBuilder,
      (Episode, BaseReferences<_$AppDb, $EpisodesTable, Episode>),
      Episode,
      PrefetchHooks Function()
    >;
typedef $$ReviewsTableCreateCompanionBuilder = ReviewsCompanion Function({
  Value<int> day,
});
typedef $$ReviewsTableUpdateCompanionBuilder = ReviewsCompanion Function({
  Value<int> day,
});

class $$ReviewsTableFilterComposer extends Composer<_$AppDb, $ReviewsTable> {
  $$ReviewsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReviewsTableOrderingComposer extends Composer<_$AppDb, $ReviewsTable> {
  $$ReviewsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReviewsTableAnnotationComposer
    extends Composer<_$AppDb, $ReviewsTable> {
  $$ReviewsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);
}

class $$ReviewsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $ReviewsTable,
          Review,
          $$ReviewsTableFilterComposer,
          $$ReviewsTableOrderingComposer,
          $$ReviewsTableAnnotationComposer,
          $$ReviewsTableCreateCompanionBuilder,
          $$ReviewsTableUpdateCompanionBuilder,
          (Review, BaseReferences<_$AppDb, $ReviewsTable, Review>),
          Review,
          PrefetchHooks Function()
        > {
  $$ReviewsTableTableManager(_$AppDb db, $ReviewsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({Value<int> day = const Value.absent()}) =>
              ReviewsCompanion(day: day),
          createCompanionCallback: ({Value<int> day = const Value.absent()}) =>
              ReviewsCompanion.insert(day: day),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReviewsTable, Review>(table),
                  BaseReferences<_$AppDb, $ReviewsTable, Review>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReviewsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $ReviewsTable,
      Review,
      $$ReviewsTableFilterComposer,
      $$ReviewsTableOrderingComposer,
      $$ReviewsTableAnnotationComposer,
      $$ReviewsTableCreateCompanionBuilder,
      $$ReviewsTableUpdateCompanionBuilder,
      (Review, BaseReferences<_$AppDb, $ReviewsTable, Review>),
      Review,
      PrefetchHooks Function()
    >;
typedef $$OdometerTableCreateCompanionBuilder = OdometerCompanion Function({
  Value<int> id,
  Value<int?> commitmentId,
  required int day,
  required int km,
});
typedef $$OdometerTableUpdateCompanionBuilder = OdometerCompanion Function({
  Value<int> id,
  Value<int?> commitmentId,
  Value<int> day,
  Value<int> km,
});

class $$OdometerTableFilterComposer extends Composer<_$AppDb, $OdometerTable> {
  $$OdometerTableFilterComposer({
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

  ColumnFilters<int> get commitmentId => $composableBuilder(
    column: $table.commitmentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get km => $composableBuilder(
    column: $table.km,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OdometerTableOrderingComposer
    extends Composer<_$AppDb, $OdometerTable> {
  $$OdometerTableOrderingComposer({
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

  ColumnOrderings<int> get commitmentId => $composableBuilder(
    column: $table.commitmentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get km => $composableBuilder(
    column: $table.km,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OdometerTableAnnotationComposer
    extends Composer<_$AppDb, $OdometerTable> {
  $$OdometerTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get commitmentId => $composableBuilder(
    column: $table.commitmentId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get km =>
      $composableBuilder(column: $table.km, builder: (column) => column);
}

class $$OdometerTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $OdometerTable,
          OdometerData,
          $$OdometerTableFilterComposer,
          $$OdometerTableOrderingComposer,
          $$OdometerTableAnnotationComposer,
          $$OdometerTableCreateCompanionBuilder,
          $$OdometerTableUpdateCompanionBuilder,
          (OdometerData, BaseReferences<_$AppDb, $OdometerTable, OdometerData>),
          OdometerData,
          PrefetchHooks Function()
        > {
  $$OdometerTableTableManager(_$AppDb db, $OdometerTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OdometerTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OdometerTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OdometerTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> commitmentId = const Value.absent(),
                Value<int> day = const Value.absent(),
                Value<int> km = const Value.absent(),
              }) => OdometerCompanion(
                id: id,
                commitmentId: commitmentId,
                day: day,
                km: km,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> commitmentId = const Value.absent(),
                required int day,
                required int km,
              }) => OdometerCompanion.insert(
                id: id,
                commitmentId: commitmentId,
                day: day,
                km: km,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OdometerTable, OdometerData>(table),
                  BaseReferences<_$AppDb, $OdometerTable, OdometerData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OdometerTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $OdometerTable,
      OdometerData,
      $$OdometerTableFilterComposer,
      $$OdometerTableOrderingComposer,
      $$OdometerTableAnnotationComposer,
      $$OdometerTableCreateCompanionBuilder,
      $$OdometerTableUpdateCompanionBuilder,
      (OdometerData, BaseReferences<_$AppDb, $OdometerTable, OdometerData>),
      OdometerData,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer extends Composer<_$AppDb, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDb, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDb, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDb, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDb db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$AppDb, $SettingsTable, Setting>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDb, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;
typedef $$DebtsTableCreateCompanionBuilder = DebtsCompanion Function({
  Value<int> id,
  required String friend,
  required int amountPaise,
  required int transactionId,
  required int createdDay,
  Value<int?> closedDay,
});
typedef $$DebtsTableUpdateCompanionBuilder = DebtsCompanion Function({
  Value<int> id,
  Value<String> friend,
  Value<int> amountPaise,
  Value<int> transactionId,
  Value<int> createdDay,
  Value<int?> closedDay,
});

class $$DebtsTableFilterComposer extends Composer<_$AppDb, $DebtsTable> {
  $$DebtsTableFilterComposer({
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

  ColumnFilters<String> get friend => $composableBuilder(
    column: $table.friend,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdDay => $composableBuilder(
    column: $table.createdDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get closedDay => $composableBuilder(
    column: $table.closedDay,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DebtsTableOrderingComposer extends Composer<_$AppDb, $DebtsTable> {
  $$DebtsTableOrderingComposer({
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

  ColumnOrderings<String> get friend => $composableBuilder(
    column: $table.friend,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdDay => $composableBuilder(
    column: $table.createdDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get closedDay => $composableBuilder(
    column: $table.closedDay,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DebtsTableAnnotationComposer extends Composer<_$AppDb, $DebtsTable> {
  $$DebtsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get friend =>
      $composableBuilder(column: $table.friend, builder: (column) => column);

  GeneratedColumn<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdDay => $composableBuilder(
    column: $table.createdDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get closedDay =>
      $composableBuilder(column: $table.closedDay, builder: (column) => column);
}

class $$DebtsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $DebtsTable,
          Debt,
          $$DebtsTableFilterComposer,
          $$DebtsTableOrderingComposer,
          $$DebtsTableAnnotationComposer,
          $$DebtsTableCreateCompanionBuilder,
          $$DebtsTableUpdateCompanionBuilder,
          (Debt, BaseReferences<_$AppDb, $DebtsTable, Debt>),
          Debt,
          PrefetchHooks Function()
        > {
  $$DebtsTableTableManager(_$AppDb db, $DebtsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DebtsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DebtsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DebtsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> friend = const Value.absent(),
                Value<int> amountPaise = const Value.absent(),
                Value<int> transactionId = const Value.absent(),
                Value<int> createdDay = const Value.absent(),
                Value<int?> closedDay = const Value.absent(),
              }) => DebtsCompanion(
                id: id,
                friend: friend,
                amountPaise: amountPaise,
                transactionId: transactionId,
                createdDay: createdDay,
                closedDay: closedDay,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String friend,
                required int amountPaise,
                required int transactionId,
                required int createdDay,
                Value<int?> closedDay = const Value.absent(),
              }) => DebtsCompanion.insert(
                id: id,
                friend: friend,
                amountPaise: amountPaise,
                transactionId: transactionId,
                createdDay: createdDay,
                closedDay: closedDay,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DebtsTable, Debt>(table),
                  BaseReferences<_$AppDb, $DebtsTable, Debt>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DebtsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $DebtsTable,
      Debt,
      $$DebtsTableFilterComposer,
      $$DebtsTableOrderingComposer,
      $$DebtsTableAnnotationComposer,
      $$DebtsTableCreateCompanionBuilder,
      $$DebtsTableUpdateCompanionBuilder,
      (Debt, BaseReferences<_$AppDb, $DebtsTable, Debt>),
      Debt,
      PrefetchHooks Function()
    >;
typedef $$DebtPaymentsTableCreateCompanionBuilder =
    DebtPaymentsCompanion Function({
      Value<int> id,
      required int debtId,
      required int transactionId,
      required int amountPaise,
    });
typedef $$DebtPaymentsTableUpdateCompanionBuilder =
    DebtPaymentsCompanion Function({
      Value<int> id,
      Value<int> debtId,
      Value<int> transactionId,
      Value<int> amountPaise,
    });

class $$DebtPaymentsTableFilterComposer
    extends Composer<_$AppDb, $DebtPaymentsTable> {
  $$DebtPaymentsTableFilterComposer({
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

  ColumnFilters<int> get debtId => $composableBuilder(
    column: $table.debtId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DebtPaymentsTableOrderingComposer
    extends Composer<_$AppDb, $DebtPaymentsTable> {
  $$DebtPaymentsTableOrderingComposer({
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

  ColumnOrderings<int> get debtId => $composableBuilder(
    column: $table.debtId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DebtPaymentsTableAnnotationComposer
    extends Composer<_$AppDb, $DebtPaymentsTable> {
  $$DebtPaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get debtId =>
      $composableBuilder(column: $table.debtId, builder: (column) => column);

  GeneratedColumn<int> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amountPaise => $composableBuilder(
    column: $table.amountPaise,
    builder: (column) => column,
  );
}

class $$DebtPaymentsTableTableManager
    extends
        RootTableManager<
          _$AppDb,
          $DebtPaymentsTable,
          DebtPayment,
          $$DebtPaymentsTableFilterComposer,
          $$DebtPaymentsTableOrderingComposer,
          $$DebtPaymentsTableAnnotationComposer,
          $$DebtPaymentsTableCreateCompanionBuilder,
          $$DebtPaymentsTableUpdateCompanionBuilder,
          (
            DebtPayment,
            BaseReferences<_$AppDb, $DebtPaymentsTable, DebtPayment>,
          ),
          DebtPayment,
          PrefetchHooks Function()
        > {
  $$DebtPaymentsTableTableManager(_$AppDb db, $DebtPaymentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DebtPaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DebtPaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DebtPaymentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> debtId = const Value.absent(),
                Value<int> transactionId = const Value.absent(),
                Value<int> amountPaise = const Value.absent(),
              }) => DebtPaymentsCompanion(
                id: id,
                debtId: debtId,
                transactionId: transactionId,
                amountPaise: amountPaise,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int debtId,
                required int transactionId,
                required int amountPaise,
              }) => DebtPaymentsCompanion.insert(
                id: id,
                debtId: debtId,
                transactionId: transactionId,
                amountPaise: amountPaise,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DebtPaymentsTable, DebtPayment>(table),
                  BaseReferences<_$AppDb, $DebtPaymentsTable, DebtPayment>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DebtPaymentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDb,
      $DebtPaymentsTable,
      DebtPayment,
      $$DebtPaymentsTableFilterComposer,
      $$DebtPaymentsTableOrderingComposer,
      $$DebtPaymentsTableAnnotationComposer,
      $$DebtPaymentsTableCreateCompanionBuilder,
      $$DebtPaymentsTableUpdateCompanionBuilder,
      (DebtPayment, BaseReferences<_$AppDb, $DebtPaymentsTable, DebtPayment>),
      DebtPayment,
      PrefetchHooks Function()
    >;

class $AppDbManager {
  final _$AppDb _db;
  $AppDbManager(this._db);
  $$TransactionsTableTableManager get transactions =>
      $$TransactionsTableTableManager(_db, _db.transactions);
  $$SplitItemsTableTableManager get splitItems =>
      $$SplitItemsTableTableManager(_db, _db.splitItems);
  $$MerchantsTableTableManager get merchants =>
      $$MerchantsTableTableManager(_db, _db.merchants);
  $$PlacesTableTableManager get places =>
      $$PlacesTableTableManager(_db, _db.places);
  $$AccountsTableTableManager get accounts =>
      $$AccountsTableTableManager(_db, _db.accounts);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$CommitmentsTableTableManager get commitments =>
      $$CommitmentsTableTableManager(_db, _db.commitments);
  $$CommitmentPaymentsTableTableManager get commitmentPayments =>
      $$CommitmentPaymentsTableTableManager(_db, _db.commitmentPayments);
  $$CyclesTableTableManager get cycles =>
      $$CyclesTableTableManager(_db, _db.cycles);
  $$GoalsTableTableManager get goals =>
      $$GoalsTableTableManager(_db, _db.goals);
  $$XpEventsTableTableManager get xpEvents =>
      $$XpEventsTableTableManager(_db, _db.xpEvents);
  $$RewardsTableTableManager get rewards =>
      $$RewardsTableTableManager(_db, _db.rewards);
  $$QuizHistoryTableTableManager get quizHistory =>
      $$QuizHistoryTableTableManager(_db, _db.quizHistory);
  $$EpisodesTableTableManager get episodes =>
      $$EpisodesTableTableManager(_db, _db.episodes);
  $$ReviewsTableTableManager get reviews =>
      $$ReviewsTableTableManager(_db, _db.reviews);
  $$OdometerTableTableManager get odometer =>
      $$OdometerTableTableManager(_db, _db.odometer);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$DebtsTableTableManager get debts =>
      $$DebtsTableTableManager(_db, _db.debts);
  $$DebtPaymentsTableTableManager get debtPayments =>
      $$DebtPaymentsTableTableManager(_db, _db.debtPayments);
}
