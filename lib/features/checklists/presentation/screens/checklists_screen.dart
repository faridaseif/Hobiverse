// Owner: M3.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../core/widgets/swipe_to_delete.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/checklist.dart';
import '../providers/checklists_provider.dart';
import '../widgets/title_dialog.dart';
import 'checklist_screen.dart';

/// Opens your checklists.
void openChecklists(BuildContext context) {
  Navigator.push(
      context, MaterialPageRoute(builder: (_) => const ChecklistsScreen()));
}

/// All your lists of materials and tools, with how far you are.
class ChecklistsScreen extends ConsumerWidget {
  /// Creates the screen.
  const ChecklistsScreen({super.key});

  // Opens one list.
  void _open(NavigatorState navigator, int id) {
    navigator.push(MaterialPageRoute(
      builder: (_) => ChecklistScreen(checklistId: id),
    ));
  }

  // Asks for a title, then makes an empty list and opens it.
  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final lists = ref.read(checklistsProvider.notifier);
    final title = await askChecklistTitle(context);
    if (title == null) return;
    try {
      _open(navigator, await lists.create(title));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.somethingWentWrong)));
    }
  }

  // Deletes a list; the swipe already asked.
  Future<void> _delete(BuildContext context, WidgetRef ref, int id) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(checklistsProvider.notifier).delete(id);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.somethingWentWrong)));
      ref.invalidate(checklistsProvider);
    }
  }

  // One list with its progress.
  Widget _tile(BuildContext context, WidgetRef ref, Checklist list) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: SwipeToDelete(
        key: ValueKey(list.id),
        question: l10n.checklistDeleteQuestion,
        onDeleted: () => _delete(context, ref, list.id!),
        child: Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            leading: const Icon(Icons.checklist_rounded),
            title:
                Text(list.title, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(
              l10n.checklistProgress(list.doneCount, list.items.length),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(Navigator.of(context), list.id!),
          ),
        ),
      ),
    );
  }

  // Loading, error, empty or the lists.
  Widget _body(BuildContext context, WidgetRef ref) {
    final lists = ref.watch(checklistsProvider);
    if (lists.hasError && !lists.isLoading) {
      return ErrorState(onRetry: () => ref.invalidate(checklistsProvider));
    }
    final items = lists.value;
    if (items == null) return const LoadingState();
    if (items.isEmpty) {
      return EmptyState(
        icon: Icons.checklist_rounded,
        message: AppLocalizations.of(context)!.checklistsEmpty,
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSizes.fabClearance,
      ),
      itemCount: items.length,
      itemBuilder: (_, index) => _tile(context, ref, items[index]),
    );
  }

  /// Draws the title bar, the lists and the button for a new one.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.checklistsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _create(context, ref),
        icon: const Icon(Icons.add),
        label: Text(l10n.checklistNew),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.pageWidth),
          child: _body(context, ref),
        ),
      ),
    );
  }
}
