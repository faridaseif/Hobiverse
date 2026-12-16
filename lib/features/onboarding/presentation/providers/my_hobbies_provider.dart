// Owner: M3.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/supabase/supabase_provider.dart';
import '../../../marketplace/presentation/providers/current_user_provider.dart';
import '../../../marketplace/presentation/providers/marketplace_repository_provider.dart';
import '../../data/repositories/mock_user_hobbies_repository.dart';
import '../../data/repositories/supabase_user_hobbies_repository.dart';
import '../../data/repositories/user_hobbies_repository.dart';

/// The user's hobbies repository: the mock one while the app uses mock data.
final userHobbiesRepositoryProvider = Provider<UserHobbiesRepository>((ref) {
  if (useMockMarketplace) {
    // read, not watch: switching users must keep everyone's choices.
    return MockUserHobbiesRepository(
      currentUser: () => ref.read(currentUserIdProvider),
    );
  }
  return SupabaseUserHobbiesRepository(ref.watch(supabaseProvider));
});

/// The ids of the hobbies the signed-in user picked.
final myHobbiesProvider =
    AsyncNotifierProvider<MyHobbiesNotifier, List<String>>(
  MyHobbiesNotifier.new,
  retry: (count, error) => null,
);

/// Loads and saves the signed-in user's hobbies.
class MyHobbiesNotifier extends AsyncNotifier<List<String>> {
  /// Loads the hobbies again whenever the user changes.
  @override
  Future<List<String>> build() {
    ref.watch(currentUserIdProvider);
    return ref.watch(userHobbiesRepositoryProvider).getMyHobbyIds();
  }

  /// Saves the new choices. Throws if saving fails, so the screen can say so.
  Future<void> save(List<String> hobbyIds) async {
    await ref.read(userHobbiesRepositoryProvider).saveMyHobbies(hobbyIds);
    state = AsyncData([...hobbyIds]);
  }
}
