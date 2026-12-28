// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/responsive.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../core/widgets/pill_switcher.dart';
import '../../../../core/widgets/theme_toggle_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../events/presentation/screens/events_screen.dart';
import '../../data/models/community.dart';
import '../providers/communities_provider.dart';
import '../providers/community_session_provider.dart';
import '../widgets/community_card.dart';
import '../widgets/community_messages.dart';
import '../widgets/community_search_field.dart';
import 'community_member_screen.dart';
import 'community_screen.dart';

/// The Communities tab: search, All / Joined, and a grid of hobby communities.
class CommunitiesScreen extends ConsumerStatefulWidget {
  /// Creates the screen.
  const CommunitiesScreen({super.key});

  /// Creates the state that remembers the filter and busy buttons.
  @override
  ConsumerState<CommunitiesScreen> createState() => _CommunitiesScreenState();
}

class _CommunitiesScreenState extends ConsumerState<CommunitiesScreen> {
  bool _joinedOnly = false;
  final Set<String> _busy = {}; // communities whose join button is working

  // Loads the list again.
  Future<void> _refresh() async {
    ref.invalidate(communitiesProvider);
    try {
      await ref.read(communitiesProvider.future);
    } catch (_) {
      // The error state is shown instead.
    }
  }

  // Searches the list; the error state shows any failure.
  Future<void> _search(String text) async {
    try {
      await ref.read(communitiesProvider.notifier).search(text);
    } catch (_) {
      // The error state is shown instead.
    }
  }

  // Joins or leaves, then says what happened.
  Future<void> _toggleJoin(Community community) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    final name = community.name(Localizations.localeOf(context).languageCode);
    setState(() => _busy.add(community.hobbyId));
    try {
      await ref.read(communitiesProvider.notifier).toggleJoin(community);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(
        content: Text(community.isJoined
            ? l10n.communityLeftMessage(name)
            : l10n.communityJoinedMessage(name)),
      ));
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(communityErrorMessage(l10n, error))),
      );
    } finally {
      if (mounted) setState(() => _busy.remove(community.hobbyId));
    }
  }

  // Opens a community above the bottom navigation bar.
  void _open(Community community) {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        builder: (_) => CommunityScreen(hobbyId: community.hobbyId),
      ),
    );
  }

  // Title, events, your page and the light/dark toggle.
  Widget _buildTopBar(AppLocalizations l10n) {
    return Row(
      children: [
        Expanded(
          child: Text(
            l10n.communitiesTitle,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
        // Workshops and meetups across Egypt.
        IconButton(
          tooltip: l10n.eventsTitle,
          icon: const Icon(Icons.event_outlined),
          onPressed: () => Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(builder: (_) => const EventsScreen()),
          ),
        ),
        // Your followers, following and posts.
        IconButton(
          tooltip: l10n.communityMyPage,
          icon: const Icon(Icons.badge_outlined),
          onPressed: () => Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(
              builder: (_) => CommunityMemberScreen(
                userId: ref.read(communityCurrentUserProvider),
              ),
            ),
          ),
        ),
        const ThemeToggleButton(),
      ],
    );
  }

  // The grid, or the loading, error or empty state.
  Widget _buildList(AppLocalizations l10n) {
    final communities = ref.watch(communitiesProvider);
    if (communities.hasError && !communities.isLoading) {
      return ErrorState(onRetry: _refresh);
    }
    final all = communities.value;
    if (all == null) return const LoadingState();
    final items = _joinedOnly ? all.where((c) => c.isJoined).toList() : all;
    if (items.isEmpty) {
      return EmptyState(
        icon: _joinedOnly ? Icons.groups_outlined : Icons.search_off,
        message: _joinedOnly ? l10n.communityNoJoined : l10n.communityNoResults,
      );
    }

    return LayoutBuilder(
        builder: (context, box) => GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount:
                    columnsFor(box.maxWidth, AppSizes.gridTileWidth, least: 2),
                // Taller when the reader uses large text.
                mainAxisExtent: MediaQuery.textScalerOf(context)
                    .scale(AppSizes.listingCardHeight),
                mainAxisSpacing: AppSpacing.md,
                crossAxisSpacing: AppSpacing.md,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final community = items[index];
                return CommunityCard(
                  key: ValueKey(community.hobbyId),
                  community: community,
                  isBusy: _busy.contains(community.hobbyId),
                  onTap: () => _open(community),
                  onJoinTap: () => _toggleJoin(community),
                );
              },
            ));
  }

  /// Draws the page. Everything scrolls together.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const gap = SizedBox(height: AppSpacing.md);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.md),
            // Keeps the page from stretching across a wide window.
            child: Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AppSizes.widePageWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildTopBar(l10n),
                    gap,
                    CommunitySearchField(
                      initialText:
                          ref.read(communitiesProvider.notifier).searchText,
                      onSearch: _search,
                    ),
                    gap,
                    PillSwitcher(
                      labels: [
                        l10n.communityFilterAll,
                        l10n.communityFilterJoined,
                      ],
                      selectedIndex: _joinedOnly ? 1 : 0,
                      onSelected: (index) =>
                          setState(() => _joinedOnly = index == 1),
                    ),
                    gap,
                    _buildList(l10n),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
