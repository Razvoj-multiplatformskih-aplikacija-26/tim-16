// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_database.dart';

// ignore_for_file: type=lint
class $StoredProductsTable extends StoredProducts
    with TableInfo<$StoredProductsTable, StoredProduct> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoredProductsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contractMeta = const VerificationMeta(
    'contract',
  );
  @override
  late final GeneratedColumn<String> contract = GeneratedColumn<String>(
    'contract',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, contract];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stored_products';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoredProduct> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('contract')) {
      context.handle(
        _contractMeta,
        contract.isAcceptableOrUnknown(data['contract']!, _contractMeta),
      );
    } else if (isInserting) {
      context.missing(_contractMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoredProduct map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredProduct(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      contract: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contract'],
      )!,
    );
  }

  @override
  $StoredProductsTable createAlias(String alias) {
    return $StoredProductsTable(attachedDatabase, alias);
  }
}

class StoredProduct extends DataClass implements Insertable<StoredProduct> {
  final String id;
  final String contract;
  const StoredProduct({required this.id, required this.contract});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['contract'] = Variable<String>(contract);
    return map;
  }

  StoredProductsCompanion toCompanion(bool nullToAbsent) {
    return StoredProductsCompanion(id: Value(id), contract: Value(contract));
  }

  factory StoredProduct.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredProduct(
      id: serializer.fromJson<String>(json['id']),
      contract: serializer.fromJson<String>(json['contract']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'contract': serializer.toJson<String>(contract),
    };
  }

  StoredProduct copyWith({String? id, String? contract}) =>
      StoredProduct(id: id ?? this.id, contract: contract ?? this.contract);
  StoredProduct copyWithCompanion(StoredProductsCompanion data) {
    return StoredProduct(
      id: data.id.present ? data.id.value : this.id,
      contract: data.contract.present ? data.contract.value : this.contract,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredProduct(')
          ..write('id: $id, ')
          ..write('contract: $contract')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, contract);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredProduct &&
          other.id == this.id &&
          other.contract == this.contract);
}

