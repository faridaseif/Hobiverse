import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import 'database_factory_native.dart'
    if (dart.library.js_interop) 'database_factory_web.dart';
import 'local_schema.dart';

/// The database on this device. Tests replace it with one in memory.
final localDatabaseProvider =
    Provider<LocalDatabase>((ref) => LocalDatabase.instance);

/// The private SQLite database on this device, for drafts and checklists.
/// Everything other people can see stays in Supabase.
class LocalDatabase {
  /// Creates a database. Tests choose their own [factory] and [path].
  LocalDatabase({DatabaseFactory? factory, this.path = 'hobiverse.db'})
      : _factory = factory ?? localDatabaseFactory();

  /// The one used by the app. It outlives a change of account.
  static final instance = LocalDatabase();

  final String path;
  final DatabaseFactory _factory;
  Future<Database>? _opening;

  /// Opens the file the first time, then gives the same connection. After a
  /// failure the next call tries again.
  Future<Database> open() async {
    final opening = _opening ??= _open();
    try {
      return await opening;
    } catch (_) {
      _opening = null;
      rethrow;
    }
  }

  // Creates the tables, or brings an older file up to date.
  Future<Database> _open() {
    return _factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: localSchemaVersion,
        // SQLite ignores "references" unless this is on.
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, version) => upgradeLocalSchema(db, 0, version),
        onUpgrade: upgradeLocalSchema,
      ),
    );
  }

  /// Closes the file (used by the tests).
  Future<void> close() async {
    final opening = _opening;
    _opening = null;
    if (opening != null) await (await opening).close();
  }
}
