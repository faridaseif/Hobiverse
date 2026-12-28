// CONTRACT for onboarding. Owner: M3.
// Other members use ONLY this interface, never the user_hobbies table directly.

/// The hobbies the signed-in user picked (the user_hobbies table).
abstract class UserHobbiesRepository {
  /// The ids of the signed-in user's hobbies (empty if none were picked).
  Future<List<String>> getMyHobbyIds();

  /// Replaces the signed-in user's hobbies with [hobbyIds].
  Future<void> saveMyHobbies(List<String> hobbyIds);
}
