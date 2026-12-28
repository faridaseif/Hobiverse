// Owner: M3.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../marketplace/presentation/widgets/marketplace_card.dart';
import '../../data/models/starter_kit.dart';
import 'discovery_format.dart';

/// One found item: its name and level, then the marketplace card.
class FoundKitLine extends StatelessWidget {
  /// Creates the line. It must have a listing.
  const FoundKitLine({super.key, required this.line});

  final KitLine line;

  /// Draws the label and M1's wide listing card (tap opens the item).
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final item = line.item;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${item.name(isArabic)} · '
            '${item.essential ? l10n.essential : l10n.niceToHave}',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          if (item.note.isNotEmpty)
            Text(item.note, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: AppSpacing.xs),
          SizedBox(
            height: AppSizes.wideCardHeight,
            child: MarketplaceCard(
              listing: line.listing!,
              wide: true,
              heroGroup: 'kit',
            ),
          ),
        ],
      ),
    );
  }
}

/// The items nothing on the marketplace covers yet, with a typical price.
class MissingKitLines extends StatelessWidget {
  /// Creates the list.
  const MissingKitLines({
    super.key,
    required this.lines,
    this.isPlanned = false,
  });

  final List<KitLine> lines;
  final bool isPlanned; // by the AI, so each has its own tip

  // "Essential · Not matched to a listing yet" and the tip below it.
  String _plannedText(AppLocalizations l10n, KitLine line) {
    final item = line.item;
    final level = item.essential ? l10n.essential : l10n.niceToHave;
    final first = '$level · ${l10n.plannerNotListed}';
    return item.note.isEmpty ? first : '$first\n${item.note}';
  }

  /// Draws one row per item inside a white card.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          for (final line in lines)
            ListTile(
              leading: Icon(
                Icons.search_off,
                color:
                    line.item.essential ? AppColors.terracotta : AppColors.sand,
              ),
              title: Text(line.item.name(isArabic)),
              subtitle: Text(
                  isPlanned ? _plannedText(l10n, line) : l10n.kitNotListed),
              trailing: Text(
                l10n.aboutPrice(formatEgp(l10n, line.item.estPrice)),
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
        ],
      ),
    );
  }
}
