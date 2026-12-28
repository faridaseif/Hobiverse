// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/loading_state.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/follow_providers.dart';
import '../screens/follow_list_screen.dart';

/// "3 followers" and "2 following". Tapping one opens the list.
class FollowCounts extends ConsumerWidget {
  /// Creates the counts of [userId].
  const FollowCounts({super.key, required this.userId});

  final String userId;

  // Opens the Followers or Following list.
  void _openList(BuildContext context, bool following) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) =>
          FollowListScreen(userId: userId, showFollowing: following),
    ));
  }

  /// Draws the two buttons, or the loading or error state.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final stats = ref.watch(followStatsProvider(userId));
    if (stats.hasError && !stats.isLoading) {
      return TextButton(
        onPressed: () => ref.invalidate(followStatsProvider(userId)),
        child: Text(l10n.tryAgain),
      );
    }
    final counts = stats.value;
    if (counts == null) return const LoadingState();
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        TextButton(
          onPressed: () => _openList(context, false),
          child: Text(l10n.communityFollowerCount(counts.followerIds.length)),
        ),
        TextButton(
          onPressed: () => _openList(context, true),
          child: Text(l10n.communityFollowingCount(counts.followingIds.length)),
        ),
      ],
    );
  }
}
