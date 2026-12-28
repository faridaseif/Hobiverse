// Owner: M3.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/page_width.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../community/presentation/screens/community_screen.dart';
import '../../../discovery/data/models/hobby.dart';
import '../../../discovery/presentation/providers/discovery_providers.dart';
import '../../../marketplace/presentation/providers/governorate_options_provider.dart';
import '../../../marketplace/presentation/providers/nearby_listings_provider.dart';
import '../../../onboarding/presentation/providers/my_hobbies_provider.dart';
import '../../../onboarding/presentation/screens/onboarding_screen.dart';
import '../providers/feed_providers.dart';
import '../widgets/community_row.dart';
import '../widgets/discover_shortcuts.dart';
import '../widgets/events_section.dart';
import '../widgets/feed_top_bar.dart';
import '../widgets/listing_row.dart';
import '../widgets/pick_hobbies_card.dart';
import '../widgets/posts_section.dart';
import '../widgets/section_state.dart';

/// The home feed: things picked for your hobbies. Everything scrolls together.
class FeedScreen extends ConsumerWidget {
  /// Creates the feed.
  const FeedScreen({super.key});

  // Loads every section again.
  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(hobbiesProvider);
    ref.invalidate(myHobbiesProvider);
    ref.invalidate(forYouListingsProvider);
    ref.invalidate(nearbyFeedListingsProvider);
    ref.invalidate(feedEventsProvider);
    ref.invalidate(feedPostsProvider);
    try {
      await ref.read(forYouListingsProvider.future);
    } catch (_) {
      // Each section shows its own error.
    }
  }

  // Opens the hobby picker above the bottom navigation bar.
  void _editHobbies(BuildContext context) {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(builder: (_) => const OnboardingScreen()),
    );
  }

  // The hobbies you picked, or with [picked] false the ones you didn't.
  List<Hobby> _hobbies(WidgetRef ref, {required bool picked}) {
    final mine = ref.watch(myHobbiesProvider).value ?? [];
    return [
      for (final hobby in ref.watch(hobbiesProvider).value ?? <Hobby>[])
        if (mine.contains(hobby.id) == picked) hobby,
    ];
  }

  // The governorate picked in the marketplace, in the user's language.
  String _placeName(BuildContext context, WidgetRef ref) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final placeId = ref.watch(homeGovernorateProvider);
    for (final place in ref.watch(governorateOptionsProvider).value ?? []) {
      if (place.id == placeId) return isArabic ? place.nameAr : place.nameEn;
    }
    return '';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final myHobbies = ref.watch(myHobbiesProvider);
    final hasNoHobbies = myHobbies.hasValue && myHobbies.value!.isEmpty;
    final communities = _hobbies(ref, picked: true);
    final discover = DiscoverShortcuts(
      suggestions: _hobbies(ref, picked: false),
    );
    const gap = SizedBox(height: AppSpacing.lg);

    final clubs = CommunityRow(
      title: l10n.feedCommunities,
      hobbies: communities,
      onEdit: () => _editHobbies(context),
      onOpen: (hobby) => openAboveTabs(
        context,
        CommunityScreen(hobbyId: hobby.id),
      ),
    );
    final forYou = ListingRow(
      title: l10n.feedForYou,
      listings: ref.watch(forYouListingsProvider),
      emptyMessage: l10n.feedNoListings,
      heroGroup: 'feed-for-you',
      trailing: TextButton(
        onPressed: () => context.go(Routes.marketplace),
        child: Text(l10n.seeAll),
      ),
    );
    final nearby = ListingRow(
      title: l10n.nearbyIn(_placeName(context, ref)),
      listings: ref.watch(nearbyFeedListingsProvider),
      emptyMessage: l10n.nothingNearby,
      heroGroup: 'feed-nearby',
    );
    final pickHobbies = [
      PickHobbiesCard(onPick: () => _editHobbies(context)),
      gap,
      discover,
      gap,
    ];

    // Phone: everything in one column.
    final phone = [
      if (hasNoHobbies) ...pickHobbies,
      if (communities.isNotEmpty) ...[clubs, gap],
      const EventsSection(),
      gap,
      const PostsSection.first(2),
      gap,
      forYou,
      gap,
      const PostsSection.rest(2),
      gap,
      if (!hasNoHobbies) ...[discover, gap],
      nearby,
    ];

    // Wide window: posts and events first, items and clubs beside them.
    final tablet = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EventsSection(),
              gap,
              PostsSection.first(2),
              SizedBox(height: AppSpacing.md),
              PostsSection.rest(2),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (hasNoHobbies) ...pickHobbies,
              if (communities.isNotEmpty) ...[clubs, gap],
              forYou,
              gap,
              nearby,
              if (!hasNoHobbies) ...[gap, discover],
            ],
          ),
        ),
      ],
    );

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _refresh(ref),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.md),
            child: PageWidth(
              wide: true,
              child: LayoutBuilder(
                builder: (context, box) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const FeedTopBar(),
                    gap,
                    if (box.maxWidth >= AppSizes.twoPanels)
                      tablet
                    else
                      ...phone,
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
