// Owner: M2. The member's items come from M1's repository and card.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../marketplace/data/models/listing.dart';
import '../../../marketplace/presentation/providers/listings_provider.dart';
import '../../../marketplace/presentation/providers/marketplace_repository_provider.dart';
import '../../../marketplace/presentation/widgets/marketplace_card.dart';

/// A member's active marketplace items, newest first.
final memberListingsProvider = AsyncNotifierProvider.autoDispose
    .family<MemberListingsNotifier, List<Listing>, String>(
  MemberListingsNotifier.new,
  retry: (count, error) => null,
);

/// Loads the items of [userId].
class MemberListingsNotifier extends AsyncNotifier<List<Listing>> {
  /// Riverpod passes the user id here.
  MemberListingsNotifier(this.userId);

  final String userId;

  @override
  Future<List<Listing>> build() {
    ref.watch(listingsProvider); // new, sold or edited items
    return ref.watch(listingsRepositoryProvider).getListings(
          sellerId: userId,
          limit: 100,
        );
  }
}

/// A sideways row of the member's items. Hidden when there are none.
class MemberListings extends ConsumerWidget {
  /// Creates the row for [userId].
  const MemberListings({super.key, required this.userId});

  final String userId;

  /// Draws the header and the cards.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(memberListingsProvider(userId)).value ?? [];
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: AppLocalizations.of(context)!.memberListings),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: AppSizes.listingCardHeight,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
              child: SizedBox(
                width: AppSizes.listingCardWidth,
                child: MarketplaceCard(
                  key: ValueKey(items[index].id),
                  listing: items[index],
                  heroGroup: 'member-$userId',
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}
