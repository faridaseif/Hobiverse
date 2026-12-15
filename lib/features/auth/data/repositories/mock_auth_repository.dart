// Owner: M4.
import 'dart:async';

import 'auth_repository.dart';

/// Fake sign-in for mock mode. The four test users can log in with
/// "name@hobiverse.test" (farida, salma, omar or youssef) and "password123".
class MockAuthRepository implements AuthRepository {
  /// Starts signed in as Farida, so the app opens like before.
  MockAuthRepository({String? signedInAs = 'user-farida'})
      : _currentId = signedInAs;

  // Email -> user id. The ids match the marketplace's sample data.
  final Map<String, String> _accounts = {
    'farida@hobiverse.test': 'user-farida',
    'salma@hobiverse.test': 'user-salma',
    'omar@hobiverse.test': 'user-omar',
    'youssef@hobiverse.test': 'user-youssef',
  };

  /// Every test account uses this password.
  static const testPassword = 'password123';

  String? _currentId;
  final _changes = StreamController<String?>.broadcast();

  @override
  String? get currentUserId => _currentId;

  @override
  Stream<String?> authChanges() => _changes.stream;

  // Saves who is signed in and tells the listeners.
  void _setUser(String? id) {
    _currentId = id;
    _changes.add(id);
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    final id = _accounts[email.trim().toLowerCase()];
    if (id == null || password != testPassword) {
      throw Exception('Wrong email or password');
    }
    _setUser(id);
  }

  @override
  Future<bool> signUp({
    required String email,
    required String password,
    required String username,
    required String fullName,
  }) async {
    final key = email.trim().toLowerCase();
    if (_accounts.containsKey(key)) {
      throw Exception('This email already has an account');
    }
    _accounts[key] = 'user-${username.trim()}';
    _setUser(_accounts[key]);
    return true;
  }

  @override
  Future<void> signOut() async => _setUser(null);

  /// DEV ONLY: acts as another test user (the "Test as" switcher).
  void testAs(String userId) => _setUser(userId);
}
