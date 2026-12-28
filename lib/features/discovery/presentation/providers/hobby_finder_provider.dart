// Owner: M3.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../ai/data/models/hobby_answers.dart';
import '../../../ai/data/models/hobby_match.dart';
import '../../../ai/presentation/providers/ai_providers.dart';
import '../../../events/data/models/event.dart';
import '../../../events/presentation/providers/events_repository_provider.dart';
import '../../../marketplace/data/models/listing.dart';
import '../../../marketplace/presentation/providers/marketplace_repository_provider.dart';

/// The recommended hobbies. Null until the questions are answered.
final hobbyFinderProvider =
    AsyncNotifierProvider.autoDispose<HobbyFinderNotifier, List<HobbyMatch>?>(
  HobbyFinderNotifier.new,
  retry: (count, error) => null,
);

/// Asks the AI which hobbies fit.
class HobbyFinderNotifier extends AsyncNotifier<List<HobbyMatch>?> {
  /// Nothing is asked yet.
  @override
  Future<List<HobbyMatch>?> build() async => null;

  /// Sends the [answers]. Errors end up in the state.
  Future<void> find(HobbyAnswers answers, String language) async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    try {
      final matches =
          await ref.read(aiRepositoryProvider).findHobbies(answers, language);
      if (ref.mounted) state = AsyncData(matches);
    } catch (error, stack) {
      if (ref.mounted) state = AsyncError(error, stack);
    }
  }
}

/// The next events of one hobby, from the real events list.
final hobbyEventsProvider = FutureProvider.autoDispose
    .family<List<Event>, String>((ref, hobbyId) => ref
        .watch(eventsRepositoryProvider)
        .getUpcoming(hobbyIds: [hobbyId], limit: 2));

/// The newest listings of one hobby, from the real marketplace.
final hobbyListingsProvider = FutureProvider.autoDispose
    .family<List<Listing>, String>((ref, hobbyId) => ref
        .watch(listingsRepositoryProvider)
        .getListings(hobbyIds: [hobbyId], limit: 6));
