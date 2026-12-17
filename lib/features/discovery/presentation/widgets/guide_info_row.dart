// Owner: M3.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/hobby_guide.dart';
import 'difficulty_badge.dart';
import 'discovery_format.dart';

/// Three small cards: level, starting cost and number of items.
class GuideInfoRow extends StatelessWidget {
  /// Creates the row for [guide].
  const GuideInfoRow({super.key, required this.guide});

  final HobbyGuide guide;

  // One white card with a label above its value.
  Widget _box(BuildContext context, String label, Widget value) {
    final theme = Theme.of(context);
    return Expanded(
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            children: [
              Text(label, style: theme.textTheme.labelSmall),
              const SizedBox(height: AppSpacing.xs),
              value,
            ],
          ),
        ),
      ),
    );
  }

  /// Draws the three cards side by side.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bold = Theme.of(context).textTheme.labelMedium!.copyWith(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        );

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _box(
            context,
            l10n.guideLevel,
            DifficultyBadge(difficulty: guide.difficulty),
          ),
          const SizedBox(width: AppSpacing.sm),
          _box(
            context,
            l10n.guideCost,
            Text(
              costRangeText(l10n, guide),
              textAlign: TextAlign.center,
              style: bold,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          _box(
            context,
            l10n.guideItems,
            Text('${guide.starterItems.length}', style: bold),
          ),
        ],
      ),
    );
  }
}
