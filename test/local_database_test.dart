import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hobiverse/core/database/local_database.dart';
import 'package:hobiverse/core/database/local_schema.dart';
import 'package:hobiverse/features/checklists/data/models/checklist.dart';
import 'package:hobiverse/features/checklists/data/models/checklist_item.dart';
import 'package:hobiverse/features/checklists/data/repositories/local_checklists_repository.dart';
import 'package:hobiverse/features/drafts/data/models/draft.dart';
import 'package:hobiverse/features/drafts/data/repositories/draft_photo_files.dart';
import 'package:hobiverse/features/drafts/data/repositories/local_drafts_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Photos without files: a path stands for these bytes.
class FakePhotoFiles extends DraftPhotoFiles {
  final Map<String, Uint8List> photos = {};

  @override
  Future<Uint8List> read(String path) async => photos[path]!;

  @override
  Future<String> restore(Uint8List bytes, String name) async {
    photos[name] = bytes;
    return name;
  }
}

/// These tests use the real SQL on a real SQLite file.
void main() {
  late Directory folder;
  late String path;
  late LocalDatabase database;
  final files = FakePhotoFiles();

  LocalDatabase openAgain() =>
      LocalDatabase(factory: databaseFactoryFfiNoIsolate, path: path);

  Draft post(String title, {int? id, List<String> photos = const []}) => Draft(
        id: id,
        kind: DraftKind.post,
        title: title,
        data: {'title': title, 'body': 'نص عربي'},
        photos: photos,
        updatedAt: DateTime.now(),
      );

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('hobiverse_db');
    path = '${folder.path}/test.db';
    database = openAgain();
  });

  tearDown(() async {
    await database.close();
    await folder.delete(recursive: true);
  });

  test('drafts: create, read, change, delete, and survive a restart', () async {
    var drafts = LocalDraftsRepository(database, 'salma', files: files);
    final id = await drafts.saveDraft(post('First'));
    expect((await drafts.getDraft(id))!.data['body'], 'نص عربي');

    expect(await drafts.saveDraft(post('Second', id: id)), id);
    await database.close();
    database = openAgain();
    drafts = LocalDraftsRepository(database, 'salma', files: files);
    expect([for (final d in await drafts.getDrafts()) d.title], ['Second']);

    await drafts.deleteDraft(id);
    expect(await drafts.getDrafts(), isEmpty);
    expect(await drafts.getDraft(id), isNull);
  });

  test('draft photos keep their order and size, and go with the draft',
      () async {
    files.photos['big'] =
        Uint8List.fromList(List.generate(1300 * 1024, (i) => i % 251));
    files.photos['small'] = Uint8List.fromList([1, 2, 3]);
    // Exactly one part, where reading in parts could go wrong.
    files.photos['exact'] = Uint8List(500 * 1024);
    final drafts = LocalDraftsRepository(database, 'salma', files: files);
    final id = await drafts
        .saveDraft(post('Photos', photos: ['big', 'small', 'exact']));
    final photos = (await drafts.getDraft(id))!.photos;
    expect(files.photos[photos[0]], files.photos['big']);
    expect(files.photos[photos[1]], files.photos['small']);
    expect(files.photos[photos[2]], files.photos['exact']);

    await drafts.saveDraft(post('Photos', id: id, photos: ['small']));
    expect((await drafts.getDraft(id))!.photos, hasLength(1));
    await drafts.deleteDraft(id);
    expect(await (await database.open()).query('draft_photos'), isEmpty);
  });

  test('nobody sees or changes the drafts and lists of another account',
      () async {
    final salma = LocalDraftsRepository(database, 'salma', files: files);
    final omar = LocalDraftsRepository(database, 'omar', files: files);
    final id = await salma.saveDraft(post('Private'));
    expect(await omar.getDrafts(), isEmpty);
    expect(await omar.getDraft(id), isNull);
    await omar.deleteDraft(id);
    expect(await omar.saveDraft(post('Mine', id: id)), isNot(id));
    expect((await salma.getDraft(id))!.title, 'Private');

    final hers = LocalChecklistsRepository(database, 'salma');
    final his = LocalChecklistsRepository(database, 'omar');
    final list = await hers.createChecklist(Checklist(
      title: 'Paint',
      updatedAt: DateTime.now(),
      items: [ChecklistItem(name: 'Brush')],
    ));
    final item = (await hers.getChecklists()).single.items.single;
    await his.renameChecklist(list, 'Stolen');
    await his.saveItem(list, ChecklistItem(name: 'Extra'));
    await his.saveItem(list, item.withDone(true));
    await his.deleteItem(list, item.id!);
    await his.deleteChecklist(list);
    expect(await his.getChecklists(), isEmpty);
    final after = (await hers.getChecklists()).single;
    expect(after.title, 'Paint');
    expect(after.items.single.done, isFalse);
  });

  test('checklists: every change is stored', () async {
    final lists = LocalChecklistsRepository(database, 'salma');
    final id = await lists.createChecklist(Checklist(
      title: 'Kit',
      hobbyId: 'art',
      updatedAt: DateTime.now(),
      items: [
        ChecklistItem(name: 'Brush', estPrice: 50, listingId: 'listing-1'),
        ChecklistItem(name: 'Easel', estPrice: 300, essential: false),
      ],
    ));
    await lists.renameChecklist(id, "Robert'); DROP TABLE checklists;--");
    await lists.saveItem(id, ChecklistItem(name: 'Paper'));
    var list = (await lists.getChecklists()).single;
    expect(list.title, startsWith("Robert')"));
    expect([for (final i in list.items) i.name], ['Brush', 'Easel', 'Paper']);
    expect(list.items[0].listingId, 'listing-1');
    expect(list.items[1].essential, isFalse);
    expect(list.costLeft, 350);

    await lists.saveItem(id, list.items[0].withDone(true));
    await lists.deleteItem(id, list.items[1].id!);
    list = (await lists.getChecklists()).single;
    expect(list.doneCount, 1);
    expect(list.items, hasLength(2));

    await lists.deleteChecklist(id);
    expect(await (await database.open()).query('checklist_items'), isEmpty);
  });

  test('a failed change is undone completely', () async {
    final db = await database.open();
    await db.execute('CREATE TRIGGER refuse BEFORE INSERT ON checklist_items '
        "WHEN new.name = 'bad' BEGIN SELECT RAISE(ABORT, 'refused'); END");
    final lists = LocalChecklistsRepository(database, 'salma');
    await expectLater(
      lists.createChecklist(Checklist(
        title: 'Half',
        updatedAt: DateTime.now(),
        items: [ChecklistItem(name: 'good'), ChecklistItem(name: 'bad')],
      )),
      throwsA(isA<DatabaseException>()),
    );
    expect(await db.query('checklists'), isEmpty);
    expect(await db.query('checklist_items'), isEmpty);
  });

  test('an older database gets the new tables and keeps its drafts', () async {
    final old = await databaseFactoryFfiNoIsolate.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) => upgradeLocalSchema(db, 0, 1),
      ),
    );
    await old.insert('drafts', {...post('Old').toMap(), 'user_id': 'salma'});
    await old.close();

    final db = await database.open();
    expect(await db.getVersion(), localSchemaVersion);
    final drafts = LocalDraftsRepository(database, 'salma', files: files);
    expect((await drafts.getDrafts()).single.title, 'Old');
    final lists = LocalChecklistsRepository(database, 'salma');
    expect(await lists.getChecklists(), isEmpty);
  });
}
