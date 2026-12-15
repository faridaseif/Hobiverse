/// CONTRACT for auth. Owner: M4.
/// Other members use ONLY this interface (through authProvider), never
/// Supabase auth directly.
abstract class AuthRepository {
  /// The signed-in user's id, or null when nobody is signed in.
  String? get currentUserId;

  /// Sends the user's id (or null) every time someone signs in or out.
  Stream<String?> authChanges();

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

  /// Signs the current user out.
  Future<void> signOut();
}
