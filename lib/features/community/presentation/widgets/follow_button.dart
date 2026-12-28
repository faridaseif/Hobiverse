// Owner: M2. Other members can drop this into a profile page.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import 'community_colors.dart';
import '../providers/community_session_provider.dart';
import '../providers/follow_providers.dart';
import 'community_messages.dart';

/// "Follow" (terracotta) or "Following" (outlined with a check).
/// Hidden on your own page, since nobody can follow themselves.
class FollowButton extends ConsumerStatefulWidget {
  /// Creates the button for the person with [userId].
  const FollowButton({super.key, required this.userId});

  final String userId;

  /// Creates the state that remembers if the button is working.
  @override
  ConsumerState<FollowButton> createState() => _FollowButtonState();
}

class _FollowButtonState extends ConsumerState<FollowButton> {
  bool _busy = false;

  // Follows or unfollows, then says what happened.
  Future<void> _toggle(bool wasFollowing, String name) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    try {
      await ref
          .read(followStatsProvider(widget.userId).notifier)
          .toggleFollow();
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(
        content: Text(wasFollowing
            ? l10n.communityUnfollowed(name)
            : l10n.communityNowFollowing(name)),
      ));
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(communityErrorMessage(l10n, error))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Draws the button for the current follow state.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final me = ref.watch(communityCurrentUserProvider);
    if (me.isEmpty || me == widget.userId) return const SizedBox.shrink();

    final stats = ref.watch(followStatsProvider(widget.userId)).value;
    final following = stats?.isFollowedByMe ?? false;
    final name = ref.watch(memberNameProvider(widget.userId));
    // Disabled until the state is known, and while saving.
    final onTap =
        stats == null || _busy ? null : () => _toggle(following, name);
    const spinner = SizedBox.square(
      dimension: AppSizes.spinner,
      child: CircularProgressIndicator(strokeWidth: AppSizes.spinnerStroke),
    );

    if (following) {
      return OutlinedButton.icon(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: CommunityColors.positive(context),
          side: BorderSide(color: CommunityColors.positive(context)),
          shape: const StadiumBorder(),
        ),
        icon:
            _busy ? spinner : const Icon(Icons.check, size: AppSizes.smallIcon),
        label: Text(l10n.communityFollowing),
      );
    }
    return FilledButton.icon(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.terracottaDark,
        foregroundColor: AppColors.white,
        shape: const StadiumBorder(),
      ),
      icon: _busy
          ? spinner
          : const Icon(Icons.person_add_alt, size: AppSizes.smallIcon),
      label: Text(l10n.follow),
    );
  }
}
