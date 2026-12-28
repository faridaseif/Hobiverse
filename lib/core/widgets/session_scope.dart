// Owner: M4. Keeps one account's data away from the next one.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:material_ui/material_ui.dart';

/// Holds all of the app's state. [restart] throws that state away, so lists,
/// filters, searches and open screens of one account never show to the next.
class SessionScope extends StatefulWidget {
  /// Creates the scope around the whole app.
  const SessionScope({
    super.key,
    required this.overrides,
    required this.child,
  });

  final List<Override> overrides;
  final Widget child;

  /// Starts again with empty state. Does nothing without a scope (in tests).
  static void restart(BuildContext context) {
    context.findAncestorStateOfType<_SessionScopeState>()?._restart();
  }

  /// Creates the state that counts the sessions.
  @override
  State<SessionScope> createState() => _SessionScopeState();
}

class _SessionScopeState extends State<SessionScope> {
  int _session = 0;

  // Waits a moment, so the code that signed out can finish first.
  void _restart() {
    Future(() {
      if (mounted) setState(() => _session++);
    });
  }

  /// A new key makes Flutter build a new, empty ProviderScope.
  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      key: ValueKey(_session),
      overrides: widget.overrides,
      child: widget.child,
    );
  }
}
