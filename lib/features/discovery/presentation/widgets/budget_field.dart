// Owner: M3.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/hobby_chip.dart';
import '../../../../l10n/app_localizations.dart';
import 'discovery_format.dart';

/// A budget in EGP: type it, or tap one of the quick amounts.
class BudgetField extends StatelessWidget {
  /// Creates the field. [controller] holds the number.
  const BudgetField({super.key, required this.controller});

  final TextEditingController controller;

  static const _quickBudgets = [500, 1000, 2500, 5000, 15000];
  static const _highest = 1000000; // the same as in the Edge Function

  /// Draws the field and the chips, redrawn while typing.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: l10n.kitBudget,
          controller: controller,
          icon: Icons.payments_outlined,
          onlyDigits: true,
          validator: (value) {
            final number = double.tryParse(value ?? '');
            if (number == null || number <= 0 || number > _highest) {
              return l10n.kitBudgetInvalid;
            }
            return null;
          },
        ),
        const SizedBox(height: AppSpacing.sm),
        ListenableBuilder(
          listenable: controller,
          builder: (context, _) => Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final amount in _quickBudgets)
                HobbyChip(
                  label: formatEgp(l10n, amount.toDouble()),
                  selected: controller.text == '$amount',
                  onSelected: (_) => controller.text = '$amount',
                ),
            ],
          ),
        ),
      ],
    );
  }
}
