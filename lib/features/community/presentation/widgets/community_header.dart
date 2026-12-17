// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/hobby_image.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/community.dart';
import '../providers/community_details_provider.dart';
import 'community_messages.dart';
import 'join_button.dart';

/// The hobby photo, member and post counts, and the join button.
class CommunityHeader extends ConsumerStatefulWidget {
  /// Creates the header for [community].
  const CommunityHeader({super.key, required this.community});

  final Community community;

  /// Creates the state that remembers if the button is working.
  @override
  ConsumerState<CommunityHeader> createState() => _CommunityHeaderState();
}

class _CommunityHeaderState extends ConsumerState<CommunityHeader> {
  bool _busy = false;

  // Joins or leaves, then says what happened.
  Future<void> _toggleJoin() async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    final community = widget.community;
    final name = community.name(Localizations.localeOf(context).languageCode);
    setState(() => _busy = true);
    try {
      await ref
          .read(communityDetailsProvider(community.hobbyId).notifier)
          .toggleJoin();
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(
        content: Text(community.isJoined
            ? l10n.communityLeftMessage(name)
            : l10n.communityJoinedMessage(name)),
      ));
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(communityErrorMessage(l10n, error))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Draws a short photo strip, then the counts and the button.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final community = widget.community;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: SizedBox.square(
              dimension: AppSizes.categoryTileWidth / 2,
              child: HobbyImage(
                path: 'assets/images/hobbies/${community.slug}.jpg',
                hobbySlug: community.slug,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.communityMemberCount(community.memberCount),
                  style: theme.textTheme.titleSmall,
                ),
                Text(
                  l10n.communityPostCount(community.postCount),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          JoinButton(
            isJoined: community.isJoined,
            isBusy: _busy,
            onPressed: _toggleJoin,
          ),
        ],
      ),
    );
  }
}
