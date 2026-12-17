// Owner: M4.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/profile.dart';
import '../providers/profile_providers.dart';

/// Three small cards: listings, rating and the year the user joined.
/// Shows "–" while the numbers load or if they fail.
class ProfileStatsRow extends ConsumerWidget {
  /// Creates the row for [profile].
  const ProfileStatsRow({super.key, required this.profile});

  final Profile profile;

  // One card: a big value over a small label.
  Widget _stat(BuildContext context, String value, String label) {
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.md,
            horizontal: AppSpacing.xs,
          ),
          child: Column(
            children: [
              Text(value, style: text.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(
                label,
                style: text.bodySmall,
                textAlign: TextAlign.center,
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Draws the three cards.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final stats = ref.watch(profileStatsProvider).value;
    final number = intl.NumberFormat.decimalPattern(l10n.localeName);
    final rating = stats?.averageRating;

    return Row(
      children: [
        _stat(
          context,
          stats == null ? '–' : number.format(stats.listingCount),
          l10n.statListings,
        ),
        _stat(
          context,
          rating == null ? '–' : '${rating.toStringAsFixed(1)} ★',
          stats == null ? l10n.statRating : l10n.statReviews(stats.reviewCount),
        ),
        _stat(
          context,
          intl.DateFormat.y(l10n.localeName).format(profile.createdAt),
          l10n.memberSince,
        ),
      ],
    );
  }
}
