import 'package:material_ui/material_ui.dart';

/// A section title, with an optional widget (link or button) at the end.
class SectionHeader extends StatelessWidget {
  /// Creates the header.
  const SectionHeader({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  /// Draws the title and the trailing widget on one line.
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}
