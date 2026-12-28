// Owner: M3.
import '../../../marketplace/data/repositories/mock_marketplace_data.dart';
import 'user_hobbies_repository.dart';

/// Keeps the picked hobbies in memory. [currentUser] says who is signed in;
/// without it the user is Farida.
class MockUserHobbiesRepository implements UserHobbiesRepository {
  /// Creates the fake repository.
  MockUserHobbiesRepository({String Function()? currentUser})
      : _currentUser = currentUser ?? (() => mockFarida);

  final String Function() _currentUser;

  // Hobby ids by user id.
  final Map<String, List<String>> _hobbies = {
    mockFarida: [
      'hobby-art',
      'hobby-crochet',
      'hobby-photography',
      'hobby-plants',
    ],
    mockSalma: ['hobby-art', 'hobby-crafts', 'hobby-crochet', 'hobby-lego'],
    mockNour: ['hobby-baking', 'hobby-crochet', 'hobby-music', 'hobby-plants'],
    mockOmar: ['hobby-gaming', 'hobby-photography', 'hobby-sports'],
    mockMariam: ['hobby-baking', 'hobby-photography'],
    mockYoussef: ['hobby-crafts', 'hobby-gaming'],
  };

  // The signed-in user's id, or an error.
  String get _me {
    final me = _currentUser();
    if (me.isEmpty) throw Exception('Please sign in first');
    return me;
  }

  @override
  Future<List<String>> getMyHobbyIds() async {
    return [...?_hobbies[_currentUser()]];
  }

  @override
  Future<void> saveMyHobbies(List<String> hobbyIds) async {
    _hobbies[_me] = [...hobbyIds];
  }

  @override
  Future<void> addMyHobby(String hobbyId) async {
    final mine = _hobbies.putIfAbsent(_me, () => []);
    if (!mine.contains(hobbyId)) mine.add(hobbyId);
  }

  @override
  Future<void> removeMyHobby(String hobbyId) async {
    _hobbies[_me]?.remove(hobbyId);
  }

  @override
  Future<Map<String, List<String>>> getMembersByHobby() async {
    final members = <String, List<String>>{};
    for (final userId in _hobbies.keys) {
      for (final hobbyId in _hobbies[userId]!) {
        members.putIfAbsent(hobbyId, () => []).add(userId);
      }
    }
    return members;
  }
}
