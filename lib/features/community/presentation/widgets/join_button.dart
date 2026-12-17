// Owner: M2.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import 'community_colors.dart';

/// "Join" (terracotta) or "Joined" (outlined with a check).
/// Shows a spinner and ignores taps while [isBusy].
class JoinButton extends StatelessWidget {
  /// Creates the button.
  const JoinButton({
    super.key,
    required this.isJoined,
    required this.onPressed,
    this.isBusy = false,
  });

  final bool isJoined;
  final VoidCallback onPressed;
  final bool isBusy;

  /// Draws the button for the current membership.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final onTap = isBusy ? null : onPressed;
    const spinner = SizedBox.square(
      dimension: AppSizes.spinner,
      child: CircularProgressIndicator(strokeWidth: AppSizes.spinnerStroke),
    );

    if (isJoined) {
      return OutlinedButton.icon(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: CommunityColors.positive(context),
          side: BorderSide(color: CommunityColors.positive(context)),
          shape: const StadiumBorder(),
        ),
        icon: isBusy
            ? spinner
            : const Icon(Icons.check, size: AppSizes.smallIcon),
        label: Text(l10n.communityJoined),
      );
    }
    return FilledButton.icon(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.terracottaDark,
        foregroundColor: AppColors.white,
        shape: const StadiumBorder(),
      ),
      icon: isBusy ? spinner : const Icon(Icons.add, size: AppSizes.smallIcon),
      label: Text(l10n.communityJoin),
    );
  }
}
