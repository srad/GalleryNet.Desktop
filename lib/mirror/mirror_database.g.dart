// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mirror_database.dart';

// ignore_for_file: type=lint
class $MirrorEntriesTable extends MirrorEntries
    with TableInfo<$MirrorEntriesTable, MirrorEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MirrorEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  @override
  late final GeneratedColumn<String> mediaId = GeneratedColumn<String>(
    'media_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _relativePathMeta = const VerificationMeta(
    'relativePath',
  );
  @override
  late final GeneratedColumn<String> relativePath = GeneratedColumn<String>(
    'relative_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedAtMeta = const VerificationMeta(
    'modifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> modifiedAt = GeneratedColumn<DateTime>(
    'modified_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentHashMeta = const VerificationMeta(
    'contentHash',
  );
  @override
  late final GeneratedColumn<String> contentHash = GeneratedColumn<String>(
    'content_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<MirrorEntryState, int> state =
      GeneratedColumn<int>(
        'state',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<MirrorEntryState>($MirrorEntriesTable.$converterstate);
  @override
  List<GeneratedColumn> get $columns => [
    mediaId,
    relativePath,
    sizeBytes,
    modifiedAt,
    contentHash,
    state,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mirror_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<MirrorEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaIdMeta);
    }
    if (data.containsKey('relative_path')) {
      context.handle(
        _relativePathMeta,
        relativePath.isAcceptableOrUnknown(
          data['relative_path']!,
          _relativePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_relativePathMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('modified_at')) {
      context.handle(
        _modifiedAtMeta,
        modifiedAt.isAcceptableOrUnknown(data['modified_at']!, _modifiedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedAtMeta);
    }
    if (data.containsKey('content_hash')) {
      context.handle(
        _contentHashMeta,
        contentHash.isAcceptableOrUnknown(
          data['content_hash']!,
          _contentHashMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {mediaId};
  @override
  MirrorEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MirrorEntry(
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_id'],
      )!,
      relativePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relative_path'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      modifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}modified_at'],
      )!,
      contentHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_hash'],
      ),
      state: $MirrorEntriesTable.$converterstate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}state'],
        )!,
      ),
    );
  }

  @override
  $MirrorEntriesTable createAlias(String alias) {
    return $MirrorEntriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MirrorEntryState, int, int> $converterstate =
      const EnumIndexConverter<MirrorEntryState>(MirrorEntryState.values);
}

class MirrorEntry extends DataClass implements Insertable<MirrorEntry> {
  /// Server media id.
  final String mediaId;

  /// Path relative to the sync root, POSIX-separated, as produced by
  /// `synthesisePaths`. Unique: two media can never claim the same file.
  final String relativePath;
  final int sizeBytes;

  /// The server's `original_date`, i.e. what the file's mtime should become.
  final DateTime modifiedAt;

  /// Filled once a real file exists; null while the entry is index-only.
  final String? contentHash;

