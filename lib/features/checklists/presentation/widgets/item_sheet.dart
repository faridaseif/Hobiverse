// Owner: M3.
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/checklist_item.dart';

/// Opens a sheet to add an item, or to change [item]. Returns the new version,
/// or null when it was closed.
Future<ChecklistItem?> askChecklistItem(
  BuildContext context, {
  ChecklistItem? item,
}) {
  return showModalBottomSheet<ChecklistItem>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => ItemSheet(item: item),
  );
}

/// The form for one material or tool.
class ItemSheet extends StatefulWidget {
  /// Creates the form, filled in when there is an [item].
  const ItemSheet({super.key, this.item});

  final ChecklistItem? item;

  /// Creates the state that holds the form.
  @override
  State<ItemSheet> createState() => _ItemSheetState();
}

class _ItemSheetState extends State<ItemSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.item?.name ?? '');
  late final _price = TextEditingController(
    text: widget.item?.estPrice?.toStringAsFixed(0) ?? '',
  );
  late bool _essential = widget.item?.essential ?? true;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  // Checks the form and closes with the item.
  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      ChecklistItem(
        id: widget.item?.id,
        name: _name.text.trim(),
        estPrice: double.tryParse(_price.text),
        essential: _essential,
        done: widget.item?.done ?? false,
        listingId: widget.item?.listingId,
      ),
    );
  }

  // The name is required and has a limit.
  String? _checkName(String? value) {
    final l10n = AppLocalizations.of(context)!;
    final text = (value ?? '').trim();
    if (text.isEmpty) return l10n.checklistRequired;
    if (text.length > ChecklistItem.maxName) {
      return l10n.communityTextTooLong(ChecklistItem.maxName);
    }
    return null;
  }

  /// Draws the fields above the keyboard.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        top: AppSpacing.lg,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.md,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.item == null
                  ? l10n.checklistAddItem
                  : l10n.checklistEditItem,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: l10n.checklistItemName,
              controller: _name,
              validator: _checkName,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: l10n.checklistItemPrice,
              controller: _price,
              icon: Icons.payments_outlined,
              onlyDigits: true,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.essential),
              value: _essential,
              onChanged: (value) => setState(() => _essential = value),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(label: l10n.checklistSave, onPressed: _save),
          ],
        ),
      ),
    );
  }
}
