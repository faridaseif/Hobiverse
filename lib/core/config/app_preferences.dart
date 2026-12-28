// Owner: M4. Small settings saved on the device: theme and language.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The saved settings. main() provides the real one; it is null in tests, where
/// choices simply last while the app is open.
final preferencesProvider = Provider<SharedPreferences?>((ref) => null);
