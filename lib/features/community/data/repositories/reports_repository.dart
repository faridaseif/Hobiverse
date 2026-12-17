// CONTRACT for reports. Owner: M2.
// Other members (for example M1 for listings and messages) can use it too.
import '../../../../core/constants/enums.dart';

/// Files reports. The app cannot read reports back: the database only
/// grants insert, and moderators work in the Supabase dashboard.
abstract class ReportsRepository {
  /// Reports something as the signed-in user.
  /// Throws CommunityError.alreadyReported the second time for the same
  /// target, and CommunityError.invalidText if [details] is too long.
  Future<void> report({
    required ReportTarget targetType,
    required String targetId,
    required ReportReason reason,
    String? details,
  });
}
