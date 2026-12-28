// Owner: M3.
/// A recommended hobby from the app's own list, and why it fits.
class HobbyMatch {
  /// Creates the recommendation.
  HobbyMatch({
    required this.hobbyId,
    required this.why,
    required this.firstStep,
  });

  final String hobbyId;
  final String why;
  final String firstStep; // may be empty

  /// Builds the recommendation from the Edge Function's answer.
  factory HobbyMatch.fromMap(Map<String, dynamic> map) {
    return HobbyMatch(
      hobbyId: map['hobby_id'] as String,
      why: map['why'] as String,
      firstStep: map['first_step'] as String? ?? '',
    );
  }

  /// Turns the recommendation into a map.
  Map<String, dynamic> toMap() {
    return {'hobby_id': hobbyId, 'why': why, 'first_step': firstStep};
  }
}
