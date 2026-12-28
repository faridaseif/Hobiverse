// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/page_width.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/community_session_provider.dart';
import '../providers/follow_providers.dart';
import '../widgets/person_row.dart';

/// A person's Followers and Following, in two tabs.
class FollowListScreen extends ConsumerWidget {
  /// Creates the lists. [showFollowing] opens the Following tab first.
  const FollowListScreen({
    super.key,
    required this.userId,
    this.showFollowing = false,
  });

  final String userId;
  final bool showFollowing;

  /// Draws the title, the tabs and one list per tab.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final stats = ref.watch(followStatsProvider(userId));

    Widget body;
    if (stats.hasError && !stats.isLoading) {
      body = ErrorState(
        onRetry: () => ref.invalidate(followStatsProvider(userId)),
      );
    } else if (!stats.hasValue) {
      body = const LoadingState();
    } else {
      body = TabBarView(
        children: [
          _buildList(stats.value!.followerIds, l10n.communityNoFollowers),
          _buildList(stats.value!.followingIds, l10n.communityNoFollowing),
        ],
      );
    }

    return DefaultTabController(
      length: 2,
      initialIndex: showFollowing ? 1 : 0,
      child: Scaffold(
        appBar: AppBar(
          title: Text(ref.watch(memberNameProvider(userId))),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.communityFollowers),
              Tab(text: l10n.communityFollowing),
            ],
          ),
        ),
        body: PageWidth(child: body),
      ),
    );
  }

  // One tab: a row per person, or the empty state.
  Widget _buildList(List<String> ids, String emptyMessage) {
    if (ids.isEmpty) {
      return EmptyState(icon: Icons.people_outline, message: emptyMessage);
    }
    return ListView.builder(
      itemCount: ids.length,
      itemBuilder: (context, index) =>
          PersonRow(key: ValueKey(ids[index]), userId: ids[index]),
    );
  }
}
