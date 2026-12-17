// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import 'marketplace_repository_provider.dart';

/// The signed-in user's id, or '' when nobody is signed in.
final currentUserIdProvider = Provider<String>((ref) {
  ref.watch(authProvider); // update when someone signs in, out or "Test as"
  try {
    return ref.watch(marketplaceRepositoryProvider).currentUserId;
  } catch (_) {
    return '';
  }
});
