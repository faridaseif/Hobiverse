import 'package:sqflite/sqflite.dart';

/// Raise this by one, and add a list to [_changes], to change the tables.
const localSchemaVersion = 2;

/// The statements that lead to each version. Never edit an old list: phones
/// that already ran it will not run it again.
const _changes = <int, List<String>>{
  // Version 1: unfinished posts, events and listings.
  1: [
    '''
    CREATE TABLE drafts (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id TEXT NOT NULL,
      kind TEXT NOT NULL CHECK (kind IN ('post', 'event', 'listing')),
      title TEXT NOT NULL,
      data TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )''',
    'CREATE INDEX drafts_of_user ON drafts (user_id, updated_at)',
    '''
    CREATE TABLE draft_photos (
      draft_id INTEGER NOT NULL REFERENCES drafts (id) ON DELETE CASCADE,
      position INTEGER NOT NULL,
      bytes BLOB NOT NULL,
      PRIMARY KEY (draft_id, position)
    )''',
  ],
  // Version 2: lists of materials and tools.
  2: [
    '''
    CREATE TABLE checklists (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id TEXT NOT NULL,
      title TEXT NOT NULL,
      hobby_id TEXT,
      updated_at TEXT NOT NULL
    )''',
    'CREATE INDEX checklists_of_user ON checklists (user_id, updated_at)',
    '''
    CREATE TABLE checklist_items (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      checklist_id INTEGER NOT NULL
        REFERENCES checklists (id) ON DELETE CASCADE,
      name TEXT NOT NULL,
      est_price REAL,
      essential INTEGER NOT NULL DEFAULT 1,
      done INTEGER NOT NULL DEFAULT 0,
      listing_id TEXT
    )''',
    'CREATE INDEX items_of_checklist ON checklist_items (checklist_id)',
  ],
};

/// Runs every change after version [from], up to version [to], in order.
/// sqflite does this in one transaction, so a failure changes nothing.
Future<void> upgradeLocalSchema(Database db, int from, int to) async {
  for (var version = from + 1; version <= to; version++) {
    for (final statement in _changes[version]!) {
      await db.execute(statement);
    }
  }
}
