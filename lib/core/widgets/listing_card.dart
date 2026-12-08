import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../constants/enums.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'hobby_image.dart';
import 'save_button.dart';
import 'type_badge.dart';

/// A marketplace item: photo, type, heart, title, price, seller and place.
/// It fills its parent, so give it a fixed size (for example a grid cell).
class ListingCard extends StatelessWidget {
  /// Creates a card. [price] is in EGP: 0 means free and null means swap.
  /// A [wide] card puts the photo beside the text, for lists.
  const ListingCard({
    super.key,
    required this.imagePath,
    required this.hobbySlug,
    required this.type,
    required this.title,
    required this.price,
    required this.sellerName,
    required this.placeName,
    required this.isSaved,
    required this.onSaveTap,
    this.onTap,
    this.wide = false,
    this.heroTag,
    this.avatarName,
  });

  final String? imagePath;
  final String hobbySlug;
  final ListingType type;
  final String title;
  final double? price;
  final String sellerName;
  final String? avatarName; // for the initial, if sellerName is "You"
  final String placeName;
  final bool isSaved;
  final VoidCallback onSaveTap;
  final VoidCallback? onTap;
  final bool wide;
  final String? heroTag; // set it to animate the photo to the next screen

  /// Draws the card with a very soft shadow.
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      elevation: AppSizes.cardElevation,
      shadowColor: AppColors.darkBrown.withValues(alpha: 0.25),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: InkWell(
        onTap: onTap,
        child: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: AppSizes.wideCardPhoto,
                    child: _buildPhoto(),
                  ),
                  Expanded(child: _buildBody(context)),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _buildPhoto()),
                  _buildBody(context),
                ],
              ),
      ),
    );
  }

  // The photo with the type badge and the heart in its top corners.
  Widget _buildPhoto() {
    return Stack(
      fit: StackFit.expand,
      children: [
        _buildImage(),
        PositionedDirectional(
          top: AppSpacing.sm,
          start: AppSpacing.sm,
          child: TypeBadge(type: type),
        ),
        PositionedDirectional(
          top: AppSpacing.xs,
          end: AppSpacing.xs,
          child: SaveButton(isSaved: isSaved, onTap: onSaveTap),
        ),
      ],
    );
  }

  // The picture itself, wrapped in a Hero when a tag is given.
  Widget _buildImage() {
    final image = HobbyImage(path: imagePath, hobbySlug: hobbySlug);
    if (heroTag == null) return image;
    return Hero(tag: heroTag!, child: image);
  }

  // Title, price, then the seller and the place.
  Widget _buildBody(BuildContext context) {
    final theme = Theme.of(context);
    final initialOf = avatarName ?? sellerName;
    final muted = theme.textTheme.labelSmall!.copyWith(
      color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
    );

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall,
          ),
          Text(
            _priceText(AppLocalizations.of(context)!),
            style: theme.textTheme.titleMedium!.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              CircleAvatar(
                radius: AppSizes.avatarRadius,
                backgroundColor: AppColors.sand,
                foregroundColor: AppColors.darkBrown,
                child: Text(
                  initialOf.isEmpty ? '' : initialOf.substring(0, 1),
                  style: theme.textTheme.labelSmall!.copyWith(
                    color: AppColors.darkBrown,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  sellerName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  placeName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: muted,
                ),
              ),
            ],
          ),
        ],
      ),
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
