// Owner: M3.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/starter_kit.dart';
import 'discovery_providers.dart';

/// The kit for the hobby and budget picked on the starter kit screen.
/// It is null until the user presses "Build my kit".
final starterKitProvider =
    AsyncNotifierProvider.autoDispose<StarterKitNotifier, StarterKit?>(
  StarterKitNotifier.new,
  retry: (count, error) => null,
);

/// Builds a kit when asked.
class StarterKitNotifier extends AsyncNotifier<StarterKit?> {
  /// Nothing is built yet.
  @override
  Future<StarterKit?> build() async => null;

  /// Builds the kit for [hobbyId] within [budget] EGP.
  Future<void> buildKit(String hobbyId, double budget) async {
    state = const AsyncLoading();
    try {
      final kit = await ref
          .read(starterKitRepositoryProvider)
          .buildKit(hobbyId: hobbyId, budget: budget);
      state = AsyncData(kit);
    } catch (e, stack) {
      state = AsyncError(e, stack);
    }
  }
}
