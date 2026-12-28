import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// A card in a list that can be swiped away. It asks [question] first.
class SwipeToDelete extends StatelessWidget {
  /// Creates the card. Give it a key that is unique in the list.
  const SwipeToDelete({
    required super.key,
    required this.question,
    required this.onDeleted,
    required this.child,
  });

  final String question;
  final VoidCallback onDeleted;
  final Widget child;

  // The bin, on the side the swipe started from.
  Widget _background(AlignmentDirectional alignment) {
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.terracotta,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: const Icon(Icons.delete_outline, color: AppColors.white),
    );
  }

  /// Draws the card.
  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: key!,
      background: _background(AlignmentDirectional.centerStart),
      secondaryBackground: _background(AlignmentDirectional.centerEnd),
      confirmDismiss: (_) => askToDelete(context, question),
      onDismissed: (_) => onDeleted(),
      child: child,
    );
  }
}

/// Asks [question]. True when the user chose Delete.
Future<bool> askToDelete(BuildContext context, String question) async {
  final l10n = AppLocalizations.of(context)!;
  final sure = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      content: Text(question),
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
  return sure ?? false;
}
