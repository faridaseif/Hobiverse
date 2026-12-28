// Owner: M3.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/swipe_to_delete.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../discovery/presentation/widgets/discovery_format.dart';
import '../../../marketplace/presentation/providers/marketplace_repository_provider.dart';
import '../../../marketplace/presentation/screens/listing_details_screen.dart';
import '../../data/models/checklist_item.dart';
import '../providers/checklists_provider.dart';
import 'item_sheet.dart';

/// One item: a checkbox, its name and estimate, the listing that matched it and
/// a menu to edit or delete it. It can also be swiped away.
class ChecklistItemTile extends ConsumerWidget {
  /// Creates the row for [item] of the list [checklistId].
  const ChecklistItemTile({
    super.key,
    required this.checklistId,
    required this.item,
  });

  final int checklistId;
  final ChecklistItem item;

  // Runs a change and says when it failed.
  Future<void> _try(
      BuildContext context, Future<void> Function() change) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await change();
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.somethingWentWrong)));
    }
  }

  // Opens the form, then saves the new version.
  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final lists = ref.read(checklistsProvider.notifier);
    final changed = await askChecklistItem(context, item: item);
    if (changed == null || !context.mounted) return;
    await _try(context, () => lists.saveItem(checklistId, changed));
  }

  // Asks, then deletes the item.
  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final lists = ref.read(checklistsProvider.notifier);
    final question = AppLocalizations.of(context)!.checklistDeleteItem;
    if (!await askToDelete(context, question) || !context.mounted) return;
    await _try(context, () => lists.deleteItem(checklistId, item.id!));
  }

  // Opens the real listing, which may have been sold or deleted since.
  Future<void> _openListing(BuildContext context, WidgetRef ref) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final gone = AppLocalizations.of(context)!.listingGone;
    await _try(context, () async {
      final listing = await ref
          .read(marketplaceRepositoryProvider)
          .getListingById(item.listingId!);
      if (listing == null) {
        messenger.showSnackBar(SnackBar(content: Text(gone)));
        return;
      }
      navigator.push(MaterialPageRoute(
        builder: (_) => ListingDetailsScreen(listing: listing),
      ));
    });
  }

  /// Draws the row.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final lists = ref.read(checklistsProvider.notifier);
    final price = item.estPrice;
    return SwipeToDelete(
      key: ValueKey(item.id),
      question: l10n.checklistDeleteItem,
      onDeleted: () =>
          _try(context, () => lists.deleteItem(checklistId, item.id!)),
      child: ListTile(
        contentPadding: const EdgeInsetsDirectional.only(start: AppSpacing.sm),
        leading: Checkbox(
          value: item.done,
          semanticLabel: item.name,
          onChanged: (value) => _try(
            context,
            () => lists.saveItem(checklistId, item.withDone(value ?? false)),
          ),
        ),
        title: Text(
          item.name,
          style: item.done
              ? const TextStyle(decoration: TextDecoration.lineThrough)
              : null,
        ),
        subtitle: Text([
          item.essential ? l10n.essential : l10n.niceToHave,
          if (price != null) l10n.aboutPrice(formatEgp(l10n, price)),
        ].join(' · ')),
        onTap: () => _edit(context, ref),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (item.listingId != null)
              IconButton(
                tooltip: l10n.checklistOpenListing,
                icon: const Icon(Icons.storefront_outlined),
                onPressed: () => _openListing(context, ref),
              ),
            IconButton(
              tooltip: l10n.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _delete(context, ref),
            ),
          ],
        ),
      ),
    );
  }
}
