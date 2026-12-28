// Owner: M3.
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';

/// Asks for the title of a checklist. Returns null when cancelled.
Future<String?> askChecklistTitle(BuildContext context, {String title = ''}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _TitleDialog(title: title),
  );
}

class _TitleDialog extends StatefulWidget {
  const _TitleDialog({required this.title});

  final String title;

  @override
  State<_TitleDialog> createState() => _TitleDialogState();
}

class _TitleDialogState extends State<_TitleDialog> {
  static const _maxTitle = 60;

  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.title);

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  // Closes with the title when it is filled in.
  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, _title.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title:
          Text(widget.title.isEmpty ? l10n.checklistNew : l10n.checklistRename),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _title,
          autofocus: true,
          maxLength: _maxTitle,
          decoration: InputDecoration(labelText: l10n.checklistTitle),
          validator: (text) =>
              (text ?? '').trim().isEmpty ? l10n.checklistRequired : null,
          onFieldSubmitted: (_) => _save(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        TextButton(onPressed: _save, child: Text(l10n.checklistSave)),
      ],
    );
  }
}
