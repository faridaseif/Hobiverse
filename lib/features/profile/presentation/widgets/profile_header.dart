// Owner: M4.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/hobby_look.dart';
import '../../../../core/widgets/pattern_box.dart';
import '../../../../core/widgets/stitches.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../community/presentation/providers/community_session_provider.dart';
import '../../../community/presentation/widgets/follow_counts.dart';
import '../../../community/presentation/widgets/member_clubs.dart';
import '../../../location/presentation/providers/location_providers.dart';
import '../../data/models/profile.dart';
import 'profile_avatar.dart';
import 'profile_stats_row.dart';

/// The white card with the photo, name, @username, governorate and bio.
class ProfileHeader extends ConsumerWidget {
  /// Creates the card for [profile].
  const ProfileHeader({super.key, required this.profile});

  final Profile profile;

  /// Draws the card.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final language = Localizations.localeOf(context).languageCode;
    var place = l10n.notSet;
    for (final g in ref.watch(governoratesProvider).value ?? []) {
      if (g.id == profile.governorateId) place = g.nameFor(language);
    }
    // The card wears the color of the member's first club.
    var look = hobbyLook('');
    final mine = ref.watch(memberHobbiesProvider(profile.id)).value ?? [];
    for (final hobby in ref.watch(communityHobbiesProvider).value ?? []) {
      if (mine.isNotEmpty && hobby.id == mine.first) {
        look = hobbyLook(hobby.slug);
      }
    }
    final bio = profile.bio?.trim() ?? '';

    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Padding(
                padding: const EdgeInsets.only(
                  bottom: AppSizes.profileAvatarRadius,
                ),
                child: SizedBox(
                  height: AppSizes.patchLarge,
                  width: double.infinity,
                  child: PatternBox(look: look),
                ),
              ),
              CircleAvatar(
                radius: AppSizes.profileAvatarRadius + AppSpacing.xs,
                backgroundColor: Theme.of(context).cardTheme.color,
                child: ProfileAvatar(
                  url: profile.avatarUrl,
                  name: profile.displayName,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                Text(
                  profile.displayName,
                  style: text.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                Text(
                  '@${profile.username}',
                  textDirection: TextDirection.ltr, // keeps the @ first
                  style: text.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: AppSizes.smallIcon,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(child: Text(place, style: text.bodyMedium)),
                  ],
                ),
                if (bio.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(bio, textAlign: TextAlign.center),
                ],
                FollowCounts(userId: profile.id),
                MemberClubs(userId: profile.id),
              ],
            ),
          ),
          SizedBox(
              width: double.infinity,
              child: Stitches(color: Theme.of(context).colorScheme.primary)),
          ProfileStatsRow(profile: profile),
        ],
      ),
    );
  }
}
