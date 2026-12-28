// Owner: M4.
import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth_links.dart';
import 'auth_errors.dart';
import 'auth_repository.dart';

/// The real sign-in, using Supabase Auth with email and password.
/// Errors are thrown as an Exception with a message to show in a SnackBar.
class SupabaseAuthRepository implements AuthRepository {
  /// Creates the repository with the app's Supabase client and listens to it.
  SupabaseAuthRepository(this._client) {
    _events =
        _client.auth.onAuthStateChange.listen(_onEvent, onError: _onError);
  }

  final SupabaseClient _client;
  late final StreamSubscription<AuthState> _events;
  final _users = StreamController<String?>.broadcast();
  final _notices = StreamController<AuthNotice?>.broadcast();
  AuthNotice? _notice;

  // Runs after every sign in, sign out and token refresh. Supabase also sends
  // all the old events again to a new listener, so the user always comes from
  // the client (who is signed in NOW) and never from the event.
  void _onEvent(AuthState data) {
    if (data.event == AuthChangeEvent.signedIn) _setNotice(null);
    if (data.event == AuthChangeEvent.signedOut) {
      final expired = data.signOutReason == SignOutReason.sessionExpired;
      _setNotice(expired ? AuthNotice.sessionExpired : null);
    }
    _users.add(currentUserId);
  }

  // Runs when a confirmation link fails, and when a token refresh has no
  // connection (Supabase tries that again by itself).
  void _onError(Object error, StackTrace stackTrace) {
    final notice = noticeForLinkError(error);
    if (notice != null) _setNotice(notice);
  }

  // Saves the notice and tells the listeners.
  void _setNotice(AuthNotice? notice) {
    _notice = notice;
    _notices.add(notice);
  }

  /// Stops listening. The provider calls it when the app's state restarts.
  void dispose() {
    _events.cancel();
    _users.close();
    _notices.close();
  }

  @override
  String? get currentUserId => _client.auth.currentUser?.id;

  @override
  Stream<String?> authChanges() => _users.stream;

  @override
  AuthNotice? get notice => _notice;

  @override
  Stream<AuthNotice?> noticeChanges() => _notices.stream;

  @override
  Future<void> signIn({required String email, required String password}) async {
    try {
      await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
    } on AuthException catch (e) {
      throw Exception(authMessage(e));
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
        emailRedirectTo: confirmationRedirect(),
      );
      if (response.session != null) return true;
      // For an email that is already confirmed, Supabase sends no email and
      // answers with a user that has no identities.
      if (response.user?.identities?.isEmpty ?? false) {
        throw Exception('This email already has an account');
      }
      return false;
    } on AuthException catch (e) {
      throw Exception(authMessage(e));
    }
  }

  @override
  Future<void> resendConfirmation(String email) async {
    try {
      await _client.auth.resend(
        type: OtpType.signup,
        email: email.trim(),
        emailRedirectTo: confirmationRedirect(),
      );
      _setNotice(null);
    } on AuthException catch (e) {
      throw Exception(authMessage(e));
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } on AuthException catch (e) {
      // Supabase signs out on this device first and then tells the server, so
      // without a connection the person is still signed out here.
      if (currentUserId != null) throw Exception(authMessage(e));
    }
  }
}
