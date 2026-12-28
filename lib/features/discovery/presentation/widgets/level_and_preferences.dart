// Owner: M3.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/pill_switcher.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../ai/data/models/hobby_answers.dart';

/// The question about experience, used by the finder and the planner.
class LevelField extends StatelessWidget {
  /// Creates the question.
  const LevelField({super.key, required this.level, required this.onChanged});

  final SkillLevel level;
  final ValueChanged<SkillLevel> onChanged;

  /// Draws the title and the three choices.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.skillLevel, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: AppSpacing.sm),
        PillSwitcher(
          labels: [l10n.skillBeginner, l10n.skillSome, l10n.skillExperienced],
          selectedIndex: level.index,
          onSelected: (index) => onChanged(SkillLevel.values[index]),
        ),
      ],
    );
  }
}

/// Free text about what someone wants, with a note on where it goes.
class PreferencesField extends StatelessWidget {
  /// Creates the field.
  const PreferencesField({super.key, required this.controller});

  final TextEditingController controller;

  /// Draws the text field and the note.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: l10n.aiPreferences,
          controller: controller,
          maxLines: 3,
          validator: (value) =>
              (value ?? '').trim().length > HobbyAnswers.maxPreferences
                  ? l10n.aiPreferencesLong
                  : null,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(l10n.aiNotice, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
