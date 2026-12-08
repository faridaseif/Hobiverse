import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Whether the app is in light or dark mode.
final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

/// Starts in light mode. The choice lasts while the app is open.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  /// Light by default.
  @override
  ThemeMode build() => ThemeMode.light;

  /// Switches between light and dark.
  void toggle() {
    state = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
  }
}
