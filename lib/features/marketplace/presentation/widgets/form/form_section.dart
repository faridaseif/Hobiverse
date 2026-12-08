// Owner: M1. Pieces shared by the listing form's sections.
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_spacing.dart';

/// Sizes and limits used only on the listing form.
abstract class FormSizes {
  static const photo = 88.0; // one square photo slot
  static const removeButton = 24.0;
  static const dash = 6.0;
  static const maxPhotos = 5;
  static const titleMin = 5;
  static const titleMax = 60;
  static const textMax = 500; // description and "trade for"
}

/// A small bold label above a white rounded card.
class FormSection extends StatelessWidget {
  /// Creates the section around [child].
  const FormSection({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  /// Inside the card, fields and pills use the page color so they stand out.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Text(label, style: theme.textTheme.titleSmall),
          ),
          const SizedBox(height: AppSpacing.xs),
          Card(
            margin: EdgeInsets.zero,
            color: colors.surfaceContainerLowest,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Theme(
                data: theme.copyWith(
                  colorScheme: colors.copyWith(
                    surfaceContainerLowest: colors.surface,
                  ),
                  inputDecorationTheme: theme.inputDecorationTheme.copyWith(
                    fillColor: colors.surface,
                  ),
                ),
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The red message under a field that is not a text field.
class FieldError extends StatelessWidget {
  /// Creates the message; shows nothing when [message] is null.
  const FieldError(this.message, {super.key});

  final String? message;

  /// Draws the message.
  @override
  Widget build(BuildContext context) {
    if (message == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Text(
        message!,
        style: theme.textTheme.bodySmall!.copyWith(
          color: theme.colorScheme.error,
        ),
      ),
    );
  }
}
