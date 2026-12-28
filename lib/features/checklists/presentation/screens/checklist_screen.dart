// Owner: M3.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../core/widgets/swipe_to_delete.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../discovery/presentation/widgets/discovery_format.dart';
import '../../data/models/checklist.dart';
import '../providers/checklists_provider.dart';
import '../widgets/checklist_item_tile.dart';
import '../widgets/item_sheet.dart';
import '../widgets/title_dialog.dart';

/// One checklist: progress, the estimated cost left and its items.
class ChecklistScreen extends ConsumerWidget {
  /// Creates the screen.
  const ChecklistScreen({super.key, required this.checklistId});

  final int checklistId;

  // Runs a change and says when it failed.
  Future<bool> _try(
      BuildContext context, Future<void> Function() change) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await change();
      return true;
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.somethingWentWrong)));
      return false;
    }
  }

  // Asks for a new item and adds it.
  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final lists = ref.read(checklistsProvider.notifier);
    final item = await askChecklistItem(context);
    if (item == null || !context.mounted) return;
    await _try(context, () => lists.saveItem(checklistId, item));
  }

  // Asks for a new title.
  Future<void> _rename(
      BuildContext context, WidgetRef ref, Checklist list) async {
    final lists = ref.read(checklistsProvider.notifier);
    final title = await askChecklistTitle(context, title: list.title);
    if (title == null || !context.mounted) return;
    await _try(context, () => lists.rename(checklistId, title));
  }

  // Asks, deletes the whole list and goes back.
  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final lists = ref.read(checklistsProvider.notifier);
    final navigator = Navigator.of(context);
    final question = AppLocalizations.of(context)!.checklistDeleteQuestion;
    if (!await askToDelete(context, question) || !context.mounted) return;
    if (await _try(context, () => lists.delete(checklistId))) navigator.pop();
  }

  // How much is done, and what the rest may cost.
  Widget _progress(BuildContext context, Checklist list) {
    final l10n = AppLocalizations.of(context)!;
    final texts = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.checklistProgress(list.doneCount, list.items.length),
              style: texts.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            LinearProgressIndicator(
              value: list.doneCount / list.items.length,
              backgroundColor:
                  Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            if (list.costLeft > 0) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.checklistCostLeft(formatEgp(l10n, list.costLeft)),
                style: texts.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Loading, error, not found, empty or the items.
  Widget _body(BuildContext context, WidgetRef ref, Checklist? list) {
    final l10n = AppLocalizations.of(context)!;
    final lists = ref.watch(checklistsProvider);
    if (lists.hasError && !lists.isLoading) {
      return ErrorState(onRetry: () => ref.invalidate(checklistsProvider));
    }
    if (lists.value == null) return const LoadingState();
    if (list == null) return EmptyState(message: l10n.checklistGone);
    if (list.items.isEmpty) {
      return EmptyState(
        icon: Icons.checklist_rounded,
        message: l10n.checklistEmpty,
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSizes.fabClearance,
      ),
      children: [
        _progress(context, list),
        for (final item in list.items)
          ChecklistItemTile(
            key: ValueKey(item.id),
            checklistId: checklistId,
            item: item,
          ),
      ],
    );
  }

  /// Draws the title bar, the items and the add button.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    Checklist? list;
    for (final one in ref.watch(checklistsProvider).value ?? <Checklist>[]) {
      if (one.id == checklistId) list = one;
    }
    final found = list;
    return Scaffold(
      appBar: AppBar(
        title: Text(found?.title ?? l10n.checklistsTitle),
        actions: [
          if (found != null) ...[
            IconButton(
              tooltip: l10n.checklistRename,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _rename(context, ref, found),
            ),
            IconButton(
              tooltip: l10n.checklistDelete,
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _delete(context, ref),
            ),
          ],
        ],
      ),
      floatingActionButton: found == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _add(context, ref),
              icon: const Icon(Icons.add),
              label: Text(l10n.checklistAddItem),
            ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.pageWidth),
          child: _body(context, ref, list),
        ),
      ),
    );
  }
}
