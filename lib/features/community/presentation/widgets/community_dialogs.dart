// Owner: M2.
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/models/comment.dart';

/// Asks "Delete …?" and returns true only if the user taps Delete.
Future<bool> confirmDelete(
  BuildContext context, {
  required String title,
  required String message,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final answer = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(l10n.delete),
        ),
      ],
    ),
  );
  return answer ?? false;
}

/// Shows a dialog to edit a comment. Returns the new text, or null if cancelled.
Future<String?> editCommentText(BuildContext context, String oldText) {
  return showDialog<String>(
    context: context,
    builder: (_) => _EditCommentDialog(oldText: oldText),
  );
}

// The dialog with a validated text field.
class _EditCommentDialog extends StatefulWidget {
  const _EditCommentDialog({required this.oldText});

  final String oldText;

  @override
  State<_EditCommentDialog> createState() => _EditCommentDialogState();
}

class _EditCommentDialogState extends State<_EditCommentDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _controller = TextEditingController(text: widget.oldText);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.communityEditComment),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          minLines: 1,
          maxLines: 5,
          validator: (value) {
            final text = (value ?? '').trim();
            if (text.isEmpty) return l10n.communityTextRequired;
            if (text.length > Comment.maxBody) {
              return l10n.communityTextTooLong(Comment.maxBody);
            }
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.pop(context, _controller.text.trim());
            }
          },
          child: Text(l10n.saveChanges),
        ),
      ],
    );
  }
}
