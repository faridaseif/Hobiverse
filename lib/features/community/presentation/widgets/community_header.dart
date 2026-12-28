// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/hobby_look.dart';
import '../../../../core/widgets/hobby_patch.dart';
import '../../../../core/widgets/pattern_box.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/community.dart';
import '../providers/community_details_provider.dart';
import 'community_messages.dart';
import 'join_button.dart';

/// The top of a club's page: photo, name, counts and the join button.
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

  /// Draws the photo patch, the counts and the button on the club's color.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final community = widget.community;
    final look = hobbyLook(community.slug);

    return PatternBox(
      look: look,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.md,
        ),
        child: Row(
          children: [
            PhotoPatch(slug: community.slug, size: AppSizes.patchLarge),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    community
                        .name(Localizations.localeOf(context).languageCode),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.headlineMedium!.copyWith(color: look.ink),
                  ),
                  Wrap(
                    spacing: AppSpacing.md,
                    children: [
                      Text(
                        l10n.communityMemberCount(community.memberCount),
                        style: text.bodyMedium!.copyWith(color: look.ink),
                      ),
                      Text(
                        l10n.communityPostCount(community.postCount),
                        style: text.bodyMedium!.copyWith(color: look.ink),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  JoinButton(
                    isJoined: community.isJoined,
                    isBusy: _busy,
                    onPressed: _toggleJoin,
                    look: look,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
