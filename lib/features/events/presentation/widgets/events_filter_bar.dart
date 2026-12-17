// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/enums.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/pill_switcher.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../community/presentation/providers/community_session_provider.dart';
import '../providers/events_provider.dart';

/// All / Workshops / Meetups, then a hobby and a governorate dropdown.
class EventsFilterBar extends ConsumerWidget {
  /// Creates the filter bar.
  const EventsFilterBar({super.key});

  // The segments, in order. null means "All".
  static const _types = [null, EventType.workshop, EventType.meetup];

  // Changes one filter and keeps the others.
  Future<void> _set(
    WidgetRef ref, {
    required String? hobbyId,
    required int? governorateId,
    required EventType? type,
  }) async {
    try {
      await ref.read(eventsProvider.notifier).setFilters(
            hobbyId: hobbyId,
            governorateId: governorateId,
            type: type,
          );
    } catch (_) {
      // The list shows the error state.
    }
  }

  /// Draws the switcher and the two dropdowns.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final hobbies = ref.watch(communityHobbiesProvider).value ?? [];
    final places = ref.watch(communityGovernoratesProvider).value ?? [];
    ref.watch(eventsProvider); // rebuild when the filters change
    final events = ref.read(eventsProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PillSwitcher(
          labels: [l10n.eventsAll, l10n.eventsWorkshops, l10n.eventsMeetups],
          selectedIndex: _types.indexOf(events.type),
          onSelected: (index) => _set(
            ref,
            hobbyId: events.hobbyId,
            governorateId: events.governorateId,
            type: _types[index],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String?>(
                key: ValueKey('hobby-${events.hobbyId}'),
                initialValue: hobbies.isEmpty ? null : events.hobbyId,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.eventsHobby),
                items: [
                  DropdownMenuItem(
                      value: null, child: Text(l10n.eventsAnyHobby)),
                  for (final hobby in hobbies)
                    DropdownMenuItem(
                      value: hobby.id,
                      child: Text(isArabic ? hobby.nameAr : hobby.nameEn),
                    ),
                ],
                onChanged: (value) => _set(
                  ref,
                  hobbyId: value,
                  governorateId: events.governorateId,
                  type: events.type,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: DropdownButtonFormField<int?>(
                key: ValueKey('place-${events.governorateId}'),
                initialValue: places.isEmpty ? null : events.governorateId,
                isExpanded: true,
                menuMaxHeight: AppSizes.menuHeight,
                decoration: InputDecoration(labelText: l10n.governorate),
                items: [
                  DropdownMenuItem(
                      value: null, child: Text(l10n.eventsAllEgypt)),
                  for (final place in places)
                    DropdownMenuItem(
                      value: place.id,
                      child: Text(isArabic ? place.nameAr : place.nameEn),
                    ),
                ],
                onChanged: (value) => _set(
                  ref,
                  hobbyId: events.hobbyId,
                  governorateId: value,
                  type: events.type,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
