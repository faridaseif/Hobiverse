// Owner: M3.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/supabase/supabase_provider.dart';
import '../../../marketplace/presentation/providers/current_user_provider.dart';
import '../../../marketplace/presentation/providers/marketplace_repository_provider.dart';
import '../../data/models/hobby.dart';
import '../../data/models/hobby_guide.dart';
import '../../data/repositories/hobbies_repository.dart';
import '../../data/repositories/listings_starter_kit_repository.dart';
import '../../data/repositories/mock_hobbies_repository.dart';
import '../../data/repositories/starter_kit_repository.dart';
import '../../data/repositories/supabase_hobbies_repository.dart';

/// The hobbies and guides: the mock ones while the app uses mock data.
final hobbiesRepositoryProvider = Provider<HobbiesRepository>((ref) {
  if (useMockMarketplace) return MockHobbiesRepository();
  return SupabaseHobbiesRepository(ref.watch(supabaseProvider));
});

/// Builds starter kits from the guides and M1's listings contract.
final starterKitRepositoryProvider = Provider<StarterKitRepository>((ref) {
  return ListingsStarterKitRepository(
    hobbies: ref.watch(hobbiesRepositoryProvider),
    listings: ref.watch(listingsRepositoryProvider),
    currentUserId: () => ref.read(currentUserIdProvider),
  );
});

/// Every hobby.
final hobbiesProvider = AsyncNotifierProvider<HobbiesNotifier, List<Hobby>>(
  HobbiesNotifier.new,
  retry: (count, error) => null,
);

/// Loads the hobbies once.
class HobbiesNotifier extends AsyncNotifier<List<Hobby>> {
  /// Loads the hobbies.
  @override
  Future<List<Hobby>> build() {
    return ref.watch(hobbiesRepositoryProvider).getHobbies();
  }
}

/// The beginner guide of every hobby.
final guidesProvider = AsyncNotifierProvider<GuidesNotifier, List<HobbyGuide>>(
  GuidesNotifier.new,
  retry: (count, error) => null,
);

/// Loads the guides once.
class GuidesNotifier extends AsyncNotifier<List<HobbyGuide>> {
  /// Loads the guides.
  @override
  Future<List<HobbyGuide>> build() {
    return ref.watch(hobbiesRepositoryProvider).getGuides();
  }
}

/// The guide of one hobby (null if it has none).
final hobbyGuideProvider = AsyncNotifierProvider.autoDispose
    .family<HobbyGuideNotifier, HobbyGuide?, String>(
  HobbyGuideNotifier.new,
  retry: (count, error) => null,
);

/// Loads one hobby's guide.
class HobbyGuideNotifier extends AsyncNotifier<HobbyGuide?> {
  /// Remembers which hobby to load.
  HobbyGuideNotifier(this.hobbyId);

  final String hobbyId;

  /// Loads the guide.
  @override
  Future<HobbyGuide?> build() {
    return ref.watch(hobbiesRepositoryProvider).getGuide(hobbyId);
  }
}
