// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/governorate_options_provider.dart';
import '../providers/nearby_listings_provider.dart';

/// Opens the governorate list from the bottom. By default it picks the browse
/// location; pass [selectedId] and [onSelected] to pick something else.
void showGovernorateSheet(
  BuildContext context, {
  int? selectedId,
  ValueChanged<int>? onSelected,
}) {
  showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    builder: (_) =>
        GovernorateSheet(selectedId: selectedId, onSelected: onSelected),
  );
}

/// The list of governorates; tapping one picks it.
class GovernorateSheet extends ConsumerWidget {
  /// Creates the list.
  const GovernorateSheet({super.key, this.selectedId, this.onSelected});

  final int? selectedId;
  final ValueChanged<int>? onSelected;

  /// Draws one row per governorate, with a tick on the picked one.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final places = ref.watch(governorateOptionsProvider).value ?? [];
    final current = selectedId ?? ref.watch(homeGovernorateProvider);

    return ListView.builder(
      itemCount: places.length,
      itemBuilder: (context, index) {
        final place = places[index];
        return ListTile(
          title: Text(isArabic ? place.nameAr : place.nameEn),
          trailing: place.id == current ? const Icon(Icons.check) : null,
          onTap: () {
            if (onSelected == null) {
              ref.read(homeGovernorateProvider.notifier).select(place.id);
            } else {
              onSelected!(place.id);
            }
            Navigator.pop(context);
          },
        );
      },
    );
  }
}
