// CONTRACT for discovery. Owner: M3.
// Other members use ONLY this interface, never the tables directly.
import '../models/hobby.dart';
import '../models/hobby_guide.dart';

/// Read access to the hobbies and their beginner guides.
abstract class HobbiesRepository {
  /// Every hobby, in alphabetical order (English names).
  Future<List<Hobby>> getHobbies();

  /// The first guide of every hobby that has one.
  Future<List<HobbyGuide>> getGuides();

  /// The beginner guide of one hobby, or null if it has none yet.
  Future<HobbyGuide?> getGuide(String hobbyId);
}
