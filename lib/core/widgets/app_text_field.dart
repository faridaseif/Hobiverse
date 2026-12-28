import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The rounded, filled text field used in every form.
/// Its look comes from the app theme's inputDecorationTheme.
class AppTextField extends StatelessWidget {
  /// Creates the field. Give [validator] to check it when the form is saved.
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.icon,
    this.validator,
    this.keyboardType,
    this.onlyDigits = false,
    this.maxLines = 1,
    this.onChanged,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final IconData? icon;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final bool onlyDigits; // for prices and budgets
  final int maxLines;
  final ValueChanged<String>? onChanged;

  /// Draws a TextFormField with the label above the text.
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      onChanged: onChanged,
      maxLines: maxLines,
      keyboardType: onlyDigits ? TextInputType.number : keyboardType,
      inputFormatters:
          onlyDigits ? [FilteringTextInputFormatter.digitsOnly] : null,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: icon == null ? null : Icon(icon),
      ),
    );
  }
}
