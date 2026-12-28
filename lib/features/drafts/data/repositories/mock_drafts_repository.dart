// Owner: M2.
import '../models/draft.dart';
import 'drafts_repository.dart';

/// Keeps the drafts in memory, for the tests.
class MockDraftsRepository implements DraftsRepository {
  final Map<int, Draft> _drafts = {};
  int _nextId = 1;

  @override
  Future<List<Draft>> getDrafts() async {
    final drafts = _drafts.values.toList();
    drafts.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return drafts;
  }

  @override
  Future<Draft?> getDraft(int id) async => _drafts[id];

  @override
  Future<int> saveDraft(Draft draft) async {
    final id = _drafts.containsKey(draft.id) ? draft.id! : _nextId++;
    _drafts[id] = Draft(
      id: id,
      kind: draft.kind,
      title: draft.title,
      data: draft.data,
      photos: draft.photos,
      updatedAt: draft.updatedAt,
    );
    return id;
  }

  @override
  Future<void> deleteDraft(int id) async => _drafts.remove(id);
}
