// Owner: M3.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../checklists/data/models/checklist_item.dart';
import '../../../checklists/presentation/providers/checklists_provider.dart';
import '../../../checklists/presentation/screens/checklist_screen.dart';
import '../../data/models/starter_kit.dart';

/// Turns a starter kit into a checklist you can edit and tick off.
class SaveKitButton extends ConsumerStatefulWidget {
  /// Creates the button. [title] becomes the title of the list.
  const SaveKitButton({super.key, required this.kit, required this.title});

  final StarterKit kit;
  final String title;

  /// Creates the state that remembers a save in progress.
  @override
  ConsumerState<SaveKitButton> createState() => _SaveKitButtonState();
}

class _SaveKitButtonState extends ConsumerState<SaveKitButton> {
  bool _saving = false;

  // Saves the kit's items on this device, then opens the list.
  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    try {
      final id = await ref.read(checklistsProvider.notifier).create(
        widget.title,
        hobbyId: widget.kit.hobbyId,
        items: [
          for (final line in widget.kit.lines)
            ChecklistItem(
              name: line.item.name(isArabic),
              estPrice: line.item.estPrice,
              essential: line.item.essential,
              listingId: line.listing?.id,
            ),
        ],
      );
      navigator.push(MaterialPageRoute(
        builder: (_) => ChecklistScreen(checklistId: id),
      ));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.somethingWentWrong)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Draws the button.
  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: AppLocalizations.of(context)!.kitSaveChecklist,
      icon: Icons.checklist_rounded,
      isLoading: _saving,
      onPressed: _save,
    );
  }
}
