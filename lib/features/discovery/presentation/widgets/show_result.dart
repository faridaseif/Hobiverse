// Owner: M3.
import 'package:material_ui/material_ui.dart';

/// Scrolls to the widget with this key once the answer below it is drawn.
/// On a small phone the answer would otherwise start below the screen.
void showResult(GlobalKey start) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final context = start.currentContext;
    if (context == null || !context.mounted) return;
    Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 300),
    );
  });
}
