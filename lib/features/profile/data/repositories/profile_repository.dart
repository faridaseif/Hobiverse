import '../models/profile.dart';

/// CONTRACT for profiles. Owner: M4.
/// Other members use ONLY this interface, never the profiles table.
abstract class ProfileRepository {
  /// One user's profile, or null if it doesn't exist.
  Future<Profile?> getProfile(String userId);

  /// Saves your own profile and returns it as stored. Throws an Exception
  /// with a message to show (for example when the username is taken).
  Future<Profile> updateProfile(Profile profile);

  /// Uploads a photo from the phone as your avatar. Returns its URL.
  Future<String> uploadAvatar(String userId, String filePath);
}
