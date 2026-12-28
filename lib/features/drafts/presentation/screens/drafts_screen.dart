// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../core/widgets/swipe_to_delete.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../community/presentation/screens/create_post_screen.dart';
import '../../../events/presentation/screens/create_event_screen.dart';
import '../../../marketplace/presentation/screens/create_listing_screen.dart';
import '../../data/models/draft.dart';
import '../providers/drafts_provider.dart';

/// Opens the list of drafts.
void openDrafts(BuildContext context) {
  Navigator.push(
      context, MaterialPageRoute(builder: (_) => const DraftsScreen()));
}

/// Your unfinished posts, events and listings. Tap one to go on with it, or
/// swipe it away to delete it.
class DraftsScreen extends ConsumerWidget {
  /// Creates the screen.
  const DraftsScreen({super.key});

  // Loads the draft with its photos and opens the right form.
  Future<void> _resume(BuildContext context, WidgetRef ref, int id) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      final draft = await ref.read(draftsRepositoryProvider).getDraft(id);
      if (draft == null) return ref.invalidate(draftsProvider);
      navigator.push(MaterialPageRoute(builder: (_) => _formFor(draft)));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.somethingWentWrong)));
    }
  }

  // The form that made the draft, filled in again.
  Widget _formFor(Draft draft) {
    switch (draft.kind) {
      case DraftKind.post:
        return CreatePostScreen(
          hobbyId: draft.data['hobby_id'] as String,
          draft: draft,
        );
      case DraftKind.event:
        return CreateEventScreen(draft: draft);
      case DraftKind.listing:
        return CreateListingScreen(draft: draft);
    }
  }

  // Deletes the draft; the swipe already asked.
  Future<void> _delete(BuildContext context, WidgetRef ref, int id) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(draftsProvider.notifier).delete(id);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.somethingWentWrong)));
      ref.invalidate(draftsProvider);
    }
  }

  // One draft: its kind, title and when it was last changed.
  Widget _tile(BuildContext context, WidgetRef ref, Draft draft) {
    final l10n = AppLocalizations.of(context)!;
    final kinds = {
      DraftKind.post: (l10n.draftPost, Icons.forum_rounded),
      DraftKind.event: (l10n.draftEvent, Icons.event_rounded),
      DraftKind.listing: (l10n.draftListing, Icons.sell_rounded),
    };
    final (kind, icon) = kinds[draft.kind]!;
    final day =
        intl.DateFormat.yMMMd(l10n.localeName).add_jm().format(draft.updatedAt);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: SwipeToDelete(
        key: ValueKey(draft.id),
        question: l10n.draftDeleteQuestion,
        onDeleted: () => _delete(context, ref, draft.id!),
        child: Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            leading: Icon(icon),
            title: Text(
              draft.title.isEmpty ? l10n.draftUntitled : draft.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text('$kind · $day'),
            trailing: const Icon(Icons.edit_outlined),
            onTap: () => _resume(context, ref, draft.id!),
          ),
        ),
      ),
    );
  }

  // Loading, error, empty or the drafts.
  Widget _body(BuildContext context, WidgetRef ref) {
    final drafts = ref.watch(draftsProvider);
    if (drafts.hasError && !drafts.isLoading) {
      return ErrorState(onRetry: () => ref.invalidate(draftsProvider));
    }
    final items = drafts.value;
    if (items == null) return const LoadingState();
    if (items.isEmpty) {
      return EmptyState(
        icon: Icons.drafts_outlined,
        message: AppLocalizations.of(context)!.draftsEmpty,
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: items.length,
      itemBuilder: (_, index) => _tile(context, ref, items[index]),
    );
  }

  /// Draws the title bar and the list.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.draftsTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.pageWidth),
          child: _body(context, ref),
        ),
      ),
    );
  }
}
