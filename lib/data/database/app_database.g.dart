// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UserProfilesTable extends UserProfiles
    with TableInfo<$UserProfilesTable, UserProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserProfilesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _quitDateMeta = const VerificationMeta(
    'quitDate',
  );
  @override
  late final GeneratedColumn<DateTime> quitDate = GeneratedColumn<DateTime>(
    'quit_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cigarettesPerDayMeta = const VerificationMeta(
    'cigarettesPerDay',
  );
  @override
  late final GeneratedColumn<int> cigarettesPerDay = GeneratedColumn<int>(
    'cigarettes_per_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _financialTrackingJsonMeta =
      const VerificationMeta('financialTrackingJson');
  @override
  late final GeneratedColumn<String> financialTrackingJson =
      GeneratedColumn<String>(
        'financial_tracking_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
      );
  static const VerificationMeta _userNameMeta = const VerificationMeta(
    'userName',
  );
  @override
  late final GeneratedColumn<String> userName = GeneratedColumn<String>(
    'user_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Alex'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    quitDate,
    cigarettesPerDay,
    financialTrackingJson,
    userName,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserProfile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('quit_date')) {
      context.handle(
        _quitDateMeta,
        quitDate.isAcceptableOrUnknown(data['quit_date']!, _quitDateMeta),
      );
    }
    if (data.containsKey('cigarettes_per_day')) {
      context.handle(
        _cigarettesPerDayMeta,
        cigarettesPerDay.isAcceptableOrUnknown(
          data['cigarettes_per_day']!,
          _cigarettesPerDayMeta,
        ),
      );
    }
    if (data.containsKey('financial_tracking_json')) {
      context.handle(
        _financialTrackingJsonMeta,
        financialTrackingJson.isAcceptableOrUnknown(
          data['financial_tracking_json']!,
          _financialTrackingJsonMeta,
        ),
      );
    }
    if (data.containsKey('user_name')) {
      context.handle(
        _userNameMeta,
        userName.isAcceptableOrUnknown(data['user_name']!, _userNameMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserProfile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      quitDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}quit_date'],
      ),
      cigarettesPerDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cigarettes_per_day'],
      )!,
      financialTrackingJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}financial_tracking_json'],
      )!,
      userName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_name'],
      )!,
    );
  }

  @override
  $UserProfilesTable createAlias(String alias) {
    return $UserProfilesTable(attachedDatabase, alias);
  }
}

class UserProfile extends DataClass implements Insertable<UserProfile> {
  final int id;
  final DateTime? quitDate;
  final int cigarettesPerDay;
  final String financialTrackingJson;
  final String userName;
  const UserProfile({
    required this.id,
    this.quitDate,
    required this.cigarettesPerDay,
    required this.financialTrackingJson,
    required this.userName,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || quitDate != null) {
      map['quit_date'] = Variable<DateTime>(quitDate);
    }
    map['cigarettes_per_day'] = Variable<int>(cigarettesPerDay);
    map['financial_tracking_json'] = Variable<String>(financialTrackingJson);
    map['user_name'] = Variable<String>(userName);
    return map;
  }

  UserProfilesCompanion toCompanion(bool nullToAbsent) {
    return UserProfilesCompanion(
      id: Value(id),
      quitDate: quitDate == null && nullToAbsent
          ? const Value.absent()
          : Value(quitDate),
      cigarettesPerDay: Value(cigarettesPerDay),
      financialTrackingJson: Value(financialTrackingJson),
      userName: Value(userName),
    );
  }

  factory UserProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserProfile(
      id: serializer.fromJson<int>(json['id']),
      quitDate: serializer.fromJson<DateTime?>(json['quitDate']),
      cigarettesPerDay: serializer.fromJson<int>(json['cigarettesPerDay']),
      financialTrackingJson: serializer.fromJson<String>(
        json['financialTrackingJson'],
      ),
      userName: serializer.fromJson<String>(json['userName']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'quitDate': serializer.toJson<DateTime?>(quitDate),
      'cigarettesPerDay': serializer.toJson<int>(cigarettesPerDay),
      'financialTrackingJson': serializer.toJson<String>(financialTrackingJson),
      'userName': serializer.toJson<String>(userName),
    };
  }

