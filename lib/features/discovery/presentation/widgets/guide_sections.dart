// Owner: M3.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/hobby_look.dart';
import '../../../../core/widgets/stitches.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/starter_item.dart';
import 'discovery_format.dart';

/// The first steps as numbered cards.
class FirstStepsList extends StatelessWidget {
  /// Creates the list.
  const FirstStepsList({super.key, required this.steps, required this.look});

  final List<String> steps;
  final HobbyLook look;

  /// Draws one card per step, with its number in a terracotta circle.
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  children: [
                    CircleAvatar(
                      backgroundColor: look.color,
                      foregroundColor: look.ink,
                      child: Text(
                        '${i + 1}',
                        style: text.titleMedium!.copyWith(color: look.ink),
                      ),
                    ),
                    if (i < steps.length - 1)
                      Expanded(
                        child: Stitches(color: look.color, axis: Axis.vertical),
                      ),
                  ],
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: AppSpacing.sm,
                      bottom: AppSpacing.lg,
                    ),
                    child: Text(steps[i], style: text.bodyLarge),
                  ),
                ),
              ],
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
