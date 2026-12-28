import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_spacing.dart';

/// A heart and a count in a pill. The heart pops when you like something.
class LikePill extends StatelessWidget {
  /// Creates the pill, drawn in [ink].
  const LikePill({
    super.key,
    required this.isLiked,
    required this.count,
    required this.ink,
    required this.onTap,
    this.likedColor,
  });

  final bool isLiked;
  final int count;
  final Color ink;
  final Color? likedColor; // the filled heart, ink by default
  final VoidCallback? onTap;

  /// Draws the pill; it is filled once liked.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // A container, so screen readers find it apart from the card around it.
    return Semantics(
      container: true,
      child: Tooltip(
        message: isLiked ? l10n.communityUnlike : l10n.communityLike,
        child: Material(
          color: ink.withValues(alpha: isLiked ? 0.22 : 0.1),
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    switchInCurve: Curves.easeOutBack,
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: Icon(
                      isLiked
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      key: ValueKey(isLiked),
                      color: isLiked ? likedColor ?? ink : ink,
                      size: AppSizes.smallIcon,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Flexible(
                      child: Text(
                    l10n.communityLikeCount(count),
                    style: Theme.of(context)
                        .textTheme
                        .labelLarge!
                        .copyWith(color: ink),
                  )),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
