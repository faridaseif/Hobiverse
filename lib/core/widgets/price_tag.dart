import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../constants/enums.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// A shop tag with a punched hole: the price, "Swap" or "Free".
class PriceTag extends StatelessWidget {
  /// Creates the tag. [price] is in EGP and only used for items on sale.
  /// A [big] one is for the item's own page.
  const PriceTag({
    super.key,
    required this.type,
    required this.price,
    this.big = false,
  });

  final ListingType type;
  final double? price;
  final bool big;

  /// Draws the tag in the color of the listing type.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final number = intl.NumberFormat.decimalPattern(l10n.localeName);
    var label = l10n.priceEgp(number.format(price ?? 0));
    var color = AppColors.terracottaDark;
    var ink = AppColors.white;
    IconData? icon;
    final text = Theme.of(context).textTheme;
    final style = big ? text.headlineSmall! : text.titleSmall!;
    if (type == ListingType.swap) {
      label = l10n.priceSwap;
      color = AppColors.sand;
      ink = AppColors.darkBrown;
      icon = Icons.swap_horiz_rounded;
    } else if (type == ListingType.giveaway) {
      label = l10n.priceFree;
      color = AppColors.sage;
      icon = Icons.card_giftcard_rounded;
    }

    return ClipPath(
      clipper: _TagClipper(Directionality.of(context) == TextDirection.rtl),
      child: ColoredBox(
        color: color,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.lg + AppSpacing.xs,
            AppSpacing.xs,
            AppSpacing.sm + AppSpacing.xs,
            AppSpacing.xs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, color: ink, size: AppSizes.smallIcon),
                const SizedBox(width: AppSpacing.xs),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: style.copyWith(color: ink),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// A tag pointing to the start side, with a hole near the point.
class _TagClipper extends CustomClipper<Path> {
  _TagClipper(this.isRtl);

  final bool isRtl;

  @override
  Path getClip(Size size) {
    final slope = size.height * 0.4;
    // Measured from the start side, whichever way the language reads.
    double at(double x) => isRtl ? size.width - x : x;
    final tag = Path()
      ..moveTo(at(slope), 0)
      ..lineTo(at(size.width - 6), 0)
      ..quadraticBezierTo(at(size.width), 0, at(size.width), 6)
      ..lineTo(at(size.width), size.height - 6)
      ..quadraticBezierTo(
          at(size.width), size.height, at(size.width - 6), size.height)
      ..lineTo(at(slope), size.height)
      ..lineTo(at(0), size.height / 2)
      ..close();
    final hole = Path()
      ..addOval(Rect.fromCircle(
        center: Offset(at(slope + 4), size.height / 2),
        radius: 3.5,
      ));
    return Path.combine(PathOperation.difference, tag, hole);
  }

  @override
  bool shouldReclip(_TagClipper old) => old.isRtl != isRtl;
}
