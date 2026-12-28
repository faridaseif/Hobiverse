// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../ai/data/models/translated_text.dart';
import '../../../../ai/presentation/widgets/shown_text.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/widgets/price_tag.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../data/models/listing.dart';
import 'details_helpers.dart';

/// The title, price, condition, place and age of a listing.
class DetailsHeader extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final shown = ShownText.of(
      context,
      ref,
      type: TranslatedContent.listing,
      id: listing.id,
      title: listing.title,
      body: listing.description,
    );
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
        Text(shown.title, style: theme.textTheme.headlineMedium),
        TranslateButton(shown: shown),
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
          PriceTag(type: listing.type, price: listing.price, big: true),
          _buildPill(
            context,
            label: conditionText(l10n, listing.condition),
            icon: Icons.verified_outlined,
            background:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
            foreground: Theme.of(context).colorScheme.onSurface,
          ),
        ],
      ),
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
