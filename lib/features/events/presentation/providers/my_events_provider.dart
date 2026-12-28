// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../community/presentation/providers/community_changes_provider.dart';
import '../../../community/presentation/providers/community_session_provider.dart';
import '../../data/models/event.dart';
import 'events_repository_provider.dart';

/// The upcoming events you are going to or organizing, soonest first.
final myEventsProvider =
    AsyncNotifierProvider.autoDispose<MyEventsNotifier, List<Event>>(
  MyEventsNotifier.new,
  retry: (count, error) => null,
);

/// Loads your events again after every RSVP.
class MyEventsNotifier extends AsyncNotifier<List<Event>> {
  @override
  Future<List<Event>> build() async {
    final me = ref.watch(communityCurrentUserProvider);
    ref.watch(communityChangesProvider);
    final all = await ref.watch(eventsRepositoryProvider).getUpcoming(
          limit: 200,
        );
    return [
      for (final event in all)
        if (event.isGoing || event.organizerId == me) event,
    ];
  }
}
