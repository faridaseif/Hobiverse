// Owner: M2.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/hobby_image.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/community.dart';
import 'join_button.dart';

/// A rounded card with the hobby photo, name, counts and the join button.
class CommunityCard extends StatelessWidget {
  /// Creates the card.
  const CommunityCard({
    super.key,
    required this.community,
    required this.onTap,
    required this.onJoinTap,
    this.isBusy = false,
  });

  final Community community;
  final VoidCallback onTap;
  final VoidCallback onJoinTap;
  final bool isBusy;

  /// Draws the photo on top and the text and button below it.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: HobbyImage(
                path: 'assets/images/hobbies/${community.slug}.jpg',
                hobbySlug: community.slug,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    community.name(language),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  Text(
                    l10n.communityMemberCount(community.memberCount),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  SizedBox(
                    width: double.infinity,
                    child: JoinButton(
                      isJoined: community.isJoined,
                      isBusy: isBusy,
                      onPressed: onJoinTap,
                    ),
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
