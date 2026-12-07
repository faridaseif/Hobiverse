import 'package:material_ui/material_ui.dart';

/// A pill chip for picking or filtering by a hobby.
class HobbyChip extends StatelessWidget {
  /// Creates a chip. [label] is the hobby name in the user's language.
  const HobbyChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  /// Draws the chip. Its colors come from the app theme.
  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
    );
  }
}
