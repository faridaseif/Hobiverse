// Owner: M2.
/// Why an AI request failed. The names match the Edge Function's answers.
enum AiError {
  limit, // the day's limit is reached
  refused, // the AI declined this text
  notFound, // the content was deleted
  unavailable, // no internet, not deployed yet, or the service is down
}

/// An AI request that failed.
class AiException implements Exception {
  /// Creates the exception.
  AiException(this.error);

  final AiError error;
}
