import 'package:material_ui/material_ui.dart';

import '../constants/enums.dart';
import '../theme/app_spacing.dart';
import 'hobby_image.dart';
import 'price_tag.dart';
import 'save_button.dart';
import 'tap_scale.dart';
import 'user_avatar.dart';

/// A marketplace item: a photo wearing its price tag, then title and seller.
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
    this.avatarUrl,
  });

  final String? imagePath;
  final String hobbySlug;
  final ListingType type;
  final String title;
  final double? price;
  final String sellerName;
  final String? avatarName; // for the initial, if sellerName is "You"
  final String? avatarUrl; // the seller's photo, if they have one
  final String placeName;
  final bool isSaved;
  final VoidCallback onSaveTap;
  final VoidCallback? onTap;
  final bool wide;
  final String? heroTag; // set it to animate the photo to the next screen

  /// A wide card is a box; the others sit straight on the page.
  @override
  Widget build(BuildContext context) {
    if (!wide) {
      return TapScale(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                child: _buildPhoto(),
              ),
            ),
            _buildBody(context),
          ],
        ),
      );
    }
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(width: AppSizes.wideCardPhoto, child: _buildPhoto()),
            Expanded(child: _buildBody(context)),
          ],
        ),
      ),
    );
  }

  // The photo with the heart on top and the price tag at the bottom.
  Widget _buildPhoto() {
    return Stack(
      fit: StackFit.expand,
      children: [
        _buildImage(),
        PositionedDirectional(
          bottom: AppSpacing.sm,
          start: AppSpacing.sm,
          end: AppSpacing.sm,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: PriceTag(type: type, price: price),
          ),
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

  // Title, then the seller and the place.
  Widget _buildBody(BuildContext context) {
    final theme = Theme.of(context);
    final initialOf = avatarName ?? sellerName;
    final muted = theme.textTheme.labelSmall!.copyWith(
      color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
    );

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: wide ? AppSpacing.md : AppSpacing.xs,
        vertical: AppSpacing.sm,
      ),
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
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              UserAvatar(
                name: initialOf,
                imageUrl: avatarUrl,
                radius: AppSizes.avatarRadius,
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
}
