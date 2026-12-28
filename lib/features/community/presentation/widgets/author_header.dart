// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/community_session_provider.dart';
import '../screens/community_member_screen.dart';
import 'person_avatar.dart';

/// The author's avatar, name and "Posted … ago", with an optional widget
/// at the end. Tapping the author opens their community page.
class AuthorHeader extends ConsumerWidget {
  /// Creates the header for [authorId].
  const AuthorHeader({
    super.key,
    required this.authorId,
    required this.createdAt,
    this.trailing,
  });

  final String authorId;
  final DateTime createdAt;
  final Widget? trailing;

  /// Draws the tappable author and the trailing widget.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final name = ref.watch(memberNameProvider(authorId));
    final days = DateTime.now().difference(createdAt).inDays;

    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.md),
              onTap: () => openMemberPage(context, authorId),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PersonAvatar(name: name),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: theme.textTheme.titleSmall),
                        Text(
                          l10n.postedAgo(days < 0 ? 0 : days),
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}
