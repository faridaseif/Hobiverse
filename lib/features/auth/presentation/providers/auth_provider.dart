// Owner: M4.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_mode.dart';
import '../../../../core/supabase/supabase_provider.dart';
import '../../../notifications/presentation/providers/push_providers.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/mock_auth_repository.dart';
import '../../data/repositories/supabase_auth_repository.dart';

/// The auth repository: the mock one in mock mode, else Supabase.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (useMockData) return MockAuthRepository();
  final repository = SupabaseAuthRepository(ref.watch(supabaseProvider));
  ref.onDispose(repository.dispose);
  return repository;
});

/// The signed-in user's id, or null when nobody is signed in.
/// Every feature watches this to know who "me" is.
final authProvider = NotifierProvider<AuthNotifier, String?>(AuthNotifier.new);

/// Keeps the current user id up to date and runs sign in, up and out.
class AuthNotifier extends Notifier<String?> {
  /// Starts with whoever is signed in now and listens for changes,
  /// for example when the session expires.
  @override
  String? build() {
    final repository = ref.watch(authRepositoryProvider);
    final subscription = repository.authChanges().listen((id) => state = id);
    ref.onDispose(subscription.cancel);
    return repository.currentUserId;
  }

  /// Signs in. Throws an Exception with a message when it fails.
  Future<void> signIn(String email, String password) async {
    final repository = ref.read(authRepositoryProvider);
    await repository.signIn(email: email, password: password);
    state = repository.currentUserId;
  }

  /// Creates an account. Returns false when the email must be confirmed.
  Future<bool> signUp({
    required String email,
    required String password,
    required String username,
    required String fullName,
  }) async {
    final repository = ref.read(authRepositoryProvider);
    final signedIn = await repository.signUp(
      email: email,
      password: password,
      username: username,
      fullName: fullName,
    );
    state = repository.currentUserId;
    return signedIn;
  }

  /// Emails a new confirmation link. Throws an Exception with a message when
  /// it fails.
  Future<void> resendConfirmation(String email) =>
      ref.read(authRepositoryProvider).resendConfirmation(email);

  /// Signs out. The router then shows the login screen.
  Future<void> signOut() async {
    await ref.read(stopPushProvider)();
    await ref.read(authRepositoryProvider).signOut();
    if (ref.mounted) state = null;
  }

  /// FOR TESTS ONLY: acts as another sample user. Does nothing outside mock
  /// mode and has no button in the app.
  void testAs(String userId) {
    final repository = ref.read(authRepositoryProvider);
    if (repository is MockAuthRepository) {
      repository.testAs(userId);
      state = userId;
    }
  }
}
