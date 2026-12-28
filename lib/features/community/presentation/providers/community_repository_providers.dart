// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_mode.dart';
import '../../../../core/supabase/supabase_provider.dart';
import '../../../onboarding/presentation/providers/my_hobbies_provider.dart';
import '../../data/repositories/community_repository.dart';
import '../../data/repositories/follows_repository.dart';
import '../../data/repositories/mock_community_repository.dart';
import '../../data/repositories/mock_community_store.dart';
import '../../data/repositories/mock_follows_repository.dart';
import '../../data/repositories/mock_posts_repository.dart';
import '../../data/repositories/mock_reports_repository.dart';
import '../../data/repositories/posts_repository.dart';
import '../../data/repositories/reports_repository.dart';
import '../../data/repositories/supabase_community_repository.dart';
import '../../data/repositories/supabase_follows_repository.dart';
import '../../data/repositories/supabase_posts_repository.dart';
import '../../data/repositories/supabase_reports_repository.dart';
import 'community_session_provider.dart';

/// Follows M4's one switch for the whole app.
bool get useMockCommunity => useMockData;

/// DEV ONLY: the fake data, created once so changes survive navigation
/// and switching test users.
final mockCommunityStoreProvider =
    Provider<MockCommunityStore>((ref) => MockCommunityStore());

/// Communities and membership.
final communityRepositoryProvider = Provider<CommunityRepository>((ref) {
  if (useMockCommunity) {
    return MockCommunityRepository(
      ref.watch(mockCommunityStoreProvider),
      ref.watch(userHobbiesRepositoryProvider),
      () => ref.read(communityCurrentUserProvider),
    );
  }
  return SupabaseCommunityRepository(
    ref.watch(supabaseProvider),
    ref.watch(userHobbiesRepositoryProvider),
  );
});

/// Posts, comments, likes and best answers.
final postsRepositoryProvider = Provider<PostsRepository>((ref) {
  if (useMockCommunity) {
    return MockPostsRepository(
      ref.watch(mockCommunityStoreProvider),
      () => ref.read(communityCurrentUserProvider),
    );
  }
  return SupabasePostsRepository(ref.watch(supabaseProvider));
});

/// Following other hobbyists.
final followsRepositoryProvider = Provider<FollowsRepository>((ref) {
  if (useMockCommunity) {
    return MockFollowsRepository(
      ref.watch(mockCommunityStoreProvider),
      () => ref.read(communityCurrentUserProvider),
    );
  }
  return SupabaseFollowsRepository(ref.watch(supabaseProvider));
});

/// Reporting posts, comments, events and members. Created once, so the
/// mock remembers what was already reported.
final reportsRepositoryProvider = Provider<ReportsRepository>((ref) {
  if (useMockCommunity) {
    return MockReportsRepository(() => ref.read(communityCurrentUserProvider));
  }
  return SupabaseReportsRepository(ref.watch(supabaseProvider));
});
