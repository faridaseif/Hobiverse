// Owner: M4. The app language: English or Arabic.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app_preferences.dart';

/// The language picked in the app, or null to follow the device.
final localeProvider =
    NotifierProvider<LocaleNotifier, Locale?>(LocaleNotifier.new);

/// Reads and saves the picked language.
class LocaleNotifier extends Notifier<Locale?> {
  static const _key = 'language';

  /// The saved language, or null when none was picked.
  @override
  Locale? build() {
    final code = ref.watch(preferencesProvider)?.getString(_key);
    return code == null ? null : Locale(code);
  }

  /// Switches from [currentCode] to the other language and remembers it.
  void toggle(String currentCode) {
    final next = currentCode == 'ar' ? 'en' : 'ar';
    state = Locale(next);
    ref.read(preferencesProvider)?.setString(_key, next);
  }
}
