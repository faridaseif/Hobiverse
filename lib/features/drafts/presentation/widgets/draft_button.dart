// Owner: M2.
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';

/// "Save draft" in the title bar of a form.
class DraftButton extends StatelessWidget {
  /// Creates the button. Pass null to turn it off while the form is sending.
  const DraftButton({super.key, required this.onPressed});

  final VoidCallback? onPressed;

  /// Draws the button.
  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.drafts_outlined),
      label: Text(AppLocalizations.of(context)!.draftSave),
    );
  }
}
