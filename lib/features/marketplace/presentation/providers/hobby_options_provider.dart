// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/hobby_option.dart';
import 'marketplace_repository_provider.dart';

/// The hobbies for the listing form and the filters.
final hobbyOptionsProvider =
    AsyncNotifierProvider<HobbyOptionsNotifier, List<HobbyOption>>(
        HobbyOptionsNotifier.new);

/// Loads the hobbies once.
class HobbyOptionsNotifier extends AsyncNotifier<List<HobbyOption>> {
  /// Loads the hobbies.
  @override
  Future<List<HobbyOption>> build() {
    return ref.watch(marketplaceRepositoryProvider).getHobbies();
  }
}
