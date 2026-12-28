// Owner: M4.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/auth_repository.dart';
import 'auth_provider.dart';

/// What the login screen should explain (an old link, an ended session), or
/// null when there is nothing to say.
final authNoticeProvider =
    NotifierProvider<AuthNoticeNotifier, AuthNotice?>(AuthNoticeNotifier.new);

/// Follows the repository's notice.
class AuthNoticeNotifier extends Notifier<AuthNotice?> {
  /// Starts with the notice of now and listens for the next ones.
  @override
  AuthNotice? build() {
    final repository = ref.watch(authRepositoryProvider);
    final subscription = repository.noticeChanges().listen((n) => state = n);
    ref.onDispose(subscription.cancel);
    return repository.notice;
  }
}
