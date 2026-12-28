// Owner: M1.
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/hobby_look.dart';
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
    final look = hobbyLook(hobbySlug);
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
          if (listing.description.isNotEmpty) ...[
            Text(listing.description),
            const SizedBox(height: AppSpacing.md),
          ],
          _buildRow(context, look, look.icon, l10n.category, hobbyName),
          _buildRow(context, look, Icons.verified_outlined, l10n.condition,
              conditionText(l10n, listing.condition)),
          _buildRow(context, look, Icons.sell_outlined, l10n.listingType,
              typeText(l10n, listing.type)),
          _buildRow(
              context, look, Icons.place_outlined, l10n.location, placeName),
        ],
      ),
    );
  }

  // One fact: an icon on the hobby's color, the label and its value.
  Widget _buildRow(
    BuildContext context,
    HobbyLook look,
    IconData icon,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          CircleAvatar(
            radius: AppSizes.replyAvatar,
            backgroundColor: look.color,
            foregroundColor: look.ink,
            child: Icon(icon, size: AppSizes.smallIcon),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(label, style: TextStyle(color: mutedColor(context))),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
        ],
      ),
    );
  }
}
