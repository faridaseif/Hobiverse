// Owner: M3.
import '../../../marketplace/data/repositories/mock_marketplace_data.dart';
import 'user_hobbies_repository.dart';

/// Keeps each fake user's hobbies in memory while the app is open.
/// Farida already picked some, so the feed has something to show;
/// the other test users start empty and see the "pick your hobbies" card.
class MockUserHobbiesRepository implements UserHobbiesRepository {
  /// [currentUser] says who is signed in. Without it, that is Farida.
  MockUserHobbiesRepository({String Function()? currentUser})
      : _currentUser = currentUser ?? (() => mockFarida);

  final String Function() _currentUser;

  // Hobby ids by user id.
  final Map<String, List<String>> _hobbies = {
    mockFarida: [
      'hobby-photography',
      'hobby-art',
      'hobby-gaming',
      'hobby-music',
    ],
  };

  @override
  Future<List<String>> getMyHobbyIds() async {
    return [...?_hobbies[_currentUser()]];
  }

  @override
  Future<void> saveMyHobbies(List<String> hobbyIds) async {
    final me = _currentUser();
    if (me.isEmpty) throw Exception('Please sign in first');
    _hobbies[me] = [...hobbyIds];
  }
}
