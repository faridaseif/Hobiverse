// Owner: M1. What the form asks for depends on the listing type.
import 'package:material_ui/material_ui.dart';

import '../../../../../core/constants/enums.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../l10n/app_localizations.dart';
import 'form_section.dart';

/// Reads a price typed with Latin or Arabic digits; null if it is not one.
double? parsePrice(String text) {
  const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
  var value = text.trim().replaceAll('٫', '.');
  for (var i = 0; i < arabicDigits.length; i++) {
    value = value.replaceAll(arabicDigits[i], '$i');
  }
  return double.tryParse(value);
}

/// Price for a sale, "trade for" for a swap, a note for a giveaway.
class TypeFields extends StatelessWidget {
  /// Creates the section for [type].
  const TypeFields({
    super.key,
    required this.type,
    required this.price,
    required this.swapFor,
  });

  final ListingType type;
  final TextEditingController price;
  final TextEditingController swapFor;

  // The price must be above 0 and fit the database column.
  String? _checkPrice(AppLocalizations l10n, String? text) {
    final value = parsePrice(text ?? '');
    if (value != null && value >= 0.01 && value < 100000000) return null;
    return l10n.priceRequired;
  }

  /// Draws the section that matches the type.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    switch (type) {
      case ListingType.sell:
        return FormSection(
          key: const ValueKey('price'),
          label: l10n.priceLabel,
          child: TextFormField(
            key: const Key('priceField'),
            controller: price,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            autovalidateMode: AutovalidateMode.onUserInteraction,
            decoration: InputDecoration(
              // An icon, so "EGP" shows even while the field is empty.
              prefixIcon: Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: AppSpacing.lg,
                  end: AppSpacing.sm,
                ),
                child: Text(l10n.currency),
              ),
              prefixIconConstraints: const BoxConstraints(),
            ),
            validator: (text) => _checkPrice(l10n, text),
          ),
        );
      case ListingType.swap:
        return FormSection(
          key: const ValueKey('swap'),
          label: l10n.tradeForLabel,
          child: TextFormField(
            key: const Key('swapForField'),
            controller: swapFor,
            maxLength: FormSizes.textMax,
            minLines: 1,
            maxLines: 3,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            decoration: InputDecoration(
              hintText: l10n.tradeForHint,
              counterText: '',
            ),
            validator: (text) =>
                (text ?? '').trim().isEmpty ? l10n.tradeForRequired : null,
          ),
        );
      case ListingType.giveaway:
        return Container(
          key: const ValueKey('free'),
          margin: const EdgeInsets.only(bottom: AppSpacing.md),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.sage.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Row(
            children: [
              const Icon(Icons.volunteer_activism, color: AppColors.sage),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(l10n.freeInfo, style: theme.textTheme.bodyMedium),
              ),
            ],
          ),
        );
    }
  }
}
