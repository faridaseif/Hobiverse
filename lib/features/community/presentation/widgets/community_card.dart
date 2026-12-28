// Owner: M2.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/hobby_look.dart';
import '../../../../core/widgets/hobby_image.dart';
import '../../../../core/widgets/hobby_patch.dart';
import '../../../../core/widgets/pattern_box.dart';
import '../../../../core/widgets/tap_scale.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/community.dart';
import 'join_button.dart';

/// A hobby club: its photo, patch, name, size and the join button, all in the
/// club's own color.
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

  /// Draws the photo with the patch over its edge, and the club's color below.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final language = Localizations.localeOf(context).languageCode;
    final look = hobbyLook(community.slug);

    return Card(
      margin: EdgeInsets.zero,
      child: TapScale(
        onTap: onTap,
        child: PatternBox(
          look: look,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  clipBehavior: Clip.none,
                  children: [
                    HobbyImage(
                      path: 'assets/images/hobbies/${community.slug}.jpg',
                      hobbySlug: community.slug,
                    ),
                    PositionedDirectional(
                      bottom: -AppSizes.patchSmall / 2,
                      end: AppSpacing.sm,
                      child: HobbyPatch(look: look, size: AppSizes.patchSmall),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.sm + AppSpacing.xs),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        end: AppSizes.patchSmall,
                      ),
                      // Long names shrink instead of being cut.
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          community.name(language),
                          style: text.titleLarge!.copyWith(color: look.ink),
                        ),
                      ),
                    ),
                    Text(
                      l10n.communityMemberCount(community.memberCount),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall!.copyWith(color: look.ink),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    SizedBox(
                      width: double.infinity,
                      child: JoinButton(
                        isJoined: community.isJoined,
                        isBusy: isBusy,
                        onPressed: onJoinTap,
                        look: look,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
