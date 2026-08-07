import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'mirror_database.g.dart';

/// One row per server media item: where its file *will* live on disk.
///
/// Deliberately a **desktop-only** database rather than a table added to the
/// shared `AppDatabase`. Keeping it separate means the mobile app gains neither
/// an unused table nor a schema migration, and the mirror schema can keep
/// changing through the placeholder work without forcing a migration onto a
/// shipped phone app.
class MirrorEntries extends Table {
  /// Server media id.
  TextColumn get mediaId => text()();

  /// Path relative to the sync root, POSIX-separated, as produced by
  /// `synthesisePaths`. Unique: two media can never claim the same file.
  TextColumn get relativePath => text().unique()();

  IntColumn get sizeBytes => integer()();

  /// The server's `original_date`, i.e. what the file's mtime should become.
  DateTimeColumn get modifiedAt => dateTime()();

  /// Filled once a real file exists; null while the entry is index-only.
  TextColumn get contentHash => text().nullable()();

  /// Lifecycle of the local file. Phase 1 only ever writes [indexed].
  IntColumn get state => intEnum<MirrorEntryState>()();

  @override
  Set<Column> get primaryKey => {mediaId};
}

/// How far a mirror entry has got towards being a real file on disk.
enum MirrorEntryState {
  /// Known to the index; nothing on disk. The only state phase 1 produces.
  indexed,

  /// A placeholder exists on disk but its content has not been fetched.
  placeholder,

  /// Content is present locally.
  hydrated,
}

@DriftDatabase(tables: [MirrorEntries])
class MirrorDatabase extends _$MirrorDatabase {
  MirrorDatabase() : super(_open());

  /// For tests: an in-memory or otherwise caller-provided executor.
  MirrorDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  /// Replace the whole index for a full enumeration pass.
  ///
  /// Upserts every entry and drops rows whose media is no longer present, in
  /// one transaction, so a crash mid-pass cannot leave a half-updated index.
  Future<void> replaceAll(List<MirrorEntriesCompanion> entries) async {
    await transaction(() async {
      await delete(mirrorEntries).go();
      await batch((b) => b.insertAll(mirrorEntries, entries));
    });
  }

  Future<int> countEntries() async {
    final query = selectOnly(mirrorEntries)..addColumns([mirrorEntries.mediaId.count()]);
    final row = await query.getSingle();
    return row.read(mirrorEntries.mediaId.count()) ?? 0;
  }

  Future<void> removeMedia(Iterable<String> mediaIds) async {
    if (mediaIds.isEmpty) return;
    await (delete(mirrorEntries)..where((t) => t.mediaId.isIn(mediaIds))).go();
  }

  static QueryExecutor _open() =>
      driftDatabase(name: 'gallerynet_mirror');
}
