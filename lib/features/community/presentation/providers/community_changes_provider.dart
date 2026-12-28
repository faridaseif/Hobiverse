// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Goes up by one after every change to posts, likes, comments, events or
/// RSVPs. A list that watches it loads again, so a like on one screen shows on
/// all the others, including M3's feed.
final communityChangesProvider =
    NotifierProvider<CommunityChangesNotifier, int>(
  CommunityChangesNotifier.new,
);

/// Counts the changes.
class CommunityChangesNotifier extends Notifier<int> {
  @override
  int build() => 0;

  /// Call this after saving a change.
  void changed() => state++;
}
