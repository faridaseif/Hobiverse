// Owner: M1.
// DEV ONLY: remove when login is ready
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/mock_marketplace_data.dart';

/// The id of the fake user the app is being tested as.
final mockUserProvider =
    NotifierProvider<MockUserNotifier, String>(MockUserNotifier.new);

/// Starts as Farida and changes when another test user is picked.
class MockUserNotifier extends Notifier<String> {
  /// Farida is signed in by default.
  @override
  String build() => mockFarida;

  /// Tests the app as another user.
  void select(String userId) => state = userId;
}
