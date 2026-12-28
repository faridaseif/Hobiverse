// Owner: M4.
import '../../../auth/data/repositories/mock_auth_repository.dart';
import '../models/profile.dart';
import 'profile_repository.dart';

/// Fake profiles for the marketplace's sample users (same ids).
class MockProfileRepository implements ProfileRepository {
  final Map<String, Profile> _profiles = {
    for (final p in [
      _make('farida', 'Farida Seif', 1,
          'Crochet and film photography. Always up for a swap!'),
      _make(
          'salma', 'Salma Adel', 2, 'Baker on weekends, plant mom every day.'),
      _make('nour', 'Nour Hassan', 3,
          'Painting the Alexandria sea, one canvas at a time.'),
      _make('omar', 'Omar Khaled', 1, 'Gamer and guitar learner.'),
      _make('mariam', 'Mariam Fathy', 5, 'LEGO builder and crafts teacher.'),
      _make('youssef', 'Youssef Ali', 13,
          'Padel on Fridays, photography the rest of the week.'),
    ])
      p.id: p,
  };

  // One sample profile.
  static Profile _make(String name, String fullName, int place, String bio) {
    return Profile(
      id: 'user-$name',
      username: name,
      fullName: fullName,
      avatarUrl: null,
      bio: bio,
      governorateId: place,
      createdAt: DateTime(2026, 9, 1),
    );
  }

  @override
  Future<Profile?> getProfile(String userId) async {
    // A user who signed up in mock mode gets a fresh profile.
    if (!_profiles.containsKey(userId) && userId.startsWith('user-')) {
      _profiles[userId] = Profile(
        id: userId,
        username: userId.substring('user-'.length),
        fullName: mockSignUpNames[userId],
        avatarUrl: null,
        bio: null,
        governorateId: null,
        createdAt: DateTime.now(),
      );
    }
    return _profiles[userId];
  }

  @override
  Future<Profile> updateProfile(Profile profile) async {
    for (final other in _profiles.values) {
      if (other.id != profile.id && other.username == profile.username) {
        throw Exception('This username is taken');
      }
    }
    _profiles[profile.id] = profile;
    return profile;
  }

  @override
  Future<String> uploadAvatar(String userId, String filePath) async {
    return filePath; // shown with Image.file in mock mode
  }
}
