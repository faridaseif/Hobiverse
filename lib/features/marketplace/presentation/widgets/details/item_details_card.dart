// Owner: M1.
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/widgets/hobby_image.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../data/models/listing.dart';
import 'details_helpers.dart';

/// The expandable description with category, condition, type and place.
class ItemDetailsCard extends StatelessWidget {
  /// Creates the card.
  const ItemDetailsCard({
    super.key,
    required this.listing,
    required this.hobbyName,
    required this.hobbySlug,
    required this.placeName,
  });

  final Listing listing;
  final String hobbyName;
  final String hobbySlug;
  final String placeName;

  /// Draws a white card that opens and closes.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      margin: EdgeInsets.zero,
      child: ExpansionTile(
        initiallyExpanded: true,
        shape: const Border(), // no divider lines
        collapsedShape: const Border(),
        title: Text(
          l10n.itemDetails,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        childrenPadding: const EdgeInsets.all(AppSpacing.md),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(listing.description),
          const SizedBox(height: AppSpacing.md),
          _buildRow(context, l10n.category, hobbyName, icon: _buildHobbyIcon()),
          _buildRow(
              context, l10n.condition, conditionText(l10n, listing.condition)),
          _buildRow(context, l10n.listingType, typeText(l10n, listing.type)),
          _buildRow(context, l10n.location, placeName),
        ],
      ),
    );
  }

  // The hobby's tinted icon in a small circle.
  Widget _buildHobbyIcon() {
    return ClipOval(
      child: SizedBox.square(
        dimension: DetailsSizes.categoryIcon,
        child: IconTheme.merge(
          data: const IconThemeData(size: AppSizes.smallIcon),
          child: HobbyImage(path: null, hobbySlug: hobbySlug),
        ),
      ),
    );
  }

  // A label at the start and its value at the end.
  Widget _buildRow(BuildContext context, String label, String value,
      {Widget? icon}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: TextStyle(color: mutedColor(context))),
          ),
          if (icon != null) ...[icon, const SizedBox(width: AppSpacing.sm)],
          Text(value, style: Theme.of(context).textTheme.titleSmall),
        ],
      ),
    );
  }
}
