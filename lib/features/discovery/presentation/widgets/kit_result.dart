// Owner: M3.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/hobby.dart';
import '../../data/models/starter_kit.dart';
import 'discovery_format.dart';
import 'kit_lines.dart';
import 'kit_summary_card.dart';
import 'save_kit_button.dart';

/// A finished kit: the budget, what was found, what is missing and the
/// button that saves it as a checklist.
class KitResult extends StatelessWidget {
  /// Creates the result. [hobbies] gives the kit its name.
  const KitResult({super.key, required this.kit, required this.hobbies});

  final StarterKit kit;
  final List<Hobby> hobbies;

  // The advice, the estimated cost and what the prices mean.
  List<Widget> _buildPlan(BuildContext context, AppLocalizations l10n) {
    final text = Theme.of(context).textTheme;
    return [
      if (kit.advice.isNotEmpty) ...[
        Text(kit.advice, style: text.bodyLarge),
        const SizedBox(height: AppSpacing.sm),
      ],
      Text(
        l10n.plannerEssentialCost(formatEgp(l10n, kit.essentialEstimate)),
        style: text.titleSmall,
      ),
      const SizedBox(height: AppSpacing.xs),
      Text('${l10n.aiMadeBy} ${l10n.plannerEstimates}', style: text.bodySmall),
      const SizedBox(height: AppSpacing.md),
    ];
  }

  /// Draws the parts from top to bottom.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    var hobbyName = '';
    for (final hobby in hobbies) {
      if (hobby.id == kit.hobbyId) hobbyName = hobby.name(isArabic);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (kit.isPlanned) ..._buildPlan(context, l10n),
        KitSummaryCard(kit: kit),
        const SizedBox(height: AppSpacing.lg),
        if (kit.found.isEmpty)
          EmptyState(icon: Icons.search_off, message: l10n.kitNothingFits)
        else ...[
          SectionHeader(title: l10n.kitFound),
          const SizedBox(height: AppSpacing.sm),
          for (final line in kit.found)
            FoundKitLine(key: ValueKey(line.listing!.id), line: line),
        ],
        if (kit.missing.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          SectionHeader(title: l10n.kitStillNeeded),
          const SizedBox(height: AppSpacing.sm),
          MissingKitLines(lines: kit.missing, isPlanned: kit.isPlanned),
        ],
        const SizedBox(height: AppSpacing.md),
        SaveKitButton(
          key: ObjectKey(kit),
          kit: kit,
          title: l10n.kitChecklistTitle(hobbyName),
        ),
      ],
    );
  }
}
