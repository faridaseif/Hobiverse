// Owner: M3.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/hobby_chip.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/hobby.dart';
import '../../data/models/starter_kit.dart';
import '../providers/discovery_providers.dart';
import '../providers/starter_kit_provider.dart';
import '../widgets/discovery_format.dart';
import '../widgets/kit_lines.dart';
import '../widgets/kit_summary_card.dart';
import '../widgets/save_kit_button.dart';

/// Starter kit: pick a hobby and a budget, get a kit of real listings.
class StarterKitScreen extends ConsumerStatefulWidget {
  /// Creates the screen, with [initialHobbyId] already picked if given.
  const StarterKitScreen({super.key, this.initialHobbyId});

  final String? initialHobbyId;

  /// Creates the state that holds the form.
  @override
  ConsumerState<StarterKitScreen> createState() => _StarterKitScreenState();
}

class _StarterKitScreenState extends ConsumerState<StarterKitScreen> {
  // Quick budgets to tap instead of typing, in EGP.
  static const _quickBudgets = [500, 1000, 2500, 5000, 15000];

  final _formKey = GlobalKey<FormState>();
  final _budget = TextEditingController(text: '1000');
  String? _hobbyId;

  @override
  void initState() {
    super.initState();
    _hobbyId = widget.initialHobbyId;
  }

  @override
  void dispose() {
    _budget.dispose();
    super.dispose();
  }

  // Checks the form, then builds the kit; failures show a SnackBar.
  Future<void> _build() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final messenger = ScaffoldMessenger.of(context);
    final message = AppLocalizations.of(context)!.somethingWentWrong;
    await ref
        .read(starterKitProvider.notifier)
        .buildKit(_hobbyId!, double.parse(_budget.text));
    if (ref.read(starterKitProvider).hasError) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  // The hobby menu, the budget field, quick budgets and the button.
  Widget _buildForm(AppLocalizations l10n, List<Hobby> hobbies) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final isBuilding = ref.watch(starterKitProvider).isLoading;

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
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: l10n.kitBudget,
            controller: _budget,
            icon: Icons.payments_outlined,
            onlyDigits: true,
            onChanged: (_) => setState(() {}),
            validator: (value) {
              final number = double.tryParse(value ?? '');
              if (number == null || number <= 0) return l10n.kitBudgetInvalid;
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final amount in _quickBudgets)
                HobbyChip(
                  label: formatEgp(l10n, amount.toDouble()),
                  selected: _budget.text == '$amount',
                  onSelected: (_) => setState(() => _budget.text = '$amount'),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: l10n.kitBuild,
            icon: Icons.auto_awesome,
            isLoading: isBuilding,
            onPressed: _build,
          ),
        ],
      ),
    );
  }

  // The built kit, or a hint, loading or error state.
  List<Widget> _buildResult(AppLocalizations l10n, List<Hobby> hobbies) {
    final result = ref.watch(starterKitProvider);
    if (result.isLoading) return const [LoadingState()];
    if (result.hasError) return [ErrorState(onRetry: _build)];
    final StarterKit? kit = result.value;
    if (kit == null) {
      return [
        EmptyState(
            icon: Icons.shopping_bag_outlined, message: l10n.kitStartHint),
      ];
    }
    if (kit.lines.isEmpty) {
      return [EmptyState(icon: Icons.menu_book, message: l10n.kitNoItems)];
    }

    final found = kit.found;
    final missing = kit.missing;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    var hobbyName = '';
    for (final hobby in hobbies) {
      if (hobby.id == kit.hobbyId) hobbyName = hobby.name(isArabic);
    }
    return [
      KitSummaryCard(kit: kit),
      const SizedBox(height: AppSpacing.lg),
      if (found.isEmpty)
        EmptyState(icon: Icons.search_off, message: l10n.kitNothingFits)
      else ...[
        SectionHeader(title: l10n.kitFound),
        const SizedBox(height: AppSpacing.sm),
        for (final line in found)
          FoundKitLine(key: ValueKey(line.listing!.id), line: line),
      ],
      if (missing.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.sm),
        SectionHeader(title: l10n.kitStillNeeded),
        const SizedBox(height: AppSpacing.sm),
        MissingKitLines(lines: missing),
      ],
      const SizedBox(height: AppSpacing.md),
      SaveKitButton(
        key: ObjectKey(kit),
        kit: kit,
        title: l10n.kitChecklistTitle(hobbyName),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hobbies = ref.watch(hobbiesProvider);

    Widget body;
    if (hobbies.hasError && !hobbies.isLoading) {
      body = ErrorState(onRetry: () => ref.invalidate(hobbiesProvider));
    } else if (hobbies.value == null) {
      body = const LoadingState();
    } else if (hobbies.value!.isEmpty) {
      body = EmptyState(message: l10n.noHobbies);
    } else {
      body = ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text(
            l10n.starterKitIntro,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          _buildForm(l10n, hobbies.value!),
          const SizedBox(height: AppSpacing.lg),
          ..._buildResult(l10n, hobbies.value!),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.starterKitTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.pageWidth),
          child: body,
        ),
      ),
    );
  }
}
