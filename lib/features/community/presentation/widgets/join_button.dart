// Owner: M2.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/hobby_look.dart';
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
    this.look,
  });

  final bool isJoined;
  final VoidCallback onPressed;
  final bool isBusy;
  final HobbyLook? look; // set it when the button sits on the club's color

  /// Draws the button for the current membership.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final onTap = isBusy ? null : onPressed;
    const spinner = SizedBox.square(
      dimension: AppSizes.spinner,
      child: CircularProgressIndicator(strokeWidth: AppSizes.spinnerStroke),
    );

    final ink = look?.ink;

    if (isJoined) {
      return OutlinedButton.icon(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, AppSizes.roundButton),
          foregroundColor: ink ?? CommunityColors.positive(context),
          side: BorderSide(color: ink ?? CommunityColors.positive(context)),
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
        minimumSize: const Size(0, AppSizes.roundButton),
        backgroundColor: ink ?? AppColors.terracottaDark,
        foregroundColor: look?.color ?? AppColors.white,
        shape: const StadiumBorder(),
      ),
      icon: isBusy ? spinner : const Icon(Icons.add, size: AppSizes.smallIcon),
      label: Text(l10n.communityJoin),
    );
  }
}
