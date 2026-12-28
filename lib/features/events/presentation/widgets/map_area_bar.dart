// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../community/presentation/providers/community_session_provider.dart';
import '../../../location/presentation/widgets/location_error_text.dart';
import '../providers/events_map_provider.dart';

/// Where to look (a governorate or your location) and how far.
class MapAreaBar extends ConsumerStatefulWidget {
  /// Creates the bar.
  const MapAreaBar({super.key});

  /// The distances to choose from, in kilometres. null means any.
  static const distances = [null, 5, 10, 25, 50];

  /// Creates the state that remembers whether the phone is being asked.
  @override
  ConsumerState<MapAreaBar> createState() => _MapAreaBarState();
}

class _MapAreaBarState extends ConsumerState<MapAreaBar> {
  bool _locating = false;

  // Asks for the phone's position. Refusing is fine: the menu still works.
  Future<void> _useMyPosition() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _locating = true);
    try {
      await ref.read(mapAreaProvider.notifier).useMyPosition();
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(locationErrorText(l10n, error))),
      );
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  /// Draws the governorate menu, the location button and the distances.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final places = ref.watch(communityGovernoratesProvider).value ?? [];
    final area = ref.watch(mapAreaProvider);
    final notifier = ref.read(mapAreaProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<int?>(
                key: ValueKey('around-${area.governorateId}-${area.isMe}'),
                initialValue: places.isEmpty ? null : area.governorateId,
                isExpanded: true,
                menuMaxHeight: AppSizes.menuHeight,
                decoration: InputDecoration(labelText: l10n.mapAround),
                items: [
                  DropdownMenuItem(
                    value: null,
                    child: Text(
                      area.isMe ? l10n.mapMyLocation : l10n.eventsAllEgypt,
                    ),
                  ),
                  for (final place in places)
                    DropdownMenuItem(
                      value: place.id,
                      child: Text(isArabic ? place.nameAr : place.nameEn),
                    ),
                ],
                onChanged: notifier.setGovernorate,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            IconButton.filledTonal(
              style: IconButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.onSecondary,
              ),
              tooltip: l10n.useMyLocation,
              onPressed: _locating ? null : _useMyPosition,
              icon: _locating
                  ? const SizedBox.square(
                      dimension: AppSizes.spinner,
                      child: CircularProgressIndicator(
                        strokeWidth: AppSizes.spinnerStroke,
                      ),
                    )
                  : const Icon(Icons.my_location),
            ),
          ],
        ),
        // A distance needs a place to measure from.
        if (area.center != null) ...[
          const SizedBox(height: AppSpacing.sm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final km in MapAreaBar.distances)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      end: AppSpacing.sm,
                    ),
                    child: ChoiceChip(
                      label: Text(
                        km == null
                            ? l10n.mapAnyDistance
                            : l10n.mapWithin('$km'),
                      ),
                      selected: area.radiusKm == km,
                      onSelected: (_) => notifier.setRadius(km),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
