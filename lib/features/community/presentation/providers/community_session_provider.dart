// Owner: M2.
// The ONLY place the community feature borrows from other features.
// When M4's auth/profile and M3's hobbies are ready, change these lines only.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../marketplace/data/repositories/mock_marketplace_data.dart';
import '../../../marketplace/presentation/providers/current_user_provider.dart';
import '../../../marketplace/presentation/providers/governorate_options_provider.dart';
import '../../../marketplace/presentation/providers/hobby_options_provider.dart';

/// The "Test as" button. TEMPORARY: M1's widget until M4's login is ready.
export '../../../marketplace/presentation/widgets/dev_user_switcher.dart'
    show DevUserSwitcher;

/// Picks compressed photos (imageQuality 70, maxWidth 1080).
/// TEMPORARY: M1's picker; tests replace it with a fake.
export '../../../marketplace/presentation/providers/photo_picker_provider.dart'
    show PhotoPicker, photoPickerProvider;

/// The hobby and governorate option types used by the two lists below.
/// TEMPORARY: M1's models until M3's and M4's are ready.
export '../../../marketplace/data/models/governorate_option.dart'
    show GovernorateOption;
export '../../../marketplace/data/models/hobby_option.dart' show HobbyOption;

/// The signed-in user's id ('' when nobody is signed in).
/// TEMPORARY: comes from M1's "Test as" user until M4's AuthRepository is ready.
final communityCurrentUserProvider = Provider<String>((ref) {
  return ref.watch(currentUserIdProvider);
});

/// The hobbies for pickers and filters.
/// TEMPORARY: M1's list until M3's HobbiesRepository is ready.
final communityHobbiesProvider = hobbyOptionsProvider;

/// The governorates for pickers and filters.
/// TEMPORARY: M1's list until M4's LocationRepository is ready.
final communityGovernoratesProvider = governorateOptionsProvider;

/// A user's display name.
/// TEMPORARY: the fake names until M4's ProfileRepository.getProfile is ready.
String communityUserName(String userId) => mockSellerNames[userId] ?? userId;
