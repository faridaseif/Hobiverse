// Owner: M2.
import 'dart:typed_data';

import 'package:sqflite/sqflite.dart';

import '../../../../core/database/local_database.dart';
import '../models/draft.dart';
import 'draft_photo_files.dart';
import 'drafts_repository.dart';

/// Keeps the drafts of [userId] in the SQLite database on this device.
/// Values are always passed as arguments, never put into the SQL text.
class LocalDraftsRepository implements DraftsRepository {
  /// Creates the repository for one user.
  LocalDraftsRepository(this._database, this.userId, {DraftPhotoFiles? files})
      : _files = files ?? DraftPhotoFiles();

  final LocalDatabase _database;
  final String userId;
  final DraftPhotoFiles _files;

  // Android can't read more than about 2 MB at once, so photos come in parts.
  static const _part = 500 * 1024;

  @override
  Future<List<Draft>> getDrafts() async {
    final db = await _database.open();
    final rows = await db.query(
      'drafts',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'updated_at DESC, id DESC',
    );
    return [for (final row in rows) Draft.fromMap(row)];
  }

  @override
  Future<Draft?> getDraft(int id) async {
    final db = await _database.open();
    final rows = await db.query(
      'drafts',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
    if (rows.isEmpty) return null;
    final positions = await db.query(
      'draft_photos',
      columns: ['position'],
      where: 'draft_id = ?',
      whereArgs: [id],
      orderBy: 'position',
    );
    final photos = <String>[];
    for (final row in positions) {
      final position = row['position'] as int;
      final bytes = await _readPhoto(db, id, position);
      photos.add(await _files.restore(bytes, '$id-$position'));
    }
    return Draft.fromMap(rows.first, photos: photos);
  }

  // Reads one photo part by part.
  Future<Uint8List> _readPhoto(Database db, int id, int position) async {
    final bytes = BytesBuilder();
    while (true) {
      final rows = await db.rawQuery(
        'SELECT substr(bytes, ?, ?) AS part FROM draft_photos '
        'WHERE draft_id = ? AND position = ?',
        [bytes.length + 1, _part, id, position],
      );
      final part = rows.isEmpty ? null : rows.first['part'] as Uint8List?;
      if (part == null || part.isEmpty) return bytes.toBytes();
      bytes.add(part);
      if (part.length < _part) return bytes.toBytes();
    }
  }

  @override
  Future<int> saveDraft(Draft draft) async {
    // Read before the transaction, which should stay short.
    final photos = <Uint8List>[];
    for (final path in draft.photos) {
      photos.add(await _files.read(path));
    }
    final row = {...draft.toMap(), 'user_id': userId};
    final db = await _database.open();
    // All or nothing: never the new text with only some of the photos.
    return db.transaction((txn) async {
      var id = draft.id;
      final changed = id == null
          ? 0
          : await txn.update(
              'drafts',
              row,
              where: 'id = ? AND user_id = ?',
              whereArgs: [id, userId],
            );
      if (changed == 0) {
        id = await txn.insert('drafts', row);
      } else {
        await txn.delete(
          'draft_photos',
          where: 'draft_id = ?',
          whereArgs: [id],
        );
      }
      for (var i = 0; i < photos.length; i++) {
        await txn.insert('draft_photos', {
          'draft_id': id,
          'position': i,
          'bytes': photos[i],
        });
      }
      return id!;
    });
  }

  @override
  Future<void> deleteDraft(int id) async {
    final db = await _database.open();
    // The photos go too, because their table says ON DELETE CASCADE.
    await db.delete(
      'drafts',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }
}
