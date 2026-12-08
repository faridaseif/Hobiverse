// Owner: M1.
import 'package:material_ui/material_ui.dart';

import '../../../../../core/constants/enums.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../data/models/listing.dart';
import 'details_helpers.dart';

/// The title, price, condition, place and age of a listing.
class DetailsHeader extends StatelessWidget {
  /// Creates the header.
  const DetailsHeader({
    super.key,
    required this.listing,
    required this.placeName,
    required this.isOwner,
  });

  final Listing listing;
  final String placeName;
  final bool isOwner;

  /// Stacks the rows from top to bottom.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isOwner) ...[
          _buildPill(
            context,
            label: AppLocalizations.of(context)!.yourListing,
            background: AppColors.sage,
            foreground: AppColors.white,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        Text(listing.title, style: theme.textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.sm),
        _buildPriceRow(context),
        const SizedBox(height: AppSpacing.sm),
        _buildPlaceRow(context),
      ],
    );
  }

  // The price at the start and the sage condition pill at the end.
  // On very narrow screens the pill moves to the next line.
  Widget _buildPriceRow(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          _buildPrice(context),
          _buildPill(
            context,
            label: conditionText(l10n, listing.condition),
            background: AppColors.sage.withValues(alpha: 0.15),
            foreground: AppColors.sage,
          ),
        ],
      ),
    );
  }

  // The price for a sale, "Trade only" for a swap, "Free" for a giveaway.
  Widget _buildPrice(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (listing.type == ListingType.swap) {
      return _buildPill(
        context,
        label: l10n.tradeOnly,
        icon: Icons.swap_horiz,
        background: AppColors.sand,
        foreground: AppColors.darkBrown,
      );
    }
    if (listing.type == ListingType.giveaway) {
      return _buildPill(
        context,
        label: l10n.priceFree,
        background: AppColors.sage,
        foreground: AppColors.white,
      );
    }
    return Text(
      priceText(l10n, listing.price),
      style: Theme.of(context)
          .textTheme
          .headlineSmall!
          .copyWith(color: AppColors.terracotta),
    );
  }

  // A rounded label with an optional icon.
  Widget _buildPill(
    BuildContext context, {
    required String label,
    required Color background,
    required Color foreground,
    IconData? icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: AppSizes.smallIcon, color: foreground),
            const SizedBox(width: AppSpacing.xs),
          ],
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .labelLarge!
                .copyWith(color: foreground),
          ),
        ],
      ),
    );
  }

  // Location icon, governorate and how long ago it was posted.
  Widget _buildPlaceRow(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = mutedColor(context);
    final days = DateTime.now().difference(listing.createdAt).inDays;
    return Row(
      children: [
        Icon(Icons.location_on_outlined,
            size: AppSizes.smallIcon, color: color),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            '$placeName · ${l10n.postedAgo(days < 0 ? 0 : days)}',
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
                  color: color,
                ),
          ),
        ),
      ],
    );
  }
}
