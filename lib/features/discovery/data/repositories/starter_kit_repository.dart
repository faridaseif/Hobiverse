// CONTRACT for discovery. Owner: M3.
// Other members use ONLY this interface, never the tables directly.
import '../models/starter_kit.dart';

/// Builds budget starter kits from real marketplace listings.
abstract class StarterKitRepository {
  /// The items a beginner needs for [hobbyId], matched to listings so the
  /// total stays within [budget] EGP. Essential items are picked first.
  Future<StarterKit> buildKit(
      {required String hobbyId, required double budget});
}
