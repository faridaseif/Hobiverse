import 'package:material_ui/material_ui.dart';

/// Shown while a screen is loading its data.
class LoadingState extends StatelessWidget {
  /// Creates the loading state.
  const LoadingState({super.key});

  /// Draws a centered spinner.
  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}
