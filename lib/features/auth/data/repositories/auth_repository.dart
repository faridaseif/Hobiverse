/// Something the login screen should explain, that did not come from a button.
enum AuthNotice {
  /// The confirmation link was too old, or had been used before.
  linkExpired,

  /// The email is confirmed, but the person still has to log in, for example
  /// because the link opened in another browser.
  emailConfirmed,

  /// The session ended by itself, not with "Log out".
  sessionExpired,
}

/// CONTRACT for auth. Owner: M4.
/// Other members use ONLY this interface (through authProvider), never
/// Supabase auth directly.
abstract class AuthRepository {
  /// The signed-in user's id, or null when nobody is signed in.
  String? get currentUserId;

  /// Sends the user's id (or null) every time someone signs in or out.
  Stream<String?> authChanges();

  /// What the login screen should explain now, or null.
  AuthNotice? get notice;

  /// Sends the new [notice] every time it changes.
  Stream<AuthNotice?> noticeChanges();

  /// Signs in with email and password. Throws an Exception with a
  /// message to show when it fails.
  Future<void> signIn({required String email, required String password});

  /// Creates an account. Returns true when the user is signed in right
  /// away, or false when they must confirm their email first.
  Future<bool> signUp({
    required String email,
    required String password,
    required String username,
    required String fullName,
  });

  /// Emails a new confirmation link. The older links stop working.
  Future<void> resendConfirmation(String email);

  /// Signs the current user out.
  Future<void> signOut();
}
