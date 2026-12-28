// Owner: M3.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_mode.dart';
import '../../../../core/database/local_database.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/models/checklist.dart';
import '../../data/models/checklist_item.dart';
import '../../data/repositories/checklists_repository.dart';
import '../../data/repositories/local_checklists_repository.dart';
import '../../data/repositories/mock_checklists_repository.dart';

/// The checklists of whoever is signed in. A new account gets a new one.
final checklistsRepositoryProvider = Provider<ChecklistsRepository>((ref) {
  final userId = ref.watch(authProvider) ?? '';
  if (useMockData) return MockChecklistsRepository();
  return LocalChecklistsRepository(ref.watch(localDatabaseProvider), userId);
});

/// Your checklists with their items, the last changed first.
final checklistsProvider =
    AsyncNotifierProvider<ChecklistsNotifier, List<Checklist>>(
  ChecklistsNotifier.new,
  // No automatic retries: the screen shows an error with a retry button.
  retry: (count, error) => null,
);

/// Loads and changes the checklists, and keeps every screen up to date.
class ChecklistsNotifier extends AsyncNotifier<List<Checklist>> {
  /// Reads the lists from this device.
  @override
  Future<List<Checklist>> build() =>
      ref.watch(checklistsRepositoryProvider).getChecklists();

  ChecklistsRepository get _repository =>
      ref.read(checklistsRepositoryProvider);

  // Shows what is stored now.
  Future<void> _reload() async {
    state = AsyncData(await _repository.getChecklists());
  }

  /// Adds a list, with [items] if it comes from a starter kit. Returns its id.
  Future<int> create(
    String title, {
    String? hobbyId,
    List<ChecklistItem> items = const [],
  }) async {
    final id = await _repository.createChecklist(Checklist(
      title: title.trim(),
      hobbyId: hobbyId,
      updatedAt: DateTime.now(),
      items: items,
    ));
    await _reload();
    return id;
  }

  /// Gives a list a new title.
  Future<void> rename(int id, String title) async {
    await _repository.renameChecklist(id, title.trim());
    await _reload();
  }

  /// Deletes a list.
  Future<void> delete(int id) async {
    await _repository.deleteChecklist(id);
    await _reload();
  }

  /// Adds or changes an item.
  Future<void> saveItem(int checklistId, ChecklistItem item) async {
    await _repository.saveItem(checklistId, item);
    await _reload();
  }

  /// Deletes an item.
  Future<void> deleteItem(int checklistId, int itemId) async {
    await _repository.deleteItem(checklistId, itemId);
    await _reload();
  }
}
