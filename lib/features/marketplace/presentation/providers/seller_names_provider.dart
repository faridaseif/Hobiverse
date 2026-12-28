// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../profile/presentation/providers/profile_providers.dart';

/// A seller's or buyer's name from M4's profiles, or null while it loads or
/// when the account is gone, so each widget shows its own fallback.
final sellerNameProvider =
    Provider.autoDispose.family<String?, String>((ref, userId) {
  final name = ref.watch(userNameProvider(userId));
  return name.isEmpty ? null : name;
});
