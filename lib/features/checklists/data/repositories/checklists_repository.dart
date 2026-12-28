// Owner: M3.
import '../models/checklist.dart';
import '../models/checklist_item.dart';

/// CONTRACT for the signed-in user's checklists on this device. An
/// implementation belongs to one user and never touches another's lists.
abstract class ChecklistsRepository {
  /// All lists with their items, the last changed first.
  Future<List<Checklist>> getChecklists();

  /// Adds a list together with its items. Returns its id.
  Future<int> createChecklist(Checklist checklist);

  /// Gives a list a new title.
  Future<void> renameChecklist(int id, String title);

  /// Deletes a list and its items.
  Future<void> deleteChecklist(int id);

  /// Adds an item, or changes it when it already has an id.
  Future<void> saveItem(int checklistId, ChecklistItem item);

  /// Deletes one item.
  Future<void> deleteItem(int checklistId, int itemId);
}
