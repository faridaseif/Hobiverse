// CONTRACT for communities. Owner: M2.
// Other members use ONLY this interface, never the tables directly.
import '../models/community.dart';

/// Hobby communities and who belongs to them.
/// Membership will be stored in user_hobbies (M4's table) once that is
/// approved; until then only the mock keeps it.
abstract class CommunityRepository {
  /// All communities, A to Z. [searchText] matches the English or Arabic name.
  Future<List<Community>> getCommunities({String? searchText});

  /// One community, or null if the hobby does not exist.
  Future<Community?> getCommunity(String hobbyId);

  /// The hobby ids of the communities the signed-in user joined.
  Future<List<String>> getJoinedHobbyIds();

  /// Adds the signed-in user to a community. Joining twice does nothing.
  Future<void> joinCommunity(String hobbyId);

  /// Removes the signed-in user from a community.
  Future<void> leaveCommunity(String hobbyId);

  /// The user ids of a community's members.
  Future<List<String>> getMemberIds(String hobbyId);
}