  /// Lifecycle of the local file. Phase 1 only ever writes [indexed].
  final MirrorEntryState state;
  const MirrorEntry({
    required this.mediaId,
    required this.relativePath,
    required this.sizeBytes,
    required this.modifiedAt,
    this.contentHash,
    required this.state,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['media_id'] = Variable<String>(mediaId);
    map['relative_path'] = Variable<String>(relativePath);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['modified_at'] = Variable<DateTime>(modifiedAt);
    if (!nullToAbsent || contentHash != null) {
      map['content_hash'] = Variable<String>(contentHash);
    }
    {
      map['state'] = Variable<int>(
        $MirrorEntriesTable.$converterstate.toSql(state),
      );
    }
    return map;
  }

  MirrorEntriesCompanion toCompanion(bool nullToAbsent) {
    return MirrorEntriesCompanion(
      mediaId: Value(mediaId),
      relativePath: Value(relativePath),
      sizeBytes: Value(sizeBytes),
      modifiedAt: Value(modifiedAt),
      contentHash: contentHash == null && nullToAbsent
          ? const Value.absent()
          : Value(contentHash),
      state: Value(state),
    );
  }

  factory MirrorEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MirrorEntry(
      mediaId: serializer.fromJson<String>(json['mediaId']),
      relativePath: serializer.fromJson<String>(json['relativePath']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      modifiedAt: serializer.fromJson<DateTime>(json['modifiedAt']),
      contentHash: serializer.fromJson<String?>(json['contentHash']),
      state: $MirrorEntriesTable.$converterstate.fromJson(
        serializer.fromJson<int>(json['state']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'mediaId': serializer.toJson<String>(mediaId),
      'relativePath': serializer.toJson<String>(relativePath),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'modifiedAt': serializer.toJson<DateTime>(modifiedAt),
      'contentHash': serializer.toJson<String?>(contentHash),
      'state': serializer.toJson<int>(
        $MirrorEntriesTable.$converterstate.toJson(state),
      ),
    };
  }

  MirrorEntry copyWith({
    String? mediaId,
    String? relativePath,
    int? sizeBytes,
    DateTime? modifiedAt,
    Value<String?> contentHash = const Value.absent(),
    MirrorEntryState? state,
  }) => MirrorEntry(
    mediaId: mediaId ?? this.mediaId,
    relativePath: relativePath ?? this.relativePath,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    modifiedAt: modifiedAt ?? this.modifiedAt,
    contentHash: contentHash.present ? contentHash.value : this.contentHash,
    state: state ?? this.state,
  );
  MirrorEntry copyWithCompanion(MirrorEntriesCompanion data) {
    return MirrorEntry(
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
      relativePath: data.relativePath.present
          ? data.relativePath.value
          : this.relativePath,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      modifiedAt: data.modifiedAt.present
          ? data.modifiedAt.value
          : this.modifiedAt,
      contentHash: data.contentHash.present
          ? data.contentHash.value
          : this.contentHash,
      state: data.state.present ? data.state.value : this.state,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MirrorEntry(')
          ..write('mediaId: $mediaId, ')
          ..write('relativePath: $relativePath, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('contentHash: $contentHash, ')
          ..write('state: $state')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    mediaId,
    relativePath,
    sizeBytes,
    modifiedAt,
    contentHash,
    state,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MirrorEntry &&
          other.mediaId == this.mediaId &&
          other.relativePath == this.relativePath &&
          other.sizeBytes == this.sizeBytes &&
          other.modifiedAt == this.modifiedAt &&
          other.contentHash == this.contentHash &&
          other.state == this.state);
}

class MirrorEntriesCompanion extends UpdateCompanion<MirrorEntry> {
  final Value<String> mediaId;
  final Value<String> relativePath;
  final Value<int> sizeBytes;
  final Value<DateTime> modifiedAt;
  final Value<String?> contentHash;
  final Value<MirrorEntryState> state;
  final Value<int> rowid;
  const MirrorEntriesCompanion({
    this.mediaId = const Value.absent(),
    this.relativePath = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.modifiedAt = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.state = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MirrorEntriesCompanion.insert({
    required String mediaId,
    required String relativePath,
    required int sizeBytes,
    required DateTime modifiedAt,
    this.contentHash = const Value.absent(),
    required MirrorEntryState state,
    this.rowid = const Value.absent(),
  }) : mediaId = Value(mediaId),
       relativePath = Value(relativePath),
       sizeBytes = Value(sizeBytes),
       modifiedAt = Value(modifiedAt),
       state = Value(state);
  static Insertable<MirrorEntry> custom({
    Expression<String>? mediaId,
    Expression<String>? relativePath,
    Expression<int>? sizeBytes,
    Expression<DateTime>? modifiedAt,
    Expression<String>? contentHash,
    Expression<int>? state,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (mediaId != null) 'media_id': mediaId,
      if (relativePath != null) 'relative_path': relativePath,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (modifiedAt != null) 'modified_at': modifiedAt,
      if (contentHash != null) 'content_hash': contentHash,
      if (state != null) 'state': state,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MirrorEntriesCompanion copyWith({
    Value<String>? mediaId,
    Value<String>? relativePath,
    Value<int>? sizeBytes,
    Value<DateTime>? modifiedAt,
    Value<String?>? contentHash,
    Value<MirrorEntryState>? state,
    Value<int>? rowid,
  }) {
    return MirrorEntriesCompanion(
      mediaId: mediaId ?? this.mediaId,
      relativePath: relativePath ?? this.relativePath,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      contentHash: contentHash ?? this.contentHash,
      state: state ?? this.state,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (mediaId.present) {
      map['media_id'] = Variable<String>(mediaId.value);
    }
    if (relativePath.present) {
      map['relative_path'] = Variable<String>(relativePath.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (modifiedAt.present) {
      map['modified_at'] = Variable<DateTime>(modifiedAt.value);
    }
    if (contentHash.present) {
      map['content_hash'] = Variable<String>(contentHash.value);
    }
    if (state.present) {
      map['state'] = Variable<int>(
        $MirrorEntriesTable.$converterstate.toSql(state.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MirrorEntriesCompanion(')
          ..write('mediaId: $mediaId, ')
          ..write('relativePath: $relativePath, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('contentHash: $contentHash, ')
          ..write('state: $state, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$MirrorDatabase extends GeneratedDatabase {
  _$MirrorDatabase(QueryExecutor e) : super(e);
  $MirrorDatabaseManager get managers => $MirrorDatabaseManager(this);
  late final $MirrorEntriesTable mirrorEntries = $MirrorEntriesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [mirrorEntries];
}

typedef $$MirrorEntriesTableCreateCompanionBuilder =
    MirrorEntriesCompanion Function({
      required String mediaId,
      required String relativePath,
      required int sizeBytes,
      required DateTime modifiedAt,
      Value<String?> contentHash,
      required MirrorEntryState state,
      Value<int> rowid,
    });
typedef $$MirrorEntriesTableUpdateCompanionBuilder =
    MirrorEntriesCompanion Function({
      Value<String> mediaId,
      Value<String> relativePath,
      Value<int> sizeBytes,
      Value<DateTime> modifiedAt,
      Value<String?> contentHash,
      Value<MirrorEntryState> state,
      Value<int> rowid,
    });

class $$MirrorEntriesTableFilterComposer
    extends Composer<_$MirrorDatabase, $MirrorEntriesTable> {
  $$MirrorEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MirrorEntryState, MirrorEntryState, int>
  get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$MirrorEntriesTableOrderingComposer
    extends Composer<_$MirrorDatabase, $MirrorEntriesTable> {
  $$MirrorEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MirrorEntriesTableAnnotationComposer
    extends Composer<_$MirrorDatabase, $MirrorEntriesTable> {
  $$MirrorEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get mediaId =>
      $composableBuilder(column: $table.mediaId, builder: (column) => column);

  GeneratedColumn<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<MirrorEntryState, int> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);
}

class $$MirrorEntriesTableTableManager
    extends
        RootTableManager<
          _$MirrorDatabase,
          $MirrorEntriesTable,
          MirrorEntry,
          $$MirrorEntriesTableFilterComposer,
          $$MirrorEntriesTableOrderingComposer,
          $$MirrorEntriesTableAnnotationComposer,
          $$MirrorEntriesTableCreateCompanionBuilder,
          $$MirrorEntriesTableUpdateCompanionBuilder,
          (
            MirrorEntry,
            BaseReferences<_$MirrorDatabase, $MirrorEntriesTable, MirrorEntry>,
          ),
          MirrorEntry,
          PrefetchHooks Function()
        > {
  $$MirrorEntriesTableTableManager(
    _$MirrorDatabase db,
    $MirrorEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MirrorEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MirrorEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MirrorEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> mediaId = const Value.absent(),
                Value<String> relativePath = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<DateTime> modifiedAt = const Value.absent(),
                Value<String?> contentHash = const Value.absent(),
                Value<MirrorEntryState> state = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MirrorEntriesCompanion(
                mediaId: mediaId,
                relativePath: relativePath,
                sizeBytes: sizeBytes,
                modifiedAt: modifiedAt,
                contentHash: contentHash,
                state: state,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String mediaId,
                required String relativePath,
                required int sizeBytes,
                required DateTime modifiedAt,
                Value<String?> contentHash = const Value.absent(),
                required MirrorEntryState state,
                Value<int> rowid = const Value.absent(),
              }) => MirrorEntriesCompanion.insert(
                mediaId: mediaId,
                relativePath: relativePath,
                sizeBytes: sizeBytes,
                modifiedAt: modifiedAt,
                contentHash: contentHash,
                state: state,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MirrorEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$MirrorDatabase,
      $MirrorEntriesTable,
      MirrorEntry,
      $$MirrorEntriesTableFilterComposer,
      $$MirrorEntriesTableOrderingComposer,
      $$MirrorEntriesTableAnnotationComposer,
      $$MirrorEntriesTableCreateCompanionBuilder,
      $$MirrorEntriesTableUpdateCompanionBuilder,
      (
        MirrorEntry,
        BaseReferences<_$MirrorDatabase, $MirrorEntriesTable, MirrorEntry>,
      ),
      MirrorEntry,
      PrefetchHooks Function()
    >;

class $MirrorDatabaseManager {
  final _$MirrorDatabase _db;
  $MirrorDatabaseManager(this._db);
  $$MirrorEntriesTableTableManager get mirrorEntries =>
      $$MirrorEntriesTableTableManager(_db, _db.mirrorEntries);
}
