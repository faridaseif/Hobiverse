// Owner: M4.
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_repository.dart';

/// The real sign-in, using Supabase Auth with email and password.
/// Errors are thrown as an Exception with a message to show in a SnackBar.
class SupabaseAuthRepository implements AuthRepository {
  /// Creates the repository with the app's Supabase client.
  SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  @override
  String? get currentUserId => _client.auth.currentUser?.id;

  @override
  Stream<String?> authChanges() {
    return _client.auth.onAuthStateChange.map((data) => data.session?.user.id);
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    try {
      await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
    } on AuthException catch (e) {
      throw Exception(e.message);
    }
  }

  @override
  Future<bool> signUp({
    required String email,
    required String password,
    required String username,
    required String fullName,
  }) async {
    try {
      // The database trigger copies this data into the new profiles row.
      final response = await _client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {'username': username.trim(), 'full_name': fullName.trim()},
      );
      return response.session != null;
    } on AuthException catch (e) {
      throw Exception(e.message);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } on AuthException catch (e) {
      throw Exception(e.message);
    }
  }
}
