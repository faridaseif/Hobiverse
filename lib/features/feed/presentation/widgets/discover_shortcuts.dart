// Owner: M3.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../discovery/presentation/screens/discovery_entry.dart';

/// Two colored cards: "Discover a hobby" (sage) and "Starter kit" (terracotta).
class DiscoverShortcuts extends StatelessWidget {
  /// Creates the two cards.
  const DiscoverShortcuts({super.key});

  // One colored card with an icon, a title and a short line.
  Widget _card(
    BuildContext context, {
    required Color color,
    required IconData icon,
    required String title,
    required String body,
    required VoidCallback onTap,
  }) {
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Card(
        margin: EdgeInsets.zero,
        color: color,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: AppColors.white),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  title,
                  style: text.titleSmall!.copyWith(color: AppColors.white),
                ),
                Text(
                  body,
                  style: text.labelSmall!.copyWith(color: AppColors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Draws the cards side by side, the same height.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _card(
            context,
            color: AppColors.sage,
            icon: Icons.explore_outlined,
            title: l10n.discoverTitle,
            body: l10n.feedDiscoverBody,
            onTap: () => openDiscover(context),
          ),
          const SizedBox(width: AppSpacing.sm),
          _card(
            context,
            color: AppColors.terracottaDark,
            icon: Icons.shopping_bag_outlined,
            title: l10n.starterKitTitle,
            body: l10n.feedKitBody,
            onTap: () => openStarterKit(context),
          ),
        ],
      ),
    );
  }
}