class StoredProductsCompanion extends UpdateCompanion<StoredProduct> {
  final Value<String> id;
  final Value<String> contract;
  final Value<int> rowid;
  const StoredProductsCompanion({
    this.id = const Value.absent(),
    this.contract = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoredProductsCompanion.insert({
    required String id,
    required String contract,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       contract = Value(contract);
  static Insertable<StoredProduct> custom({
    Expression<String>? id,
    Expression<String>? contract,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (contract != null) 'contract': contract,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoredProductsCompanion copyWith({
    Value<String>? id,
    Value<String>? contract,
    Value<int>? rowid,
  }) {
    return StoredProductsCompanion(
      id: id ?? this.id,
      contract: contract ?? this.contract,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (contract.present) {
      map['contract'] = Variable<String>(contract.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoredProductsCompanion(')
          ..write('id: $id, ')
          ..write('contract: $contract, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StoredOrdersTable extends StoredOrders
    with TableInfo<$StoredOrdersTable, StoredOrder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoredOrdersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contractMeta = const VerificationMeta(
    'contract',
  );
  @override
  late final GeneratedColumn<String> contract = GeneratedColumn<String>(
    'contract',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, contract];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stored_orders';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoredOrder> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('contract')) {
      context.handle(
        _contractMeta,
        contract.isAcceptableOrUnknown(data['contract']!, _contractMeta),
      );
    } else if (isInserting) {
      context.missing(_contractMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoredOrder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredOrder(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      contract: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contract'],
      )!,
    );
  }

  @override
  $StoredOrdersTable createAlias(String alias) {
    return $StoredOrdersTable(attachedDatabase, alias);
  }
}

class StoredOrder extends DataClass implements Insertable<StoredOrder> {
  final String id;
  final String contract;
  const StoredOrder({required this.id, required this.contract});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['contract'] = Variable<String>(contract);
    return map;
  }

  StoredOrdersCompanion toCompanion(bool nullToAbsent) {
    return StoredOrdersCompanion(id: Value(id), contract: Value(contract));
  }

  factory StoredOrder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredOrder(
      id: serializer.fromJson<String>(json['id']),
      contract: serializer.fromJson<String>(json['contract']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'contract': serializer.toJson<String>(contract),
    };
  }

  StoredOrder copyWith({String? id, String? contract}) =>
      StoredOrder(id: id ?? this.id, contract: contract ?? this.contract);
  StoredOrder copyWithCompanion(StoredOrdersCompanion data) {
    return StoredOrder(
      id: data.id.present ? data.id.value : this.id,
      contract: data.contract.present ? data.contract.value : this.contract,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredOrder(')
          ..write('id: $id, ')
          ..write('contract: $contract')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, contract);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredOrder &&
          other.id == this.id &&
          other.contract == this.contract);
}

class StoredOrdersCompanion extends UpdateCompanion<StoredOrder> {
  final Value<String> id;
  final Value<String> contract;
  final Value<int> rowid;
  const StoredOrdersCompanion({
    this.id = const Value.absent(),
    this.contract = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoredOrdersCompanion.insert({
    required String id,
    required String contract,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       contract = Value(contract);
  static Insertable<StoredOrder> custom({
    Expression<String>? id,
    Expression<String>? contract,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (contract != null) 'contract': contract,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoredOrdersCompanion copyWith({
    Value<String>? id,
    Value<String>? contract,
    Value<int>? rowid,
  }) {
    return StoredOrdersCompanion(
      id: id ?? this.id,
      contract: contract ?? this.contract,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (contract.present) {
      map['contract'] = Variable<String>(contract.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoredOrdersCompanion(')
          ..write('id: $id, ')
          ..write('contract: $contract, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StoredProducersTable extends StoredProducers
    with TableInfo<$StoredProducersTable, StoredProducer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoredProducersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contractMeta = const VerificationMeta(
    'contract',
  );
  @override
  late final GeneratedColumn<String> contract = GeneratedColumn<String>(
    'contract',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, contract];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stored_producers';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoredProducer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('contract')) {
      context.handle(
        _contractMeta,
        contract.isAcceptableOrUnknown(data['contract']!, _contractMeta),
      );
    } else if (isInserting) {
      context.missing(_contractMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoredProducer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredProducer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      contract: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contract'],
      )!,
    );
  }

  @override
  $StoredProducersTable createAlias(String alias) {
    return $StoredProducersTable(attachedDatabase, alias);
  }
}

class StoredProducer extends DataClass implements Insertable<StoredProducer> {
  final String id;
  final String contract;
  const StoredProducer({required this.id, required this.contract});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['contract'] = Variable<String>(contract);
    return map;
  }

  StoredProducersCompanion toCompanion(bool nullToAbsent) {
    return StoredProducersCompanion(id: Value(id), contract: Value(contract));
  }

  factory StoredProducer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredProducer(
      id: serializer.fromJson<String>(json['id']),
      contract: serializer.fromJson<String>(json['contract']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'contract': serializer.toJson<String>(contract),
    };
  }

  StoredProducer copyWith({String? id, String? contract}) =>
      StoredProducer(id: id ?? this.id, contract: contract ?? this.contract);
  StoredProducer copyWithCompanion(StoredProducersCompanion data) {
    return StoredProducer(
      id: data.id.present ? data.id.value : this.id,
      contract: data.contract.present ? data.contract.value : this.contract,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredProducer(')
          ..write('id: $id, ')
          ..write('contract: $contract')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, contract);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredProducer &&
          other.id == this.id &&
          other.contract == this.contract);
}

class StoredProducersCompanion extends UpdateCompanion<StoredProducer> {
  final Value<String> id;
  final Value<String> contract;
  final Value<int> rowid;
  const StoredProducersCompanion({
    this.id = const Value.absent(),
    this.contract = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoredProducersCompanion.insert({
    required String id,
    required String contract,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       contract = Value(contract);
  static Insertable<StoredProducer> custom({
    Expression<String>? id,
    Expression<String>? contract,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (contract != null) 'contract': contract,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoredProducersCompanion copyWith({
    Value<String>? id,
    Value<String>? contract,
    Value<int>? rowid,
  }) {
    return StoredProducersCompanion(
      id: id ?? this.id,
      contract: contract ?? this.contract,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (contract.present) {
      map['contract'] = Variable<String>(contract.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoredProducersCompanion(')
          ..write('id: $id, ')
          ..write('contract: $contract, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ShopRefreshesTable extends ShopRefreshes
    with TableInfo<$ShopRefreshesTable, ShopRefreshe> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShopRefreshesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _refreshedAtMeta = const VerificationMeta(
    'refreshedAt',
  );
  @override
  late final GeneratedColumn<DateTime> refreshedAt = GeneratedColumn<DateTime>(
    'refreshed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, refreshedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shop_refreshes';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShopRefreshe> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('refreshed_at')) {
      context.handle(
        _refreshedAtMeta,
        refreshedAt.isAcceptableOrUnknown(
          data['refreshed_at']!,
          _refreshedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_refreshedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ShopRefreshe map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShopRefreshe(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      refreshedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}refreshed_at'],
      )!,
    );
  }

  @override
  $ShopRefreshesTable createAlias(String alias) {
    return $ShopRefreshesTable(attachedDatabase, alias);
  }
}

class ShopRefreshe extends DataClass implements Insertable<ShopRefreshe> {
  final int id;
  final DateTime refreshedAt;
  const ShopRefreshe({required this.id, required this.refreshedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['refreshed_at'] = Variable<DateTime>(refreshedAt);
    return map;
  }

  ShopRefreshesCompanion toCompanion(bool nullToAbsent) {
    return ShopRefreshesCompanion(
      id: Value(id),
      refreshedAt: Value(refreshedAt),
    );
  }

  factory ShopRefreshe.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShopRefreshe(
      id: serializer.fromJson<int>(json['id']),
      refreshedAt: serializer.fromJson<DateTime>(json['refreshedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'refreshedAt': serializer.toJson<DateTime>(refreshedAt),
    };
  }

  ShopRefreshe copyWith({int? id, DateTime? refreshedAt}) => ShopRefreshe(
    id: id ?? this.id,
    refreshedAt: refreshedAt ?? this.refreshedAt,
  );
  ShopRefreshe copyWithCompanion(ShopRefreshesCompanion data) {
    return ShopRefreshe(
      id: data.id.present ? data.id.value : this.id,
      refreshedAt: data.refreshedAt.present
          ? data.refreshedAt.value
          : this.refreshedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShopRefreshe(')
          ..write('id: $id, ')
          ..write('refreshedAt: $refreshedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, refreshedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShopRefreshe &&
          other.id == this.id &&
          other.refreshedAt == this.refreshedAt);
}

class ShopRefreshesCompanion extends UpdateCompanion<ShopRefreshe> {
  final Value<int> id;
  final Value<DateTime> refreshedAt;
  const ShopRefreshesCompanion({
    this.id = const Value.absent(),
    this.refreshedAt = const Value.absent(),
  });
  ShopRefreshesCompanion.insert({
    this.id = const Value.absent(),
    required DateTime refreshedAt,
  }) : refreshedAt = Value(refreshedAt);
  static Insertable<ShopRefreshe> custom({
    Expression<int>? id,
    Expression<DateTime>? refreshedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (refreshedAt != null) 'refreshed_at': refreshedAt,
    });
  }

  ShopRefreshesCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? refreshedAt,
  }) {
    return ShopRefreshesCompanion(
      id: id ?? this.id,
      refreshedAt: refreshedAt ?? this.refreshedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (refreshedAt.present) {
      map['refreshed_at'] = Variable<DateTime>(refreshedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShopRefreshesCompanion(')
          ..write('id: $id, ')
          ..write('refreshedAt: $refreshedAt')
          ..write(')'))
        .toString();
  }
}

class $SignedInUsersTable extends SignedInUsers
    with TableInfo<$SignedInUsersTable, SignedInUser> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SignedInUsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contractMeta = const VerificationMeta(
    'contract',
  );
  @override
  late final GeneratedColumn<String> contract = GeneratedColumn<String>(
    'contract',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, contract];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'signed_in_users';
  @override
  VerificationContext validateIntegrity(
    Insertable<SignedInUser> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('contract')) {
      context.handle(
        _contractMeta,
        contract.isAcceptableOrUnknown(data['contract']!, _contractMeta),
      );
    } else if (isInserting) {
      context.missing(_contractMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SignedInUser map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SignedInUser(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      contract: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contract'],
      )!,
    );
  }

  @override
  $SignedInUsersTable createAlias(String alias) {
    return $SignedInUsersTable(attachedDatabase, alias);
  }
}

class SignedInUser extends DataClass implements Insertable<SignedInUser> {
  final String id;
  final String contract;
  const SignedInUser({required this.id, required this.contract});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['contract'] = Variable<String>(contract);
    return map;
  }

  SignedInUsersCompanion toCompanion(bool nullToAbsent) {
    return SignedInUsersCompanion(id: Value(id), contract: Value(contract));
  }

  factory SignedInUser.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SignedInUser(
      id: serializer.fromJson<String>(json['id']),
      contract: serializer.fromJson<String>(json['contract']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'contract': serializer.toJson<String>(contract),
    };
  }

  SignedInUser copyWith({String? id, String? contract}) =>
      SignedInUser(id: id ?? this.id, contract: contract ?? this.contract);
  SignedInUser copyWithCompanion(SignedInUsersCompanion data) {
    return SignedInUser(
      id: data.id.present ? data.id.value : this.id,
      contract: data.contract.present ? data.contract.value : this.contract,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SignedInUser(')
          ..write('id: $id, ')
          ..write('contract: $contract')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, contract);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SignedInUser &&
          other.id == this.id &&
          other.contract == this.contract);
}

class SignedInUsersCompanion extends UpdateCompanion<SignedInUser> {
  final Value<String> id;
  final Value<String> contract;
  final Value<int> rowid;
  const SignedInUsersCompanion({
    this.id = const Value.absent(),
    this.contract = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SignedInUsersCompanion.insert({
    required String id,
    required String contract,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       contract = Value(contract);
  static Insertable<SignedInUser> custom({
    Expression<String>? id,
    Expression<String>? contract,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (contract != null) 'contract': contract,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SignedInUsersCompanion copyWith({
    Value<String>? id,
    Value<String>? contract,
    Value<int>? rowid,
  }) {
    return SignedInUsersCompanion(
      id: id ?? this.id,
      contract: contract ?? this.contract,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (contract.present) {
      map['contract'] = Variable<String>(contract.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SignedInUsersCompanion(')
          ..write('id: $id, ')
          ..write('contract: $contract, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTable extends Outbox with TableInfo<$OutboxTable, OutboxData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _idempotencyKeyMeta = const VerificationMeta(
    'idempotencyKey',
  );
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
    'idempotency_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _buyerIdMeta = const VerificationMeta(
    'buyerId',
  );
  @override
  late final GeneratedColumn<String> buyerId = GeneratedColumn<String>(
    'buyer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<String> orderId = GeneratedColumn<String>(
    'order_id',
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
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _problemMeta = const VerificationMeta(
    'problem',
  );
  @override
  late final GeneratedColumn<String> problem = GeneratedColumn<String>(
    'problem',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    idempotencyKey,
    buyerId,
    orderId,
    kind,
    recordedAt,
    problem,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
        _idempotencyKeyMeta,
        idempotencyKey.isAcceptableOrUnknown(
          data['idempotency_key']!,
          _idempotencyKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    if (data.containsKey('buyer_id')) {
      context.handle(
        _buyerIdMeta,
        buyerId.isAcceptableOrUnknown(data['buyer_id']!, _buyerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_buyerIdMeta);
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    if (data.containsKey('problem')) {
      context.handle(
        _problemMeta,
        problem.isAcceptableOrUnknown(data['problem']!, _problemMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutboxData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      idempotencyKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idempotency_key'],
      )!,
      buyerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}buyer_id'],
      )!,
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}order_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
      problem: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}problem'],
      ),
    );
  }

  @override
  $OutboxTable createAlias(String alias) {
    return $OutboxTable(attachedDatabase, alias);
  }
}

class OutboxData extends DataClass implements Insertable<OutboxData> {
  final int id;
  final String idempotencyKey;
  final String buyerId;
  final String orderId;
  final String kind;
  final DateTime recordedAt;
  final String? problem;
  const OutboxData({
    required this.id,
    required this.idempotencyKey,
    required this.buyerId,
    required this.orderId,
    required this.kind,
    required this.recordedAt,
    this.problem,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    map['buyer_id'] = Variable<String>(buyerId);
    map['order_id'] = Variable<String>(orderId);
    map['kind'] = Variable<String>(kind);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    if (!nullToAbsent || problem != null) {
      map['problem'] = Variable<String>(problem);
    }
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(
      id: Value(id),
      idempotencyKey: Value(idempotencyKey),
      buyerId: Value(buyerId),
      orderId: Value(orderId),
      kind: Value(kind),
      recordedAt: Value(recordedAt),
      problem: problem == null && nullToAbsent
          ? const Value.absent()
          : Value(problem),
    );
  }

  factory OutboxData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxData(
      id: serializer.fromJson<int>(json['id']),
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
      buyerId: serializer.fromJson<String>(json['buyerId']),
      orderId: serializer.fromJson<String>(json['orderId']),
      kind: serializer.fromJson<String>(json['kind']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
      problem: serializer.fromJson<String?>(json['problem']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
      'buyerId': serializer.toJson<String>(buyerId),
      'orderId': serializer.toJson<String>(orderId),
      'kind': serializer.toJson<String>(kind),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
      'problem': serializer.toJson<String?>(problem),
    };
  }

  OutboxData copyWith({
    int? id,
    String? idempotencyKey,
    String? buyerId,
    String? orderId,
    String? kind,
    DateTime? recordedAt,
    Value<String?> problem = const Value.absent(),
  }) => OutboxData(
    id: id ?? this.id,
    idempotencyKey: idempotencyKey ?? this.idempotencyKey,
    buyerId: buyerId ?? this.buyerId,
    orderId: orderId ?? this.orderId,
    kind: kind ?? this.kind,
    recordedAt: recordedAt ?? this.recordedAt,
    problem: problem.present ? problem.value : this.problem,
  );
  OutboxData copyWithCompanion(OutboxCompanion data) {
    return OutboxData(
      id: data.id.present ? data.id.value : this.id,
      idempotencyKey: data.idempotencyKey.present
          ? data.idempotencyKey.value
          : this.idempotencyKey,
      buyerId: data.buyerId.present ? data.buyerId.value : this.buyerId,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      kind: data.kind.present ? data.kind.value : this.kind,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
      problem: data.problem.present ? data.problem.value : this.problem,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxData(')
          ..write('id: $id, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('buyerId: $buyerId, ')
          ..write('orderId: $orderId, ')
          ..write('kind: $kind, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('problem: $problem')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    idempotencyKey,
    buyerId,
    orderId,
    kind,
    recordedAt,
    problem,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxData &&
          other.id == this.id &&
          other.idempotencyKey == this.idempotencyKey &&
          other.buyerId == this.buyerId &&
          other.orderId == this.orderId &&
          other.kind == this.kind &&
          other.recordedAt == this.recordedAt &&
          other.problem == this.problem);
}

class OutboxCompanion extends UpdateCompanion<OutboxData> {
  final Value<int> id;
  final Value<String> idempotencyKey;
  final Value<String> buyerId;
  final Value<String> orderId;
  final Value<String> kind;
  final Value<DateTime> recordedAt;
  final Value<String?> problem;
  const OutboxCompanion({
    this.id = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    this.buyerId = const Value.absent(),
    this.orderId = const Value.absent(),
    this.kind = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.problem = const Value.absent(),
  });
  OutboxCompanion.insert({
    this.id = const Value.absent(),
    required String idempotencyKey,
    required String buyerId,
    required String orderId,
    required String kind,
    required DateTime recordedAt,
    this.problem = const Value.absent(),
  }) : idempotencyKey = Value(idempotencyKey),
       buyerId = Value(buyerId),
       orderId = Value(orderId),
       kind = Value(kind),
       recordedAt = Value(recordedAt);
  static Insertable<OutboxData> custom({
    Expression<int>? id,
    Expression<String>? idempotencyKey,
    Expression<String>? buyerId,
    Expression<String>? orderId,
    Expression<String>? kind,
    Expression<DateTime>? recordedAt,
    Expression<String>? problem,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (buyerId != null) 'buyer_id': buyerId,
      if (orderId != null) 'order_id': orderId,
      if (kind != null) 'kind': kind,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (problem != null) 'problem': problem,
    });
  }

  OutboxCompanion copyWith({
    Value<int>? id,
    Value<String>? idempotencyKey,
    Value<String>? buyerId,
    Value<String>? orderId,
    Value<String>? kind,
    Value<DateTime>? recordedAt,
    Value<String?>? problem,
  }) {
    return OutboxCompanion(
      id: id ?? this.id,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      buyerId: buyerId ?? this.buyerId,
      orderId: orderId ?? this.orderId,
      kind: kind ?? this.kind,
      recordedAt: recordedAt ?? this.recordedAt,
      problem: problem ?? this.problem,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (buyerId.present) {
      map['buyer_id'] = Variable<String>(buyerId.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<String>(orderId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (problem.present) {
      map['problem'] = Variable<String>(problem.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('id: $id, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('buyerId: $buyerId, ')
          ..write('orderId: $orderId, ')
          ..write('kind: $kind, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('problem: $problem')
          ..write(')'))
        .toString();
  }
}

abstract class _$LocalDatabase extends GeneratedDatabase {
  _$LocalDatabase(QueryExecutor e) : super(e);
  $LocalDatabaseManager get managers => $LocalDatabaseManager(this);
  late final $StoredProductsTable storedProducts = $StoredProductsTable(this);
  late final $StoredOrdersTable storedOrders = $StoredOrdersTable(this);
  late final $StoredProducersTable storedProducers = $StoredProducersTable(
    this,
  );
  late final $ShopRefreshesTable shopRefreshes = $ShopRefreshesTable(this);
  late final $SignedInUsersTable signedInUsers = $SignedInUsersTable(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    storedProducts,
    storedOrders,
    storedProducers,
    shopRefreshes,
    signedInUsers,
    outbox,
  ];
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$StoredProductsTableCreateCompanionBuilder =
    StoredProductsCompanion Function({
      required String id,
      required String contract,
      Value<int> rowid,
    });
typedef $$StoredProductsTableUpdateCompanionBuilder =
    StoredProductsCompanion Function({
      Value<String> id,
      Value<String> contract,
      Value<int> rowid,
    });

class $$StoredProductsTableFilterComposer
    extends Composer<_$LocalDatabase, $StoredProductsTable> {
  $$StoredProductsTableFilterComposer({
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

  ColumnFilters<String> get contract => $composableBuilder(
    column: $table.contract,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StoredProductsTableOrderingComposer
    extends Composer<_$LocalDatabase, $StoredProductsTable> {
  $$StoredProductsTableOrderingComposer({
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

  ColumnOrderings<String> get contract => $composableBuilder(
    column: $table.contract,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StoredProductsTableAnnotationComposer
    extends Composer<_$LocalDatabase, $StoredProductsTable> {
  $$StoredProductsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get contract =>
      $composableBuilder(column: $table.contract, builder: (column) => column);
}

class $$StoredProductsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $StoredProductsTable,
          StoredProduct,
          $$StoredProductsTableFilterComposer,
          $$StoredProductsTableOrderingComposer,
          $$StoredProductsTableAnnotationComposer,
          $$StoredProductsTableCreateCompanionBuilder,
          $$StoredProductsTableUpdateCompanionBuilder,
          (
            StoredProduct,
            BaseReferences<
              _$LocalDatabase,
              $StoredProductsTable,
              StoredProduct
            >,
          ),
          StoredProduct,
          PrefetchHooks Function()
        > {
  $$StoredProductsTableTableManager(
    _$LocalDatabase db,
    $StoredProductsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoredProductsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoredProductsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoredProductsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> contract = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoredProductsCompanion(
                id: id,
                contract: contract,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String contract,
                Value<int> rowid = const Value.absent(),
              }) => StoredProductsCompanion.insert(
                id: id,
                contract: contract,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StoredProductsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $StoredProductsTable,
      StoredProduct,
      $$StoredProductsTableFilterComposer,
      $$StoredProductsTableOrderingComposer,
      $$StoredProductsTableAnnotationComposer,
      $$StoredProductsTableCreateCompanionBuilder,
      $$StoredProductsTableUpdateCompanionBuilder,
      (
        StoredProduct,
        BaseReferences<_$LocalDatabase, $StoredProductsTable, StoredProduct>,
      ),
      StoredProduct,
      PrefetchHooks Function()
    >;
typedef $$StoredOrdersTableCreateCompanionBuilder =
    StoredOrdersCompanion Function({
      required String id,
      required String contract,
      Value<int> rowid,
    });
typedef $$StoredOrdersTableUpdateCompanionBuilder =
    StoredOrdersCompanion Function({
      Value<String> id,
      Value<String> contract,
      Value<int> rowid,
    });

class $$StoredOrdersTableFilterComposer
    extends Composer<_$LocalDatabase, $StoredOrdersTable> {
  $$StoredOrdersTableFilterComposer({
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

  ColumnFilters<String> get contract => $composableBuilder(
    column: $table.contract,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StoredOrdersTableOrderingComposer
    extends Composer<_$LocalDatabase, $StoredOrdersTable> {
  $$StoredOrdersTableOrderingComposer({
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

  ColumnOrderings<String> get contract => $composableBuilder(
    column: $table.contract,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StoredOrdersTableAnnotationComposer
    extends Composer<_$LocalDatabase, $StoredOrdersTable> {
  $$StoredOrdersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get contract =>
      $composableBuilder(column: $table.contract, builder: (column) => column);
}

class $$StoredOrdersTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $StoredOrdersTable,
          StoredOrder,
          $$StoredOrdersTableFilterComposer,
          $$StoredOrdersTableOrderingComposer,
          $$StoredOrdersTableAnnotationComposer,
          $$StoredOrdersTableCreateCompanionBuilder,
          $$StoredOrdersTableUpdateCompanionBuilder,
          (
            StoredOrder,
            BaseReferences<_$LocalDatabase, $StoredOrdersTable, StoredOrder>,
          ),
          StoredOrder,
          PrefetchHooks Function()
        > {
  $$StoredOrdersTableTableManager(_$LocalDatabase db, $StoredOrdersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoredOrdersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoredOrdersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoredOrdersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> contract = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoredOrdersCompanion(
                id: id,
                contract: contract,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String contract,
                Value<int> rowid = const Value.absent(),
              }) => StoredOrdersCompanion.insert(
                id: id,
                contract: contract,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StoredOrdersTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $StoredOrdersTable,
      StoredOrder,
      $$StoredOrdersTableFilterComposer,
      $$StoredOrdersTableOrderingComposer,
      $$StoredOrdersTableAnnotationComposer,
      $$StoredOrdersTableCreateCompanionBuilder,
      $$StoredOrdersTableUpdateCompanionBuilder,
      (
        StoredOrder,
        BaseReferences<_$LocalDatabase, $StoredOrdersTable, StoredOrder>,
      ),
      StoredOrder,
      PrefetchHooks Function()
    >;
typedef $$StoredProducersTableCreateCompanionBuilder =
    StoredProducersCompanion Function({
      required String id,
      required String contract,
      Value<int> rowid,
    });
typedef $$StoredProducersTableUpdateCompanionBuilder =
    StoredProducersCompanion Function({
      Value<String> id,
      Value<String> contract,
      Value<int> rowid,
    });

class $$StoredProducersTableFilterComposer
    extends Composer<_$LocalDatabase, $StoredProducersTable> {
  $$StoredProducersTableFilterComposer({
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

  ColumnFilters<String> get contract => $composableBuilder(
    column: $table.contract,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StoredProducersTableOrderingComposer
    extends Composer<_$LocalDatabase, $StoredProducersTable> {
  $$StoredProducersTableOrderingComposer({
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

  ColumnOrderings<String> get contract => $composableBuilder(
    column: $table.contract,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StoredProducersTableAnnotationComposer
    extends Composer<_$LocalDatabase, $StoredProducersTable> {
  $$StoredProducersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get contract =>
      $composableBuilder(column: $table.contract, builder: (column) => column);
}

class $$StoredProducersTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $StoredProducersTable,
          StoredProducer,
          $$StoredProducersTableFilterComposer,
          $$StoredProducersTableOrderingComposer,
          $$StoredProducersTableAnnotationComposer,
          $$StoredProducersTableCreateCompanionBuilder,
          $$StoredProducersTableUpdateCompanionBuilder,
          (
            StoredProducer,
            BaseReferences<
              _$LocalDatabase,
              $StoredProducersTable,
              StoredProducer
            >,
          ),
          StoredProducer,
          PrefetchHooks Function()
        > {
  $$StoredProducersTableTableManager(
    _$LocalDatabase db,
    $StoredProducersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoredProducersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoredProducersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoredProducersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> contract = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoredProducersCompanion(
                id: id,
                contract: contract,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String contract,
                Value<int> rowid = const Value.absent(),
              }) => StoredProducersCompanion.insert(
                id: id,
                contract: contract,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StoredProducersTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $StoredProducersTable,
      StoredProducer,
      $$StoredProducersTableFilterComposer,
      $$StoredProducersTableOrderingComposer,
      $$StoredProducersTableAnnotationComposer,
      $$StoredProducersTableCreateCompanionBuilder,
      $$StoredProducersTableUpdateCompanionBuilder,
      (
        StoredProducer,
        BaseReferences<_$LocalDatabase, $StoredProducersTable, StoredProducer>,
      ),
      StoredProducer,
      PrefetchHooks Function()
    >;
typedef $$ShopRefreshesTableCreateCompanionBuilder =
    ShopRefreshesCompanion Function({
      Value<int> id,
      required DateTime refreshedAt,
    });
typedef $$ShopRefreshesTableUpdateCompanionBuilder =
    ShopRefreshesCompanion Function({
      Value<int> id,
      Value<DateTime> refreshedAt,
    });

class $$ShopRefreshesTableFilterComposer
    extends Composer<_$LocalDatabase, $ShopRefreshesTable> {
  $$ShopRefreshesTableFilterComposer({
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

  ColumnFilters<DateTime> get refreshedAt => $composableBuilder(
    column: $table.refreshedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ShopRefreshesTableOrderingComposer
    extends Composer<_$LocalDatabase, $ShopRefreshesTable> {
  $$ShopRefreshesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get refreshedAt => $composableBuilder(
    column: $table.refreshedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ShopRefreshesTableAnnotationComposer
    extends Composer<_$LocalDatabase, $ShopRefreshesTable> {
  $$ShopRefreshesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get refreshedAt => $composableBuilder(
    column: $table.refreshedAt,
    builder: (column) => column,
  );
}

class $$ShopRefreshesTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $ShopRefreshesTable,
          ShopRefreshe,
          $$ShopRefreshesTableFilterComposer,
          $$ShopRefreshesTableOrderingComposer,
          $$ShopRefreshesTableAnnotationComposer,
          $$ShopRefreshesTableCreateCompanionBuilder,
          $$ShopRefreshesTableUpdateCompanionBuilder,
          (
            ShopRefreshe,
            BaseReferences<_$LocalDatabase, $ShopRefreshesTable, ShopRefreshe>,
          ),
          ShopRefreshe,
          PrefetchHooks Function()
        > {
  $$ShopRefreshesTableTableManager(
    _$LocalDatabase db,
    $ShopRefreshesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShopRefreshesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShopRefreshesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShopRefreshesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> refreshedAt = const Value.absent(),
              }) => ShopRefreshesCompanion(id: id, refreshedAt: refreshedAt),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime refreshedAt,
              }) => ShopRefreshesCompanion.insert(
                id: id,
                refreshedAt: refreshedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ShopRefreshesTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $ShopRefreshesTable,
      ShopRefreshe,
      $$ShopRefreshesTableFilterComposer,
      $$ShopRefreshesTableOrderingComposer,
      $$ShopRefreshesTableAnnotationComposer,
      $$ShopRefreshesTableCreateCompanionBuilder,
      $$ShopRefreshesTableUpdateCompanionBuilder,
      (
        ShopRefreshe,
        BaseReferences<_$LocalDatabase, $ShopRefreshesTable, ShopRefreshe>,
      ),
      ShopRefreshe,
      PrefetchHooks Function()
    >;
typedef $$SignedInUsersTableCreateCompanionBuilder =
    SignedInUsersCompanion Function({
      required String id,
      required String contract,
      Value<int> rowid,
    });
typedef $$SignedInUsersTableUpdateCompanionBuilder =
    SignedInUsersCompanion Function({
      Value<String> id,
      Value<String> contract,
      Value<int> rowid,
    });

class $$SignedInUsersTableFilterComposer
    extends Composer<_$LocalDatabase, $SignedInUsersTable> {
  $$SignedInUsersTableFilterComposer({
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

  ColumnFilters<String> get contract => $composableBuilder(
    column: $table.contract,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SignedInUsersTableOrderingComposer
    extends Composer<_$LocalDatabase, $SignedInUsersTable> {
  $$SignedInUsersTableOrderingComposer({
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

  ColumnOrderings<String> get contract => $composableBuilder(
    column: $table.contract,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SignedInUsersTableAnnotationComposer
    extends Composer<_$LocalDatabase, $SignedInUsersTable> {
  $$SignedInUsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get contract =>
      $composableBuilder(column: $table.contract, builder: (column) => column);
}

class $$SignedInUsersTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $SignedInUsersTable,
          SignedInUser,
          $$SignedInUsersTableFilterComposer,
          $$SignedInUsersTableOrderingComposer,
          $$SignedInUsersTableAnnotationComposer,
          $$SignedInUsersTableCreateCompanionBuilder,
          $$SignedInUsersTableUpdateCompanionBuilder,
          (
            SignedInUser,
            BaseReferences<_$LocalDatabase, $SignedInUsersTable, SignedInUser>,
          ),
          SignedInUser,
          PrefetchHooks Function()
        > {
  $$SignedInUsersTableTableManager(
    _$LocalDatabase db,
    $SignedInUsersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SignedInUsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SignedInUsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SignedInUsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> contract = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SignedInUsersCompanion(
                id: id,
                contract: contract,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String contract,
                Value<int> rowid = const Value.absent(),
              }) => SignedInUsersCompanion.insert(
                id: id,
                contract: contract,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SignedInUsersTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $SignedInUsersTable,
      SignedInUser,
      $$SignedInUsersTableFilterComposer,
      $$SignedInUsersTableOrderingComposer,
      $$SignedInUsersTableAnnotationComposer,
      $$SignedInUsersTableCreateCompanionBuilder,
      $$SignedInUsersTableUpdateCompanionBuilder,
      (
        SignedInUser,
        BaseReferences<_$LocalDatabase, $SignedInUsersTable, SignedInUser>,
      ),
      SignedInUser,
      PrefetchHooks Function()
    >;
typedef $$OutboxTableCreateCompanionBuilder =
    OutboxCompanion Function({
      Value<int> id,
      required String idempotencyKey,
      required String buyerId,
      required String orderId,
      required String kind,
      required DateTime recordedAt,
      Value<String?> problem,
    });
typedef $$OutboxTableUpdateCompanionBuilder =
    OutboxCompanion Function({
      Value<int> id,
      Value<String> idempotencyKey,
      Value<String> buyerId,
      Value<String> orderId,
      Value<String> kind,
      Value<DateTime> recordedAt,
      Value<String?> problem,
    });

class $$OutboxTableFilterComposer
    extends Composer<_$LocalDatabase, $OutboxTable> {
  $$OutboxTableFilterComposer({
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

  ColumnFilters<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get buyerId => $composableBuilder(
    column: $table.buyerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get problem => $composableBuilder(
    column: $table.problem,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxTableOrderingComposer
    extends Composer<_$LocalDatabase, $OutboxTable> {
  $$OutboxTableOrderingComposer({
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

  ColumnOrderings<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get buyerId => $composableBuilder(
    column: $table.buyerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orderId => $composableBuilder(
    column: $table.orderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get problem => $composableBuilder(
    column: $table.problem,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxTableAnnotationComposer
    extends Composer<_$LocalDatabase, $OutboxTable> {
  $$OutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get buyerId =>
      $composableBuilder(column: $table.buyerId, builder: (column) => column);

  GeneratedColumn<String> get orderId =>
      $composableBuilder(column: $table.orderId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get problem =>
      $composableBuilder(column: $table.problem, builder: (column) => column);
}

class $$OutboxTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $OutboxTable,
          OutboxData,
          $$OutboxTableFilterComposer,
          $$OutboxTableOrderingComposer,
          $$OutboxTableAnnotationComposer,
          $$OutboxTableCreateCompanionBuilder,
          $$OutboxTableUpdateCompanionBuilder,
          (
            OutboxData,
            BaseReferences<_$LocalDatabase, $OutboxTable, OutboxData>,
          ),
          OutboxData,
          PrefetchHooks Function()
        > {
  $$OutboxTableTableManager(_$LocalDatabase db, $OutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> idempotencyKey = const Value.absent(),
                Value<String> buyerId = const Value.absent(),
                Value<String> orderId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<String?> problem = const Value.absent(),
              }) => OutboxCompanion(
                id: id,
                idempotencyKey: idempotencyKey,
                buyerId: buyerId,
                orderId: orderId,
                kind: kind,
                recordedAt: recordedAt,
                problem: problem,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String idempotencyKey,
                required String buyerId,
                required String orderId,
                required String kind,
                required DateTime recordedAt,
                Value<String?> problem = const Value.absent(),
              }) => OutboxCompanion.insert(
                id: id,
                idempotencyKey: idempotencyKey,
                buyerId: buyerId,
                orderId: orderId,
                kind: kind,
                recordedAt: recordedAt,
                problem: problem,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $OutboxTable,
      OutboxData,
      $$OutboxTableFilterComposer,
      $$OutboxTableOrderingComposer,
      $$OutboxTableAnnotationComposer,
      $$OutboxTableCreateCompanionBuilder,
      $$OutboxTableUpdateCompanionBuilder,
      (OutboxData, BaseReferences<_$LocalDatabase, $OutboxTable, OutboxData>),
      OutboxData,
      PrefetchHooks Function()
    >;

class $LocalDatabaseManager {
  final _$LocalDatabase _db;
  $LocalDatabaseManager(this._db);
  $$StoredProductsTableTableManager get storedProducts =>
      $$StoredProductsTableTableManager(_db, _db.storedProducts);
  $$StoredOrdersTableTableManager get storedOrders =>
      $$StoredOrdersTableTableManager(_db, _db.storedOrders);
  $$StoredProducersTableTableManager get storedProducers =>
      $$StoredProducersTableTableManager(_db, _db.storedProducers);
  $$ShopRefreshesTableTableManager get shopRefreshes =>
      $$ShopRefreshesTableTableManager(_db, _db.shopRefreshes);
  $$SignedInUsersTableTableManager get signedInUsers =>
      $$SignedInUsersTableTableManager(_db, _db.signedInUsers);
  $$OutboxTableTableManager get outbox =>
      $$OutboxTableTableManager(_db, _db.outbox);
}
