// Owner: M4.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/config/app_mode.dart';
import '../../../../core/supabase/supabase_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../marketplace/presentation/providers/listing_details_provider.dart';
import '../../../marketplace/presentation/providers/my_listings_provider.dart';
import '../../data/models/profile.dart';
import '../../data/models/profile_stats.dart';
import '../../data/repositories/mock_profile_repository.dart';
import '../../data/repositories/profile_repository.dart';
import '../../data/repositories/supabase_profile_repository.dart';

/// The profile repository: mock in mock mode, else Supabase.
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  if (useMockData) return MockProfileRepository();
  return SupabaseProfileRepository(ref.watch(supabaseProvider));
});

/// The signed-in user's own profile (null when signed out).
final myProfileProvider =
    AsyncNotifierProvider<MyProfileNotifier, Profile?>(MyProfileNotifier.new);

/// Loads your profile again whenever a different user signs in.
class MyProfileNotifier extends AsyncNotifier<Profile?> {
  /// Loads the profile of the signed-in user.
  @override
  Future<Profile?> build() async {
    final userId = ref.watch(authProvider);
    if (userId == null) return null;
    return ref.watch(profileRepositoryProvider).getProfile(userId);
  }

  /// Saves the changes. Throws an Exception with a message when it fails.
  Future<void> save(Profile profile) async {
    final saved = await ref.read(profileRepositoryProvider).updateProfile(
          profile,
        );
    state = AsyncData(saved);
    // Your name and photo on posts, listings and chats change too.
    ref.invalidate(profileByIdProvider(saved.id));
  }

  /// Uploads a new photo and returns its URL (saved later with [save]).
  Future<String> uploadAvatar(String filePath) {
    final userId = ref.read(authProvider)!;
    return ref.read(profileRepositoryProvider).uploadAvatar(userId, filePath);
  }
}

/// Your listing count and rating, from the marketplace's contract.
final profileStatsProvider =
    AsyncNotifierProvider.autoDispose<ProfileStatsNotifier, ProfileStats>(
  ProfileStatsNotifier.new,
  retry: (count, error) => null,
);

/// Works out the stats each time the profile opens.
class ProfileStatsNotifier extends AsyncNotifier<ProfileStats> {
  /// Counts your listings and averages the reviews about you.
  @override
  Future<ProfileStats> build() async {
    final userId = ref.watch(authProvider) ?? '';
    // Watching these keeps the counts right after you add or sell an item.
    final listings = await ref.watch(myListingsProvider.future);
    final reviews = await ref.watch(sellerReviewsProvider(userId).future);
    double? average;
    if (reviews.isNotEmpty) {
      var total = 0;
      for (final review in reviews) {
        total += review.rating;
      }
      average = total / reviews.length;
    }
    return ProfileStats(
      listingCount: listings.length,
      reviewCount: reviews.length,
      averageRating: average,
    );
  }
}

/// Opens the gallery for a new avatar. Tests replace it with a fake.
final avatarPickerProvider = Provider<AvatarPicker>((ref) => AvatarPicker());

/// Picks one compressed photo with image_picker.
class AvatarPicker {
  /// The photo's file path, or null if the user cancels.
  Future<String?> pick() async {
    final photo = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
      maxWidth: 1080,
    );
    return photo?.path;
  }
}

/// Anyone's profile by id, for showing names and photos (chat, posts...).
final profileByIdProvider = AsyncNotifierProvider.autoDispose
    .family<ProfileByIdNotifier, Profile?, String>(
  ProfileByIdNotifier.new,
  retry: (count, error) => null,
);

/// Loads one user's profile.
class ProfileByIdNotifier extends AsyncNotifier<Profile?> {
  /// Remembers whose profile to load.
  ProfileByIdNotifier(this.userId);

  final String userId;

  /// Loads the profile (null if it doesn't exist).
  @override
  Future<Profile?> build() {
    return ref.watch(profileRepositoryProvider).getProfile(userId);
  }
}

/// A user's display name for any feature; '' until it is loaded or when the
/// user does not exist.
final userNameProvider =
    Provider.autoDispose.family<String, String>((ref, userId) {
  if (userId.isEmpty) return '';
  return ref.watch(profileByIdProvider(userId)).value?.displayName ?? '';
});

/// A user's photo for any feature; null until it is loaded or when they
/// have none, so the avatar shows their initial.
final userPhotoProvider =
    Provider.autoDispose.family<String?, String>((ref, userId) {
  if (userId.isEmpty) return null;
  return ref.watch(profileByIdProvider(userId)).value?.avatarUrl;
});
