// Owner: M1.
import 'package:material_ui/material_ui.dart';

import '../../../../../core/constants/enums.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../l10n/app_localizations.dart';

/// A small colored label with the offer's status.
class StatusPill extends StatelessWidget {
  /// Creates the pill.
  const StatusPill({super.key, required this.status});

  final SwapOfferStatus status;

  /// Sand for pending, sage for accepted, grey for declined or cancelled.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final onSurface = Theme.of(context).colorScheme.onSurface;
    // A faint text color reads as grey in both light and dark mode.
    var background = onSurface.withValues(alpha: 0.12);
    var foreground = onSurface;
    String text;
    switch (status) {
      case SwapOfferStatus.pending:
        text = l10n.statusPending;
        background = AppColors.sand;
        foreground = AppColors.darkBrown;
      case SwapOfferStatus.accepted:
        text = l10n.statusAccepted;
        background = AppColors.sage;
        foreground = AppColors.white;
      case SwapOfferStatus.declined:
        text = l10n.statusDeclined;
      case SwapOfferStatus.cancelled:
        text = l10n.statusCancelled;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        text,
        style:
            Theme.of(context).textTheme.labelSmall?.copyWith(color: foreground),
      ),
    );
  }
}
