import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_spacing.dart';

/// A marketplace item: photo, title, price and a heart to save it.
/// It fills its parent, so give it a fixed size (for example a grid cell).
class ListingCard extends StatelessWidget {
  /// Creates a card. [price] is in EGP: 0 means free and null means swap.
  const ListingCard({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.price,
    required this.isSaved,
    required this.onSaveTap,
    this.onTap,
  });

  final String? imageUrl;
  final String title;
  final double? price;
  final bool isSaved;
  final VoidCallback onSaveTap;
  final VoidCallback? onTap;

  /// Draws the card, with the heart in the top corner of the photo.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _buildImage(context),
                  PositionedDirectional(
                    top: AppSpacing.xs,
                    end: AppSpacing.xs,
                    child: IconButton(
                      style: IconButton.styleFrom(
                        backgroundColor:
                            theme.colorScheme.surfaceContainerLowest,
                        foregroundColor: theme.colorScheme.primary,
                      ),
                      tooltip: isSaved ? l10n.removeSaved : l10n.saveItem,
                      icon: Icon(
                        isSaved ? Icons.favorite : Icons.favorite_border,
                      ),
                      onPressed: onSaveTap,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  Text(
                    _priceText(l10n),
                    style: theme.textTheme.titleMedium!.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // The photo, or a sand placeholder if there is none or it fails to load.
  Widget _buildImage(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: colors.tertiary,
      child: Icon(Icons.image_outlined, color: colors.onTertiary),
    );

    if (imageUrl == null) return placeholder;
    return CachedNetworkImage(
      imageUrl: imageUrl!,
      fit: BoxFit.cover,
      placeholder: (context, url) => placeholder,
      errorWidget: (context, url, error) => placeholder,
    );
  }

  // "Free", "Swap" or the price in the user's language.
  String _priceText(AppLocalizations l10n) {
    if (price == null) return l10n.priceSwap;
    if (price == 0) return l10n.priceFree;
    final number = intl.NumberFormat.decimalPattern(l10n.localeName);
    return l10n.priceEgp(number.format(price));
  }
}