  UserProfile copyWith({
    int? id,
    Value<DateTime?> quitDate = const Value.absent(),
    int? cigarettesPerDay,
    String? financialTrackingJson,
    String? userName,
  }) => UserProfile(
    id: id ?? this.id,
    quitDate: quitDate.present ? quitDate.value : this.quitDate,
    cigarettesPerDay: cigarettesPerDay ?? this.cigarettesPerDay,
    financialTrackingJson: financialTrackingJson ?? this.financialTrackingJson,
    userName: userName ?? this.userName,
  );
  UserProfile copyWithCompanion(UserProfilesCompanion data) {
    return UserProfile(
      id: data.id.present ? data.id.value : this.id,
      quitDate: data.quitDate.present ? data.quitDate.value : this.quitDate,
      cigarettesPerDay: data.cigarettesPerDay.present
          ? data.cigarettesPerDay.value
          : this.cigarettesPerDay,
      financialTrackingJson: data.financialTrackingJson.present
          ? data.financialTrackingJson.value
          : this.financialTrackingJson,
      userName: data.userName.present ? data.userName.value : this.userName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserProfile(')
          ..write('id: $id, ')
          ..write('quitDate: $quitDate, ')
          ..write('cigarettesPerDay: $cigarettesPerDay, ')
          ..write('financialTrackingJson: $financialTrackingJson, ')
          ..write('userName: $userName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    quitDate,
    cigarettesPerDay,
    financialTrackingJson,
    userName,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserProfile &&
          other.id == this.id &&
          other.quitDate == this.quitDate &&
          other.cigarettesPerDay == this.cigarettesPerDay &&
          other.financialTrackingJson == this.financialTrackingJson &&
          other.userName == this.userName);
}

class UserProfilesCompanion extends UpdateCompanion<UserProfile> {
  final Value<int> id;
  final Value<DateTime?> quitDate;
  final Value<int> cigarettesPerDay;
  final Value<String> financialTrackingJson;
  final Value<String> userName;
  const UserProfilesCompanion({
    this.id = const Value.absent(),
    this.quitDate = const Value.absent(),
    this.cigarettesPerDay = const Value.absent(),
    this.financialTrackingJson = const Value.absent(),
    this.userName = const Value.absent(),
  });
  UserProfilesCompanion.insert({
    this.id = const Value.absent(),
    this.quitDate = const Value.absent(),
    this.cigarettesPerDay = const Value.absent(),
    this.financialTrackingJson = const Value.absent(),
    this.userName = const Value.absent(),
  });
  static Insertable<UserProfile> custom({
    Expression<int>? id,
    Expression<DateTime>? quitDate,
    Expression<int>? cigarettesPerDay,
    Expression<String>? financialTrackingJson,
    Expression<String>? userName,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (quitDate != null) 'quit_date': quitDate,
      if (cigarettesPerDay != null) 'cigarettes_per_day': cigarettesPerDay,
      if (financialTrackingJson != null)
        'financial_tracking_json': financialTrackingJson,
      if (userName != null) 'user_name': userName,
    });
  }

  UserProfilesCompanion copyWith({
    Value<int>? id,
    Value<DateTime?>? quitDate,
    Value<int>? cigarettesPerDay,
    Value<String>? financialTrackingJson,
    Value<String>? userName,
  }) {
    return UserProfilesCompanion(
      id: id ?? this.id,
      quitDate: quitDate ?? this.quitDate,
      cigarettesPerDay: cigarettesPerDay ?? this.cigarettesPerDay,
      financialTrackingJson:
          financialTrackingJson ?? this.financialTrackingJson,
      userName: userName ?? this.userName,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (quitDate.present) {
      map['quit_date'] = Variable<DateTime>(quitDate.value);
    }
    if (cigarettesPerDay.present) {
      map['cigarettes_per_day'] = Variable<int>(cigarettesPerDay.value);
    }
    if (financialTrackingJson.present) {
      map['financial_tracking_json'] = Variable<String>(
        financialTrackingJson.value,
      );
    }
    if (userName.present) {
      map['user_name'] = Variable<String>(userName.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserProfilesCompanion(')
          ..write('id: $id, ')
          ..write('quitDate: $quitDate, ')
          ..write('cigarettesPerDay: $cigarettesPerDay, ')
          ..write('financialTrackingJson: $financialTrackingJson, ')
          ..write('userName: $userName')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UserProfilesTable userProfiles = $UserProfilesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [userProfiles];
}

typedef $$UserProfilesTableCreateCompanionBuilder =
    UserProfilesCompanion Function({
      Value<int> id,
      Value<DateTime?> quitDate,
      Value<int> cigarettesPerDay,
      Value<String> financialTrackingJson,
      Value<String> userName,
    });
typedef $$UserProfilesTableUpdateCompanionBuilder =
    UserProfilesCompanion Function({
      Value<int> id,
      Value<DateTime?> quitDate,
      Value<int> cigarettesPerDay,
      Value<String> financialTrackingJson,
      Value<String> userName,
    });

class $$UserProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableFilterComposer({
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

  ColumnFilters<DateTime> get quitDate => $composableBuilder(
    column: $table.quitDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cigarettesPerDay => $composableBuilder(
    column: $table.cigarettesPerDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get financialTrackingJson => $composableBuilder(
    column: $table.financialTrackingJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userName => $composableBuilder(
    column: $table.userName,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get quitDate => $composableBuilder(
    column: $table.quitDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cigarettesPerDay => $composableBuilder(
    column: $table.cigarettesPerDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get financialTrackingJson => $composableBuilder(
    column: $table.financialTrackingJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userName => $composableBuilder(
    column: $table.userName,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get quitDate =>
      $composableBuilder(column: $table.quitDate, builder: (column) => column);

  GeneratedColumn<int> get cigarettesPerDay => $composableBuilder(
    column: $table.cigarettesPerDay,
    builder: (column) => column,
  );

  GeneratedColumn<String> get financialTrackingJson => $composableBuilder(
    column: $table.financialTrackingJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userName =>
      $composableBuilder(column: $table.userName, builder: (column) => column);
}

class $$UserProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserProfilesTable,
          UserProfile,
          $$UserProfilesTableFilterComposer,
          $$UserProfilesTableOrderingComposer,
          $$UserProfilesTableAnnotationComposer,
          $$UserProfilesTableCreateCompanionBuilder,
          $$UserProfilesTableUpdateCompanionBuilder,
          (
            UserProfile,
            BaseReferences<_$AppDatabase, $UserProfilesTable, UserProfile>,
          ),
          UserProfile,
          PrefetchHooks Function()
        > {
  $$UserProfilesTableTableManager(_$AppDatabase db, $UserProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime?> quitDate = const Value.absent(),
                Value<int> cigarettesPerDay = const Value.absent(),
                Value<String> financialTrackingJson = const Value.absent(),
                Value<String> userName = const Value.absent(),
              }) => UserProfilesCompanion(
                id: id,
                quitDate: quitDate,
                cigarettesPerDay: cigarettesPerDay,
                financialTrackingJson: financialTrackingJson,
                userName: userName,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime?> quitDate = const Value.absent(),
                Value<int> cigarettesPerDay = const Value.absent(),
                Value<String> financialTrackingJson = const Value.absent(),
                Value<String> userName = const Value.absent(),
              }) => UserProfilesCompanion.insert(
                id: id,
                quitDate: quitDate,
                cigarettesPerDay: cigarettesPerDay,
                financialTrackingJson: financialTrackingJson,
                userName: userName,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserProfilesTable,
      UserProfile,
      $$UserProfilesTableFilterComposer,
      $$UserProfilesTableOrderingComposer,
      $$UserProfilesTableAnnotationComposer,
      $$UserProfilesTableCreateCompanionBuilder,
      $$UserProfilesTableUpdateCompanionBuilder,
      (
        UserProfile,
        BaseReferences<_$AppDatabase, $UserProfilesTable, UserProfile>,
      ),
      UserProfile,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UserProfilesTableTableManager get userProfiles =>
      $$UserProfilesTableTableManager(_db, _db.userProfiles);
}
