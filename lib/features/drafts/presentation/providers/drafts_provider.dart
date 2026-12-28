// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_mode.dart';
import '../../../../core/database/local_database.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/models/draft.dart';
import '../../data/repositories/drafts_repository.dart';
import '../../data/repositories/local_drafts_repository.dart';
import '../../data/repositories/mock_drafts_repository.dart';

/// The drafts of whoever is signed in. A new account gets a new repository.
final draftsRepositoryProvider = Provider<DraftsRepository>((ref) {
  final userId = ref.watch(authProvider) ?? '';
  if (useMockData) return MockDraftsRepository();
  return LocalDraftsRepository(ref.watch(localDatabaseProvider), userId);
});

/// Your drafts, the last changed first.
final draftsProvider = AsyncNotifierProvider<DraftsNotifier, List<Draft>>(
  DraftsNotifier.new,
  // No automatic retries: the screen shows an error with a retry button.
  retry: (count, error) => null,
);

/// Loads, saves and deletes drafts, and keeps the list up to date.
class DraftsNotifier extends AsyncNotifier<List<Draft>> {
  /// Reads the drafts from this device.
  @override
  Future<List<Draft>> build() =>
      ref.watch(draftsRepositoryProvider).getDrafts();

  /// Adds or replaces a draft and returns its id.
  Future<int> save(Draft draft) async {
    final repository = ref.read(draftsRepositoryProvider);
    final id = await repository.saveDraft(draft);
    state = AsyncData(await repository.getDrafts());
    return id;
  }

  /// Deletes a draft.
  Future<void> delete(int id) async {
    final repository = ref.read(draftsRepositoryProvider);
    await repository.deleteDraft(id);
    state = AsyncData(await repository.getDrafts());
  }
}
