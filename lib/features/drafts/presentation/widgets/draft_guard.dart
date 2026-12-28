// Owner: M2.
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';

/// Wraps a form for something new. Leaving it with unsaved text asks whether to
/// keep a draft, throw it away or stay.
class DraftGuard extends StatelessWidget {
  /// Creates the guard. [hasChanges] is asked when the user wants to leave, and
  /// [onSave] returns true when the draft was saved.
  const DraftGuard({
    super.key,
    required this.enabled,
    required this.hasChanges,
    required this.onSave,
    required this.child,
  });

  final bool enabled;
  final bool Function() hasChanges;
  final Future<bool> Function() onSave;
  final Widget child;

  // Asks, then does what was chosen.
  Future<void> _leave(BuildContext context) async {
    final navigator = Navigator.of(context);
    if (!hasChanges()) return navigator.pop();
    final keep = await askToKeepDraft(context);
    if (keep == null) return;
    if (keep && !await onSave()) return;
    if (navigator.mounted) navigator.pop();
  }

  /// Draws the form.
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !enabled,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _leave(context);
      },
      child: child,
    );
  }
}

/// "Save as a draft?" Returns true to save, false to discard, null to stay.
Future<bool?> askToKeepDraft(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.draftKeepTitle),
      content: Text(l10n.draftKeepText),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(l10n.discard),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(l10n.draftSave),
        ),
      ],
    ),
  );
}
