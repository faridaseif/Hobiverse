// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'marketplace_repository_provider.dart';
import 'mock_user_provider.dart';

/// The signed-in user's id, or '' when nobody is signed in.
final currentUserIdProvider = Provider<String>((ref) {
  ref.watch(mockUserProvider); // DEV ONLY: remove when login is ready
  try {
    return ref.watch(marketplaceRepositoryProvider).currentUserId;
  } catch (_) {
    return '';
  }
});
