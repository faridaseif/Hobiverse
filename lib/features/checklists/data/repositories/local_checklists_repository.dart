// Owner: M3.
import 'package:sqflite/sqflite.dart';

import '../../../../core/database/local_database.dart';
import '../models/checklist.dart';
import '../models/checklist_item.dart';
import 'checklists_repository.dart';

/// Keeps the checklists of [userId] in the SQLite database on this device.
/// Every query names the user, so accounts sharing a phone stay apart.
class LocalChecklistsRepository implements ChecklistsRepository {
  /// Creates the repository for one user.
  LocalChecklistsRepository(this._database, this.userId);

  final LocalDatabase _database;
  final String userId;

  @override
  Future<List<Checklist>> getChecklists() async {
    final db = await _database.open();
    final lists = await db.query(
      'checklists',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'updated_at DESC, id DESC',
    );
    final rows = await db.rawQuery(
      'SELECT i.* FROM checklist_items i '
      'JOIN checklists c ON c.id = i.checklist_id '
      'WHERE c.user_id = ? ORDER BY i.id',
      [userId],
    );
    final items = <int, List<ChecklistItem>>{};
    for (final row in rows) {
      final id = row['checklist_id'] as int;
      items.putIfAbsent(id, () => []).add(ChecklistItem.fromMap(row));
    }
    return [
      for (final row in lists)
        Checklist.fromMap(row, items: items[row['id']] ?? const []),
    ];
  }

  @override
  Future<int> createChecklist(Checklist checklist) async {
    final db = await _database.open();
    // All or nothing: never a list with only some of its items.
    return db.transaction((txn) async {
      final id = await txn.insert(
        'checklists',
        {...checklist.toMap(), 'user_id': userId},
      );
      for (final item in checklist.items) {
        await txn.insert(
          'checklist_items',
          {...item.toMap(), 'checklist_id': id},
        );
      }
      return id;
    });
  }

  @override
  Future<void> renameChecklist(int id, String title) async {
    final db = await _database.open();
    await _touch(db, id, {'title': title});
  }

  @override
  Future<void> deleteChecklist(int id) async {
    final db = await _database.open();
    // The items go too, because their table says ON DELETE CASCADE.
    await db.delete(
      'checklists',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }

  @override
  Future<void> saveItem(int checklistId, ChecklistItem item) async {
    final db = await _database.open();
    await db.transaction((txn) async {
      if (!await _touch(txn, checklistId)) return; // not this user's list
      if (item.id == null) {
        await txn.insert(
          'checklist_items',
          {...item.toMap(), 'checklist_id': checklistId},
        );
      } else {
        await txn.update(
          'checklist_items',
          item.toMap(),
          where: 'id = ? AND checklist_id = ?',
          whereArgs: [item.id, checklistId],
        );
      }
    });
  }

  @override
  Future<void> deleteItem(int checklistId, int itemId) async {
    final db = await _database.open();
    await db.transaction((txn) async {
      if (!await _touch(txn, checklistId)) return;
      await txn.delete(
        'checklist_items',
        where: 'id = ? AND checklist_id = ?',
        whereArgs: [itemId, checklistId],
      );
    });
  }

  // Marks a list as changed now, with other new [values] if given. False when
  // this user has no such list.
  Future<bool> _touch(
    DatabaseExecutor db,
    int id, [
    Map<String, dynamic> values = const {},
  ]) async {
    final changed = await db.update(
      'checklists',
      {...values, 'updated_at': DateTime.now().toUtc().toIso8601String()},
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
    return changed == 1;
  }
}
