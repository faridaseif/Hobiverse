// Owner: M3.
import '../models/hobby.dart';
import '../models/hobby_guide.dart';
import 'hobbies_repository.dart';
import 'mock_discovery_data.dart';

/// Returns fake data so other members are never blocked.
class MockHobbiesRepository implements HobbiesRepository {
  @override
  Future<List<Hobby>> getHobbies() async => mockDiscoveryHobbies();

  @override
  Future<List<HobbyGuide>> getGuides() async => mockGuides();

  @override
  Future<HobbyGuide?> getGuide(String hobbyId) async {
    for (final guide in mockGuides()) {
      if (guide.hobbyId == hobbyId) return guide;
    }
    return null;
  }
}
