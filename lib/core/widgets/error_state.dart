import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'empty_state.dart';

/// Shown when loading fails, with a button to try again.
class ErrorState extends StatelessWidget {
  /// Creates the state. Without a [message] a general one is shown.
  const ErrorState({super.key, this.message, this.onRetry});

  final String? message;
  final VoidCallback? onRetry;

  /// Draws the error message and the retry button.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return EmptyState(
      icon: Icons.error_outline,
      message: message ?? l10n.somethingWentWrong,
      actionLabel: l10n.tryAgain,
      onAction: onRetry,
    );
  }
}
