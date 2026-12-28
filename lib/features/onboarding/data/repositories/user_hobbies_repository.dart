// CONTRACT for onboarding. Owner: M3.
// Other members use ONLY this interface, never the user_hobbies table directly.
// A picked hobby and a joined community are the same thing: one user_hobbies
// row. M2's communities use the last three methods.

/// The hobbies people picked, which are also the communities they joined.
abstract class UserHobbiesRepository {
  /// The hobby ids the signed-in user picked. Empty before onboarding.
  Future<List<String>> getMyHobbyIds();

  /// Replaces the signed-in user's hobbies with [hobbyIds].
  Future<void> saveMyHobbies(List<String> hobbyIds);

  /// Adds one hobby to the signed-in user. Does nothing if it is there already.
  Future<void> addMyHobby(String hobbyId);

  /// Removes one hobby from the signed-in user.
  Future<void> removeMyHobby(String hobbyId);

  /// Who picked each hobby: hobby id to user ids.
  Future<Map<String, List<String>>> getMembersByHobby();
}
