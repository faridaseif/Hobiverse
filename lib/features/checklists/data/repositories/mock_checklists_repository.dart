// Owner: M3.
import '../models/checklist.dart';
import '../models/checklist_item.dart';
import 'checklists_repository.dart';

/// Keeps the checklists in memory, for the tests.
class MockChecklistsRepository implements ChecklistsRepository {
  final Map<int, Checklist> _lists = {};
  int _nextId = 1;

  // Replaces the title or the items of a list.
  void _update(int id, {String? title, List<ChecklistItem>? items}) {
    final old = _lists[id];
    if (old == null) return;
    _lists[id] = Checklist(
      id: id,
      title: title ?? old.title,
      hobbyId: old.hobbyId,
      updatedAt: DateTime.now(),
      items: items ?? old.items,
    );
  }

  // The same item with a new id.
  ChecklistItem _numbered(ChecklistItem item) =>
      ChecklistItem.fromMap({...item.toMap(), 'id': _nextId++});

  @override
  Future<List<Checklist>> getChecklists() async {
    final lists = _lists.values.toList();
    lists.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return lists;
  }

  @override
  Future<int> createChecklist(Checklist checklist) async {
    final id = _nextId++;
    _lists[id] = Checklist(
      id: id,
      title: checklist.title,
      hobbyId: checklist.hobbyId,
      updatedAt: checklist.updatedAt,
      items: [for (final item in checklist.items) _numbered(item)],
    );
    return id;
  }

  @override
  Future<void> renameChecklist(int id, String title) async =>
      _update(id, title: title);

  @override
  Future<void> deleteChecklist(int id) async => _lists.remove(id);

  @override
  Future<void> saveItem(int checklistId, ChecklistItem item) async {
    final items = _lists[checklistId]?.items ?? [];
    if (item.id == null) {
      return _update(checklistId, items: [...items, _numbered(item)]);
    }
    _update(checklistId, items: [
      for (final old in items) old.id == item.id ? item : old,
    ]);
  }

  @override
  Future<void> deleteItem(int checklistId, int itemId) async {
    final items = _lists[checklistId]?.items ?? [];
    _update(checklistId, items: [
      for (final item in items)
        if (item.id != itemId) item,
    ]);
  }
}
