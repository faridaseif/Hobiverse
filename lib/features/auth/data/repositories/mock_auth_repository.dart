// Owner: M4.
import 'dart:async';

import 'auth_repository.dart';

/// Full names typed at sign-up, by user id. The mock profiles read them; the
/// real app gets them from the database trigger.
final mockSignUpNames = <String, String>{};

/// Fake sign-in for mock mode. The one sample account is
/// "farida@hobiverse.test" with the password "password123"; new sign-ups work too.
class MockAuthRepository implements AuthRepository {
  /// Starts signed in as Farida, so the app opens like before.
  MockAuthRepository({String? signedInAs = 'user-farida'})
      : _currentId = signedInAs;

  // Email -> user id. The ids match the marketplace's sample data.
  final Map<String, String> _accounts = {
    'farida@hobiverse.test': 'user-farida',
  };

  /// The sample account's password.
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
    mockSignUpNames[_accounts[key]!] = fullName.trim();
    _setUser(_accounts[key]);
    return true;
  }

  @override
  Future<void> signOut() async => _setUser(null);

  /// FOR TESTS ONLY: acts as another sample user.
  void testAs(String userId) => _setUser(userId);
}
