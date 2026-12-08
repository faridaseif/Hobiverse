// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/governorate_option.dart';
import 'marketplace_repository_provider.dart';

/// The governorates for the filters.
final governorateOptionsProvider =
    AsyncNotifierProvider<GovernorateOptionsNotifier, List<GovernorateOption>>(
  GovernorateOptionsNotifier.new,
);

/// Loads the governorates once.
class GovernorateOptionsNotifier
    extends AsyncNotifier<List<GovernorateOption>> {
  /// Loads the governorates.
  @override
  Future<List<GovernorateOption>> build() {
    return ref.watch(marketplaceRepositoryProvider).getGovernorates();
  }
}
