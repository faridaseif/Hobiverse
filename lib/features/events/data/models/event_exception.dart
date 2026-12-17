// Owner: M2.
/// Why an event action was refused. The mock follows the database rules.
enum EventError { notSignedIn, notFound, notOwner, full, invalid }

/// Thrown by the events repositories when an action is not allowed.
class EventException implements Exception {
  /// Creates the exception for [error].
  EventException(this.error);

  final EventError error;

  @override
  String toString() => 'EventException(${error.name})';
}
