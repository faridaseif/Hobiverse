// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/enums.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/governorate_options_provider.dart';
import '../providers/listings_provider.dart';

/// Opens the price, type and governorate filters from the bottom.
void showFilterSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    showDragHandle: true,
    builder: (_) => const FilterSheet(),
  );
}

/// The filter form inside the bottom sheet.
class FilterSheet extends ConsumerStatefulWidget {
  /// Creates the filter form.
  const FilterSheet({super.key});

  /// Creates the state that holds the picked values.
  @override
  ConsumerState<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<FilterSheet> {
  final _formKey = GlobalKey<FormState>();
  final _price = TextEditingController();
  ListingType? _type;
  int? _governorateId;

  // Start with the filters already in use.
  @override
  void initState() {
    super.initState();
    final listings = ref.read(listingsProvider.notifier);
    final maxPrice = listings.maxPrice;
    if (maxPrice != null) _price.text = maxPrice.toStringAsFixed(0);
    _type = listings.type;
    _governorateId = listings.governorateId;
  }

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  // Closes the sheet and reloads with these filters.
  Future<void> _apply(double? maxPrice, ListingType? type, int? place) async {
    final listings = ref.read(listingsProvider.notifier);
    Navigator.pop(context);
    try {
      await listings.setFilters(
        hobbyId: listings.hobbyId,
        searchText: listings.searchText,
        maxPrice: maxPrice,
        type: type,
        governorateId: place,
      );
    } catch (_) {
      // The grid shows the error.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final governorates = ref.watch(governorateOptionsProvider).value ?? [];
    const gap = SizedBox(height: AppSpacing.md);

    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        bottom: AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.filters, style: Theme.of(context).textTheme.titleLarge),
            gap,
            Text(l10n.maxPrice),
            const SizedBox(height: AppSpacing.xs),
            TextFormField(
              controller: _price,
              keyboardType: TextInputType.number,
              validator: (value) {
                final text = (value ?? '').trim();
                if (text.isEmpty) return null;
                final number = double.tryParse(text);
                if (number == null || number < 0) return l10n.invalidPrice;
                return null;
              },
            ),
            gap,
            Text(l10n.listingType),
            const SizedBox(height: AppSpacing.xs),
            DropdownButtonFormField<ListingType?>(
              initialValue: _type,
              items: [
                DropdownMenuItem(value: null, child: Text(l10n.anyOption)),
                DropdownMenuItem(
                  value: ListingType.sell,
                  child: Text(l10n.typeSell),
                ),
                DropdownMenuItem(
                  value: ListingType.swap,
                  child: Text(l10n.priceSwap),
                ),
                DropdownMenuItem(
                  value: ListingType.giveaway,
                  child: Text(l10n.priceFree),
                ),
              ],
              onChanged: (value) => _type = value,
            ),
            gap,
            Text(l10n.governorate),
            const SizedBox(height: AppSpacing.xs),
            DropdownButtonFormField<int?>(
              // The key redraws the field once the governorates have loaded.
              key: ValueKey(governorates.length),
              initialValue: governorates.isEmpty ? null : _governorateId,
              isExpanded: true,
              menuMaxHeight: AppSizes.menuHeight,
              items: [
                DropdownMenuItem(value: null, child: Text(l10n.anyOption)),
                for (final place in governorates)
                  DropdownMenuItem(
                    value: place.id,
                    child: Text(isArabic ? place.nameAr : place.nameEn),
                  ),
              ],
              onChanged: (value) => _governorateId = value,
            ),
            gap,
            AppButton(
              label: l10n.applyFilters,
              onPressed: () {
                if (!_formKey.currentState!.validate()) return;
                _apply(
                  double.tryParse(_price.text.trim()),
                  _type,
                  _governorateId,
                );
              },
            ),
            TextButton(
              onPressed: () => _apply(null, null, null),
              child: Text(l10n.clearFilters),
            ),
          ],
        ),
      ),
    );
  }
}
