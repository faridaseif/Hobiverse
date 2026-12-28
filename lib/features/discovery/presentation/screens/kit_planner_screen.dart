// Owner: M3.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../core/widgets/page_width.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../ai/data/models/hobby_answers.dart';
import '../../../ai/presentation/widgets/shown_text.dart';
import '../../data/models/hobby.dart';
import '../providers/discovery_providers.dart';
import '../providers/kit_planner_provider.dart';
import '../widgets/budget_field.dart';
import '../widgets/kit_result.dart';
import '../widgets/level_and_preferences.dart';
import '../widgets/show_result.dart';

/// The AI kit planner: hobby, level, budget and taste in, a kit out.
class KitPlannerScreen extends ConsumerStatefulWidget {
  /// Creates the screen with what is known already filled in.
  const KitPlannerScreen({
    super.key,
    this.initialHobbyId,
    this.initialLevel = SkillLevel.beginner,
    this.initialBudget,
  });

  final String? initialHobbyId;
  final SkillLevel initialLevel;
  final double? initialBudget;

  /// Creates the state that holds the form.
  @override
  ConsumerState<KitPlannerScreen> createState() => _KitPlannerScreenState();
}

class _KitPlannerScreenState extends ConsumerState<KitPlannerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _resultStart = GlobalKey();
  final _budget = TextEditingController();
  final _preferences = TextEditingController();
  String? _hobbyId;
  late SkillLevel _level;

  @override
  void initState() {
    super.initState();
    _hobbyId = widget.initialHobbyId;
    _level = widget.initialLevel;
    _budget.text = (widget.initialBudget ?? 1000).toStringAsFixed(0);
  }

  @override
  void dispose() {
    _budget.dispose();
    _preferences.dispose();
    super.dispose();
  }

  // Checks the form and asks for the plan.
  Future<void> _plan() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    await ref.read(kitPlannerProvider.notifier).plan(
          hobbyId: _hobbyId!,
          level: _level,
          budget: double.parse(_budget.text),
          preferences: _preferences.text.trim(),
          language: Localizations.localeOf(context).languageCode,
        );
    showResult(_resultStart);
  }

  // The questions and the button.
  Widget _buildForm(AppLocalizations l10n, List<Hobby> hobbies) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    const gap = SizedBox(height: AppSpacing.md);
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<String>(
            initialValue: _hobbyId,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.kitHobby),
            items: [
              for (final hobby in hobbies)
                DropdownMenuItem(
                  value: hobby.id,
                  child: Text(hobby.name(isArabic)),
                ),
            ],
            validator: (value) => value == null ? l10n.kitHobbyRequired : null,
            onChanged: (value) => setState(() => _hobbyId = value),
          ),
          gap,
          LevelField(
            level: _level,
            onChanged: (level) => setState(() => _level = level),
          ),
          gap,
          BudgetField(controller: _budget),
          gap,
          PreferencesField(controller: _preferences),
          gap,
          AppButton(
            label: l10n.plannerPlan,
            icon: Icons.auto_awesome,
            isLoading: ref.watch(kitPlannerProvider).isLoading,
            onPressed: _plan,
          ),
        ],
      ),
    );
  }

  // The kit, or the loading or error state.
  Widget _buildResult(AppLocalizations l10n, List<Hobby> hobbies) {
    final result = ref.watch(kitPlannerProvider);
    if (result.isLoading) return const LoadingState();
    if (result.hasError) {
      return ErrorState(
        message: aiErrorText(l10n, result.error!),
        onRetry: _plan,
      );
    }
    if (result.value == null) return const SizedBox.shrink();
    return KitResult(kit: result.value!, hobbies: hobbies);
  }

  /// Draws the form with the kit below it.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hobbies = ref.watch(hobbiesProvider);
    Widget body;
    if (hobbies.hasError && !hobbies.isLoading) {
      body = ErrorState(onRetry: () => ref.invalidate(hobbiesProvider));
    } else if (hobbies.value == null) {
      body = const LoadingState();
    } else {
      body = SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.plannerBody),
            const SizedBox(height: AppSpacing.md),
            _buildForm(l10n, hobbies.value!),
            SizedBox(key: _resultStart, height: AppSpacing.lg),
            _buildResult(l10n, hobbies.value!),
          ],
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.plannerTitle)),
      body: PageWidth(child: body),
    );
  }
}
