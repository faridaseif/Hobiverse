// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../onboarding/presentation/providers/my_hobbies_provider.dart';
import '../../data/models/community.dart';
import 'community_repository_providers.dart';
import 'community_session_provider.dart';

/// The communities list, filtered by the search text.
final communitiesProvider =
    AsyncNotifierProvider<CommunitiesNotifier, List<Community>>(
        CommunitiesNotifier.new);

/// Loads the communities and joins or leaves them.
class CommunitiesNotifier extends AsyncNotifier<List<Community>> {
  String _searchText = '';

  /// The text the list is filtered by.
  String get searchText => _searchText;

  /// Loads the list again when the signed-in user changes.
  @override
  Future<List<Community>> build() async {
    ref.watch(communityCurrentUserProvider);
    final repository = ref.watch(communityRepositoryProvider);
    // Picking hobbies in onboarding also joins their communities.
    final hobbies = ref.watch(myHobbiesProvider.future);
    try {
      await hobbies;
    } catch (_) {
      // The repository below reports the problem.
    }
    return repository.getCommunities(searchText: _searchText);
  }

  /// Shows only communities whose name contains [text].
  Future<void> search(String text) async {
    _searchText = text;
    ref.invalidateSelf();
    await future;
  }

  /// Joins the community, or leaves it if already joined.
  /// Errors are rethrown so the screen can show a SnackBar.
  Future<void> toggleJoin(Community community) async {
    final repository = ref.read(communityRepositoryProvider);
    if (community.isJoined) {
      await repository.leaveCommunity(community.hobbyId);
    } else {
      await repository.joinCommunity(community.hobbyId);
    }
    ref.invalidate(myHobbiesProvider); // the feed shows your communities
    ref.invalidateSelf();
    await future;
  }
}
