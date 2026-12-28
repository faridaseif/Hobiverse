// Owner: M4.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../community/presentation/widgets/follow_counts.dart';
import '../../../location/presentation/providers/location_providers.dart';
import '../../data/models/profile.dart';
import 'profile_avatar.dart';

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
    final bio = profile.bio?.trim() ?? '';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            ProfileAvatar(url: profile.avatarUrl, name: profile.displayName),
            const SizedBox(height: AppSpacing.md),
            Text(
              profile.displayName,
              style: text.titleLarge,
              textAlign: TextAlign.center,
            ),
            Text('@${profile.username}', style: text.bodyMedium),
            const SizedBox(height: AppSpacing.sm),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.location_on_outlined,
                    size: AppSizes.smallIcon),
                const SizedBox(width: AppSpacing.xs),
                Flexible(child: Text(place, style: text.bodyMedium)),
              ],
            ),
            FollowCounts(userId: profile.id),
            if (bio.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Text(bio, textAlign: TextAlign.center),
            ],
          ],
        ),
      ),
    );
  }
}
