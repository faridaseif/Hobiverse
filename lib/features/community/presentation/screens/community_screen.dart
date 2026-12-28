// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/hobby_look.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../events/presentation/providers/events_provider.dart';
import '../../../events/presentation/screens/events_screen.dart';
import '../../data/models/community.dart';
import '../providers/community_details_provider.dart';
import '../widgets/community_header.dart';
import '../widgets/community_members_tab.dart';
import '../widgets/community_posts_tab.dart';
import 'create_post_screen.dart';

/// One community, with Posts, Questions and Members tabs.
class CommunityScreen extends ConsumerWidget {
  /// Creates the screen for the community of [hobbyId].
  const CommunityScreen({super.key, required this.hobbyId});

  final String hobbyId;

  // Opens the form, then the tab where the new post is.
  Future<void> _createPost(BuildContext tabContext) async {
    final tabs = DefaultTabController.of(tabContext);
    final type = await Navigator.of(tabContext).push<PostType>(
      MaterialPageRoute(
        builder: (_) => CreatePostScreen(
          hobbyId: hobbyId,
          // From the Questions tab, start with a question.
          initialType:
              tabs.index == 1 ? PostType.question : PostType.discussion,
        ),
      ),
    );
    if (type == null || !tabContext.mounted) return;
    tabs.animateTo(type == PostType.question ? 1 : 0);
  }

  /// Draws the loading, error, not-found or tabbed page.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final details = ref.watch(communityDetailsProvider(hobbyId));

    if (details.hasError && !details.isLoading) {
      return Scaffold(
        appBar: AppBar(),
        body: ErrorState(
          onRetry: () => ref.invalidate(communityDetailsProvider(hobbyId)),
        ),
      );
    }
    if (!details.hasValue) {
      return Scaffold(appBar: AppBar(), body: const LoadingState());
    }
    final community = details.value;
    if (community == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: Icons.groups_outlined,
          message: l10n.communityNotFound,
        ),
      );
    }
    return _buildTabs(context, ref, community);
  }

  // The header and the three tabs.
  Widget _buildTabs(BuildContext context, WidgetRef ref, Community community) {
    final l10n = AppLocalizations.of(context)!;
    final look = hobbyLook(community.slug);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: look.color,
          foregroundColor: look.ink,
          actions: [
            // This hobby's upcoming workshops and meetups.
            IconButton(
              tooltip: l10n.eventsTitle,
              icon: const Icon(Icons.event_outlined),
              onPressed: () {
                ref
                    .read(eventsProvider.notifier)
                    .setFilters(hobbyId: hobbyId)
                    .catchError((_) {}); // the list shows any error
                Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const EventsScreen(),
                ));
              },
            ),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.pageWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CommunityHeader(community: community),
                TabBar(
                  tabs: [
                    Tab(text: l10n.communityTabPosts),
                    Tab(text: l10n.communityTabQuestions),
                    Tab(text: l10n.communityTabMembers),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      CommunityPostsTab(hobbyId: hobbyId, questions: false),
                      CommunityPostsTab(hobbyId: hobbyId, questions: true),
                      CommunityMembersTab(hobbyId: hobbyId),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        // Builder gives a context below the DefaultTabController,
        // so the button knows which tab is open.
        floatingActionButton: Builder(
          builder: (tabContext) => SizedBox(
            height: AppSizes.smallFabHeight,
            child: FloatingActionButton.extended(
              backgroundColor: AppColors.terracottaDark,
              foregroundColor: AppColors.white,
              shape: const StadiumBorder(),
              icon: const Icon(Icons.edit_outlined, size: AppSizes.smallIcon),
              label: Text(l10n.communityNewPost),
              onPressed: () => _createPost(tabContext),
            ),
          ),
        ),
      ),
    );
  }
}
