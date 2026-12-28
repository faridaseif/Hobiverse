// Owner: M3.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/hobby_chip.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../core/widgets/page_width.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../ai/data/models/hobby_answers.dart';
import '../../../ai/presentation/widgets/shown_text.dart';
import '../providers/discovery_providers.dart';
import '../providers/hobby_finder_provider.dart';
import '../widgets/budget_field.dart';
import '../widgets/hobby_match_card.dart';
import '../widgets/level_and_preferences.dart';
import '../widgets/show_result.dart';

/// Five questions, then up to three hobbies that fit, each linked to its
/// guide, community, events, marketplace items and the kit planner.
class HobbyFinderScreen extends ConsumerStatefulWidget {
  /// Creates the screen.
  const HobbyFinderScreen({super.key});

  /// Creates the state that holds the answers.
  @override
  ConsumerState<HobbyFinderScreen> createState() => _HobbyFinderScreenState();
}

class _HobbyFinderScreenState extends ConsumerState<HobbyFinderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _resultStart = GlobalKey();
  final _budget = TextEditingController(text: '1000');
  final _preferences = TextEditingController();
  final _interests = <int>{}; // positions in _interestNames
  SkillLevel _level = SkillLevel.beginner;
  double _hours = 3;
  bool _showMissing = false; // "Pick at least one"

  @override
  void dispose() {
    _budget.dispose();
    _preferences.dispose();
    super.dispose();
  }

  // What someone can enjoy, in the app's language.
  List<String> _interestNames(AppLocalizations l10n) => [
        l10n.finderHands,
        l10n.finderOutdoors,
        l10n.finderCalm,
        l10n.finderPeople,
        l10n.finderActive,
        l10n.finderTech,
        l10n.finderMusic,
        l10n.finderArt,
        l10n.finderFood,
        l10n.finderPuzzles,
      ];

  // Checks the answers and asks for recommendations.
  Future<void> _find() async {
    setState(() => _showMissing = _interests.isEmpty);
    if (!_formKey.currentState!.validate() || _showMissing) return;
    FocusScope.of(context).unfocus();
    final names = _interestNames(AppLocalizations.of(context)!);
    await ref.read(hobbyFinderProvider.notifier).find(
          HobbyAnswers(
            interests: [for (final index in _interests) names[index]],
            level: _level,
            budget: double.parse(_budget.text),
            hours: _hours.round(),
            preferences: _preferences.text.trim(),
          ),
          Localizations.localeOf(context).languageCode,
        );
    showResult(_resultStart);
  }

  // The chips for the first question.
  List<Widget> _buildInterests(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final names = _interestNames(l10n);
    return [
      Text(l10n.finderInterests, style: theme.textTheme.titleSmall),
      const SizedBox(height: AppSpacing.sm),
      Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          for (var i = 0; i < names.length; i++)
            HobbyChip(
              label: names[i],
              selected: _interests.contains(i),
              onSelected: (selected) => setState(
                () => selected ? _interests.add(i) : _interests.remove(i),
              ),
            ),
        ],
      ),
      if (_showMissing && _interests.isEmpty)
        Text(
          l10n.finderInterestsRequired,
          style: theme.textTheme.bodySmall!
              .copyWith(color: theme.colorScheme.error),
        ),
    ];
  }

  // All the questions and the button.
  Widget _buildForm(AppLocalizations l10n) {
    const gap = SizedBox(height: AppSpacing.md);
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ..._buildInterests(l10n),
          gap,
          LevelField(
            level: _level,
            onChanged: (level) => setState(() => _level = level),
          ),
          gap,
          BudgetField(controller: _budget),
          gap,
          Text(
            '${l10n.finderHours}: ${l10n.finderHoursCount(_hours.round())}',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          Slider(
            value: _hours,
            min: 1,
            max: 20,
            divisions: 19,
            onChanged: (value) => setState(() => _hours = value),
          ),
          PreferencesField(controller: _preferences),
          gap,
          AppButton(
            label: l10n.finderFind,
            icon: Icons.auto_awesome,
            isLoading: ref.watch(hobbyFinderProvider).isLoading,
            onPressed: _find,
          ),
        ],
      ),
    );
  }

  // The recommendations, or the loading or error state.
  List<Widget> _buildResult(AppLocalizations l10n) {
    final result = ref.watch(hobbyFinderProvider);
    final hobbies = ref.watch(hobbiesProvider);
    if (result.isLoading) return const [LoadingState()];
    if (result.hasError) {
      return [
        ErrorState(message: aiErrorText(l10n, result.error!), onRetry: _find),
      ];
    }
    final matches = result.value;
    if (matches == null) return const [];
    if (hobbies.hasError && !hobbies.isLoading) {
      return [ErrorState(onRetry: () => ref.invalidate(hobbiesProvider))];
    }
    return [
      SectionHeader(title: l10n.finderResults),
      Text(l10n.aiMadeBy, style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: AppSpacing.md),
      for (final match in matches)
        for (final hobby in hobbies.value ?? [])
          if (hobby.id == match.hobbyId)
            HobbyMatchCard(
              key: ValueKey(hobby.id),
              hobby: hobby,
              match: match,
              level: _level,
              budget: double.tryParse(_budget.text),
            ),
    ];
  }

  /// Draws the questions with the recommendations below them.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.finderTitle)),
      body: PageWidth(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildForm(l10n),
              SizedBox(key: _resultStart, height: AppSpacing.lg),
              ..._buildResult(l10n),
            ],
          ),
        ),
      ),
    );
  }
}
