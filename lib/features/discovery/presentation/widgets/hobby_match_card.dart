// Owner: M3.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/hobby_look.dart';
import '../../../../core/widgets/hobby_patch.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../ai/data/models/hobby_answers.dart';
import '../../../ai/data/models/hobby_match.dart';
import '../../../community/presentation/screens/community_screen.dart';
import '../../../events/presentation/screens/event_details_screen.dart';
import '../../../events/presentation/widgets/event_card.dart';
import '../../../feed/presentation/widgets/listing_row.dart';
import '../../data/models/hobby.dart';
import '../providers/hobby_finder_provider.dart';
import '../screens/discovery_entry.dart';
import '../screens/hobby_guide_screen.dart';

/// One recommended hobby: why it fits, and where to go next in the app.
class HobbyMatchCard extends ConsumerWidget {
  /// Creates the card. [level] and [budget] go on to the kit planner.
  const HobbyMatchCard({
    super.key,
    required this.hobby,
    required this.match,
    required this.level,
    this.budget,
  });

  final Hobby hobby;
  final HobbyMatch match;
  final SkillLevel level;
  final double? budget;

  // Opens a page on top of the finder.
  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  // The guide, the community and the kit planner.
  Widget _buildLinks(BuildContext context, AppLocalizations l10n) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        ActionChip(
          avatar: const Icon(Icons.menu_book_outlined),
          label: Text(l10n.finderOpenGuide),
          onPressed: () => _open(context, HobbyGuideScreen(hobby: hobby)),
        ),
        ActionChip(
          avatar: const Icon(Icons.groups_outlined),
          label: Text(l10n.visitCommunity),
          onPressed: () => _open(context, CommunityScreen(hobbyId: hobby.id)),
        ),
        ActionChip(
          avatar: const Icon(Icons.auto_awesome),
          label: Text(l10n.plannerPlan),
          onPressed: () => openKitPlanner(
            context,
            hobbyId: hobby.id,
            level: level,
            budget: budget,
          ),
        ),
      ],
    );
  }

  // Real upcoming events, or a line that there are none.
  Widget _buildEvents(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final events = ref.watch(hobbyEventsProvider(hobby.id));
    final items = events.value ?? [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.finderNextEvents,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        if (events.isLoading)
          const Center(child: CircularProgressIndicator())
        else if (events.hasError)
          Text(l10n.somethingWentWrong)
        else if (items.isEmpty)
          Text(l10n.finderNoEvents),
        for (final event in items)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: EventCard(
              event: event,
              onTap: () => _open(
                context,
                EventDetailsScreen(eventId: event.id),
              ),
            ),
          ),
      ],
    );
  }

  /// Draws the reason, the first step, the links and the real content.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    const gap = SizedBox(height: AppSpacing.md);

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                HobbyPatch(look: hobbyLook(hobby.slug)),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(hobby.name(isArabic), style: text.headlineSmall),
                ),
              ],
            ),
            gap,
            Text(match.why, style: text.bodyLarge),
            if (match.firstStep.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(l10n.finderFirstStep, style: text.titleSmall),
              Text(match.firstStep),
            ],
            gap,
            _buildLinks(context, l10n),
            gap,
            _buildEvents(context, ref),
            const SizedBox(height: AppSpacing.sm),
            ListingRow(
              title: l10n.finderForSale,
              listings: ref.watch(hobbyListingsProvider(hobby.id)),
              emptyMessage: l10n.finderNoListings,
              heroGroup: 'match-${hobby.id}',
            ),
          ],
        ),
      ),
    );
  }
}
