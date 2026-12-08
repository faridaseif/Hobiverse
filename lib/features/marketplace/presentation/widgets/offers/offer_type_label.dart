// Owner: M1.
import 'package:material_ui/material_ui.dart';

import '../../../../../core/constants/enums.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../l10n/app_localizations.dart';

/// A small outlined label: Buy, Swap or Free.
class OfferTypeLabel extends StatelessWidget {
  /// Creates the label.
  const OfferTypeLabel({super.key, required this.type});

  final OfferType type;

  // The word for the type.
  String _text(AppLocalizations l10n) {
    switch (type) {
      case OfferType.buy:
        return l10n.offerTypeBuy;
      case OfferType.swap:
        return l10n.priceSwap;
      case OfferType.free:
        return l10n.priceFree;
    }
  }

  /// Draws the pill.
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.terracotta),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        _text(AppLocalizations.of(context)!),
        style: Theme.of(context).textTheme.labelSmall,
      ),
    );
  }
}
