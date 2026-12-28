// Owner: M4.
import 'dart:async';

import 'auth_repository.dart';

/// Full names typed at sign-up, by user id. The mock profiles read them; the
/// real app gets them from the database trigger.
final mockSignUpNames = <String, String>{};

/// Fake sign-in for mock mode. The one sample account is
/// "farida@hobiverse.test" with the password "password123"; new sign-ups work too.
class MockAuthRepository implements AuthRepository {
  /// Starts signed in as Farida, so the app opens like before. With
  /// [mustConfirm] a new account has to confirm its email first.
  MockAuthRepository({
    String? signedInAs = 'user-farida',
    this.mustConfirm = false,
    AuthNotice? notice,
  })  : _currentId = signedInAs,
        _notice = notice;

  /// Whether new accounts must confirm their email, like in the real app.
  final bool mustConfirm;

  // Email -> user id. The ids match the marketplace's sample data.
  final Map<String, String> _accounts = {
    'farida@hobiverse.test': 'user-farida',
  };

  /// The emails that still have to be confirmed.
  final Set<String> unconfirmed = {};

  /// The emails that were sent a new link, for tests.
  final List<String> resent = [];

  /// The sample account's password.
  static const testPassword = 'password123';

  String? _currentId;
  AuthNotice? _notice;
  final _changes = StreamController<String?>.broadcast();
  final _notices = StreamController<AuthNotice?>.broadcast();

  @override
  String? get currentUserId => _currentId;

  @override
  Stream<String?> authChanges() => _changes.stream;

  @override
  AuthNotice? get notice => _notice;

  @override
  Stream<AuthNotice?> noticeChanges() => _notices.stream;

  // Saves who is signed in and tells the listeners.
  void _setUser(String? id) {
    _currentId = id;
    _setNotice(null);
    _changes.add(id);
  }

  // Saves the notice and tells the listeners.
  void _setNotice(AuthNotice? notice) {
    _notice = notice;
    _notices.add(notice);
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    final key = email.trim().toLowerCase();
    final id = _accounts[key];
    if (id == null || password != testPassword) {
      throw Exception('Wrong email or password');
    }
    if (unconfirmed.contains(key)) throw Exception('Email not confirmed');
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
    if (mustConfirm) {
      unconfirmed.add(key);
      return false;
    }
    _setUser(_accounts[key]);
    return true;
  }

  @override
  Future<void> resendConfirmation(String email) async {
    resent.add(email.trim());
    _setNotice(null);
  }

  @override
  Future<void> signOut() async => _setUser(null);

  /// FOR TESTS ONLY: acts as another sample user.
  void testAs(String userId) => _setUser(userId);

  /// FOR TESTS ONLY: ends the session as if it expired.
  void testExpire() {
    _setUser(null);
    _setNotice(AuthNotice.sessionExpired);
  }
}
