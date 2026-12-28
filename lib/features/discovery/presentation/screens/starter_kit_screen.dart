// Owner: M3.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/hobby.dart';
import '../../data/models/starter_kit.dart';
import '../providers/discovery_providers.dart';
import '../providers/starter_kit_provider.dart';
import 'discovery_entry.dart';
import '../widgets/ai_entry_card.dart';
import '../widgets/budget_field.dart';
import '../widgets/kit_result.dart';
import '../widgets/show_result.dart';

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
  final _formKey = GlobalKey<FormState>();
  final _resultStart = GlobalKey();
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
    showResult(_resultStart);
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
          BudgetField(controller: _budget),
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

    return [KitResult(kit: kit, hobbies: hobbies)];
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
      // Not a ListView: it would drop the form once it is scrolled away, and
      // trying again after an error still needs it.
      body = SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(
            l10n.starterKitIntro,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          _buildForm(l10n, hobbies.value!),
          const SizedBox(height: AppSpacing.md),
          AiEntryCard(
            title: l10n.plannerTitle,
            body: l10n.plannerBody,
            onTap: () => openKitPlanner(
              context,
              hobbyId: _hobbyId,
              budget: double.tryParse(_budget.text),
            ),
          ),
          SizedBox(key: _resultStart, height: AppSpacing.lg),
          ..._buildResult(l10n, hobbies.value!),
        ]),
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
