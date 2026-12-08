// Owner: M1.
import 'package:material_ui/material_ui.dart';

import '../../../../../core/constants/enums.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../l10n/app_localizations.dart';
import '../details/details_helpers.dart';
import 'form_section.dart';

/// New, Like new, Good or Fair; one must be picked.
class ConditionField extends StatelessWidget {
  /// Creates the field.
  const ConditionField({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final ListingCondition? selected;
  final ValueChanged<ListingCondition> onSelected;

  /// Draws the chips; the picked one is sage.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final surface = Theme.of(context).colorScheme.surface;

    return FormField<ListingCondition>(
      initialValue: selected,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (_) => selected == null ? l10n.conditionRequired : null,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              for (final value in ListingCondition.values)
                ChoiceChip(
                  label: Text(
                    value == ListingCondition.brandNew
                        ? l10n.conditionNew
                        : conditionText(l10n, value),
                  ),
                  color: WidgetStatePropertyAll(
                    value == selected ? AppColors.sage : surface,
                  ),
                  selected: value == selected,
                  onSelected: (_) {
                    onSelected(value);
                    field.didChange(value);
                  },
                ),
            ],
          ),
          FieldError(field.errorText),
        ],
      ),
    );
  }
}
