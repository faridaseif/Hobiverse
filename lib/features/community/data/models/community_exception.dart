// Owner: M2.
/// Why a community action was refused. The mock follows the same rules
/// as the database (RLS, checks and triggers).
enum CommunityError {
  notSignedIn,
  notFound,
  notOwner,
  invalidText,
  invalidReply,
  notQuestion,
  selfFollow,
  alreadyReported,
}

/// Thrown by the community repositories when an action is not allowed.
class CommunityException implements Exception {
  /// Creates the exception for [error].
  CommunityException(this.error);

  final CommunityError error;

  @override
  String toString() => 'CommunityException(${error.name})';
}
