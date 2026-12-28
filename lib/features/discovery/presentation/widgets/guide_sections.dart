// Owner: M3.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/starter_item.dart';
import 'discovery_format.dart';

/// The first steps as numbered cards.
class FirstStepsList extends StatelessWidget {
  /// Creates the list.
  const FirstStepsList({super.key, required this.steps});

  final List<String> steps;

  /// Draws one card per step, with its number in a terracotta circle.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Card(
              margin: EdgeInsets.zero,
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.terracottaDark,
                  foregroundColor: AppColors.white,
                  child: Text('${i + 1}'),
                ),
                title: Text(steps[i], style: theme.textTheme.bodyMedium),
              ),
            ),
          ),
      ],
    );
  }
}

/// The starter items with "Essential" or "Nice to have" and a price.
class StarterItemsList extends StatelessWidget {
  /// Creates the list.
  const StarterItemsList({super.key, required this.items});

  final List<StarterItem> items;

  /// Draws one row per item inside a white card.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          for (final item in StarterItem.essentialsFirst(items))
            ListTile(
              leading: Icon(
                item.essential ? Icons.check_circle : Icons.add_circle_outline,
                color: item.essential ? AppColors.sage : AppColors.sand,
              ),
              title: Text(item.name(isArabic)),
              subtitle: Text(item.essential ? l10n.essential : l10n.niceToHave),
              trailing: Text(
                l10n.aboutPrice(formatEgp(l10n, item.estPrice)),
                style: theme.textTheme.labelMedium,
              ),
            ),
        ],
      ),
    );
  }
}
