// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/text_direction.dart';
import '../../../ai/data/models/translated_text.dart';
import '../../../ai/presentation/widgets/shown_text.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/comment.dart';
import '../providers/community_session_provider.dart';
import '../screens/community_member_screen.dart';
import 'community_colors.dart';
import 'community_sizes.dart';
import 'person_avatar.dart';

/// One comment or reply, with its Reply button and actions menu.
/// Replies are pushed in from the start edge (right in Arabic).
class CommentTile extends ConsumerWidget {
  /// Creates the tile. Leave a callback null to hide that action.
  const CommentTile({
    super.key,
    required this.comment,
    this.onReply,
    this.onEdit,
    this.onDelete,
    this.onToggleBest,
    this.onReport,
  });

  final Comment comment;
  final VoidCallback? onReply; // top-level comments only
  final VoidCallback? onEdit; // your own comments only
  final VoidCallback? onDelete; // your own comments only
  final VoidCallback? onToggleBest; // the question's author only
  final VoidCallback? onReport; // other people's comments only

  /// Draws the avatar, name, time, best-answer label, text and buttons.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final name = ref.watch(memberNameProvider(comment.authorId));
    final days = DateTime.now().difference(comment.createdAt).inDays;
    final shown = ShownText.of(
      context,
      ref,
      type: TranslatedContent.comment,
      id: comment.id,
      body: comment.body,
    );
    final hasMenu = onEdit != null ||
        onDelete != null ||
        onToggleBest != null ||
        onReport != null;

    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: comment.isReply ? CommunitySizes.replyIndent : 0,
        bottom: AppSpacing.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tapping the avatar opens the author's community page.
          InkWell(
            customBorder: const CircleBorder(),
            onTap: () => openMemberPage(context, comment.authorId),
            child: PersonAvatar(
              userId: comment.authorId,
              name: name,
              radius: comment.isReply ? AppSizes.replyAvatar : null,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Container(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.xs,
                AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerLowest,
                // A speech bubble: the corner by the avatar is sharp.
                borderRadius: const BorderRadiusDirectional.only(
                  topStart: Radius.circular(AppSpacing.xs),
                  topEnd: Radius.circular(AppRadius.lg),
                  bottomStart: Radius.circular(AppRadius.lg),
                  bottomEnd: Radius.circular(AppRadius.lg),
                ),
                border: Border.all(
                  color: comment.isBestAnswer
                      ? CommunityColors.positive(context)
                      : Colors.transparent,
                  width: AppSizes.borderWidth,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                      child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: theme.textTheme.titleSmall),
                      Text(
                        l10n.postedAgo(days < 0 ? 0 : days),
                        style: theme.textTheme.bodySmall,
                      ),
                      if (comment.isBestAnswer)
                        Row(
                          children: [
                            Icon(
                              Icons.verified,
                              color: CommunityColors.positive(context),
                              size: AppSizes.smallIcon,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              l10n.communityBestAnswer,
                              style: theme.textTheme.labelMedium!.copyWith(
                                  color: CommunityColors.positive(context)),
                            ),
                          ],
                        ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        shown.body,
                        textDirection: directionOf(shown.body),
                        style: theme.textTheme.bodyMedium,
                      ),
                      TranslateButton(shown: shown),
                      if (onReply != null)
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton(
                            onPressed: onReply,
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                            ),
                            child: Text(l10n.communityReply),
                          ),
                        ),
                    ],
                  )),
                  if (hasMenu) _buildMenu(l10n),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Edit / Delete for your own comment, best answer for the question
  // author, Report for everyone else's comments.
  Widget _buildMenu(AppLocalizations l10n) {
    return PopupMenuButton<VoidCallback>(
      tooltip: l10n.communityMoreActions,
      icon: const Icon(Icons.more_vert),
      onSelected: (action) => action(),
      itemBuilder: (_) => [
        if (onToggleBest != null)
          PopupMenuItem(
            value: onToggleBest,
            child: Text(comment.isBestAnswer
                ? l10n.communityUnmarkBest
                : l10n.communityMarkBest),
          ),
        if (onEdit != null)
          PopupMenuItem(value: onEdit, child: Text(l10n.edit)),
        if (onDelete != null)
          PopupMenuItem(value: onDelete, child: Text(l10n.delete)),
        if (onReport != null)
          PopupMenuItem(value: onReport, child: Text(l10n.communityReport)),
      ],
    );
  }
}
