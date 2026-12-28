import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../config/app_preferences.dart';

/// Whether the app is in light or dark mode.
final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

/// Starts in light mode and remembers the choice.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  static const _key = 'dark_mode';

  /// The saved mode, light by default.
  @override
  ThemeMode build() {
    final isDark = ref.watch(preferencesProvider)?.getBool(_key) ?? false;
    return isDark ? ThemeMode.dark : ThemeMode.light;
  }

  /// Switches between light and dark.
  void toggle() {
    state = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    ref.read(preferencesProvider)?.setBool(_key, state == ThemeMode.dark);
  }
}
