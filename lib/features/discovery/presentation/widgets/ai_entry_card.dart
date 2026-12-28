// Owner: M3.
import 'package:material_ui/material_ui.dart';

/// A card that leads to an AI helper: the hobby finder or the kit planner.
class AiEntryCard extends StatelessWidget {
  /// Creates the card.
  const AiEntryCard({
    super.key,
    required this.title,
    required this.body,
    required this.onTap,
  });

  final String title;
  final String body;
  final VoidCallback onTap;

  /// Draws a tappable row with a sparkle and an arrow.
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        onTap: onTap,
        leading: const Icon(Icons.auto_awesome),
        title: Text(title),
        subtitle: Text(body),
        trailing: const Icon(Icons.arrow_forward_rounded),
      ),
    );
  }
}
