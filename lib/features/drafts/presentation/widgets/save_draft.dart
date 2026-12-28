// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/models/draft.dart';
import '../providers/drafts_provider.dart';

/// Saves [draft] from a form and says so. Returns its id, or null when saving
/// failed, so the form stays open and nothing is lost.
Future<int?> saveDraft(BuildContext context, WidgetRef ref, Draft draft) async {
  final l10n = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.of(context);
  try {
    final id = await ref.read(draftsProvider.notifier).save(draft);
    messenger.removeCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(l10n.draftSaved)));
    return id;
  } catch (_) {
    messenger.removeCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(l10n.draftFailed)));
    return null;
  }
}

/// Removes the draft of something that is now published. A failure only leaves
/// an old draft behind, so it is not worth an error message.
Future<void> dropPublishedDraft(WidgetRef ref, int? id) async {
  if (id == null) return;
  try {
    await ref.read(draftsProvider.notifier).delete(id);
  } catch (_) {
    // The user can still delete it from the list.
  }
}
