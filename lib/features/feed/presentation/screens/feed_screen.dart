// Owner: M3.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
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
import '../widgets/community_sections.dart';
import '../widgets/discover_shortcuts.dart';
import '../widgets/feed_top_bar.dart';
import '../widgets/listing_row.dart';
import '../widgets/pick_hobbies_card.dart';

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

  // Your hobbies, in the order of the full list.
  List<Hobby> _myHobbies(WidgetRef ref) {
    final mine = ref.watch(myHobbiesProvider).value ?? [];
    return [
      for (final hobby in ref.watch(hobbiesProvider).value ?? <Hobby>[])
        if (mine.contains(hobby.id)) hobby,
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
    final communities = _myHobbies(ref);
    const gap = SizedBox(height: AppSpacing.lg);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _refresh(ref),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.md),
            // Keeps the page phone-shaped on tablets and in the browser.
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.pageWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FeedTopBar(onEditHobbies: () => _editHobbies(context)),
                    const SizedBox(height: AppSpacing.md),
                    if (hasNoHobbies) ...[
                      PickHobbiesCard(onPick: () => _editHobbies(context)),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    const DiscoverShortcuts(),
                    gap,
                    ListingRow(
                      title: l10n.feedForYou,
                      listings: ref.watch(forYouListingsProvider),
                      emptyMessage: l10n.feedNoListings,
                      heroGroup: 'feed-for-you',
                      trailing: TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.terracotta,
                        ),
                        onPressed: () => context.go(Routes.marketplace),
                        child: Text(l10n.seeAll),
                      ),
                    ),
                    if (communities.isNotEmpty) ...[
                      gap,
                      CommunityRow(
                        hobbies: communities,
                        onOpen: (hobby) =>
                            Navigator.of(context, rootNavigator: true).push(
                          MaterialPageRoute(
                            builder: (_) => CommunityScreen(hobbyId: hobby.id),
                          ),
                        ),
                      ),
                    ],
                    gap,
                    const EventsSection(),
                    gap,
                    ListingRow(
                      title: l10n.nearbyIn(_placeName(context, ref)),
                      listings: ref.watch(nearbyFeedListingsProvider),
                      emptyMessage: l10n.nothingNearby,
                      heroGroup: 'feed-nearby',
                    ),
                    gap,
                    const PostsSection(),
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
