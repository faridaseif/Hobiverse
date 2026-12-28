// Owner: M2.
import '../models/draft.dart';

/// CONTRACT for the signed-in user's drafts on this device. An implementation
/// belongs to one user and never shows the drafts of another.
abstract class DraftsRepository {
  /// All drafts, the last changed first, without their photos.
  Future<List<Draft>> getDrafts();

  /// One draft with its photos ready to show, or null when it is gone.
  Future<Draft?> getDraft(int id);

  /// Adds the draft, or replaces the one with the same id. Returns its id.
  Future<int> saveDraft(Draft draft);

  /// Deletes the draft and its photos.
  Future<void> deleteDraft(int id);
}
