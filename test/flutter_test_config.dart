// Flutter runs this before every test file.
import 'dart:async';

import 'package:hobiverse/core/config/app_mode.dart';

/// Automated tests use the in-memory sample data, never the real database.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  useMockData = true;
  await testMain();
}
