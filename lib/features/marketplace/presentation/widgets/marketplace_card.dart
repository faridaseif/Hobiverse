// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/listing_card.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../profile/presentation/providers/profile_providers.dart';
import '../../data/models/listing.dart';
import '../providers/current_user_provider.dart';
import '../providers/governorate_options_provider.dart';
import '../providers/hobby_options_provider.dart';
import '../providers/marketplace_repository_provider.dart';
import '../providers/saved_listings_provider.dart';
import '../providers/seller_names_provider.dart';
import '../screens/listing_details_screen.dart';

/// Fills the shared ListingCard with one listing's data.
class MarketplaceCard extends ConsumerWidget {
  /// Creates the card for [listing].
  /// [heroGroup] keeps photo animations apart when a listing appears twice.
  const MarketplaceCard({
    super.key,
    required this.listing,
    this.wide = false,
    this.heroGroup = 'fresh',
  });

  final Listing listing;
  final bool wide;
  final String heroGroup;

  // Saves or unsaves, and says so if it fails.
  Future<void> _toggleSaved(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = AppLocalizations.of(context)!.somethingWentWrong;
    try {
      await ref.read(savedListingsProvider.notifier).toggleSaved(listing.id);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  // Opens the details above the bottom navigation bar.
  void _openDetails(BuildContext context, String heroTag) {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        builder: (_) =>
            ListingDetailsScreen(listing: listing, heroTag: heroTag),
      ),
    );
  }

  /// Looks up the names and the saved heart.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final saved = ref.watch(savedListingsProvider).value ?? [];
    final isMine = listing.sellerId == ref.watch(currentUserIdProvider);

    var slug = '';
    for (final hobby in ref.watch(hobbyOptionsProvider).value ?? []) {
      if (hobby.id == listing.hobbyId) slug = hobby.slug;
    }
    var placeName = '';
    for (final place in ref.watch(governorateOptionsProvider).value ?? []) {
      if (place.id == listing.governorateId) {
        placeName = isArabic ? place.nameAr : place.nameEn;
      }
    }

    String? imagePath;
    if (listing.images.isNotEmpty) {
      imagePath = ref
          .read(marketplaceRepositoryProvider)
          .getImageUrl(listing.images.first.path);
    }

    final heroTag = '$heroGroup-${listing.id}';
    final realName =
        ref.watch(sellerNameProvider(listing.sellerId)) ?? l10n.sellerFallback;

    return ListingCard(
      heroTag: heroTag,
      imagePath: imagePath,
      hobbySlug: slug,
      type: listing.type,
      title: listing.title,
      price: listing.price,
      sellerName: isMine ? l10n.you : realName,
      avatarName: realName,
      avatarUrl: ref.watch(userPhotoProvider(listing.sellerId)),
      placeName: placeName,
      wide: wide,
      isSaved: saved.any((item) => item.id == listing.id),
      onSaveTap: () => _toggleSaved(context, ref),
      onTap: () => _openDetails(context, heroTag),
    );
  }
}
