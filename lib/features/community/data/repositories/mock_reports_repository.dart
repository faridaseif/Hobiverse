// Owner: M2.
import '../../../../core/constants/enums.dart';
import '../models/community_exception.dart';
import '../models/report.dart';
import 'reports_repository.dart';

/// Keeps reports in memory with the same rules as the reports table
/// (one report per person per target, details up to 1000 characters).
class MockReportsRepository implements ReportsRepository {
  /// [currentUser] says who is signed in ('' means nobody).
  MockReportsRepository(this._currentUser);

  final String Function() _currentUser;

  /// Every report filed so far. Tests read it; the app never does.
  final List<Report> reports = [];

  @override
  Future<void> report({
    required ReportTarget targetType,
    required String targetId,
    required ReportReason reason,
    String? details,
  }) async {
    final me = _currentUser();
    if (me.isEmpty) throw CommunityException(CommunityError.notSignedIn);
    final text = details?.trim() ?? '';
    if (text.length > Report.maxDetails) {
      throw CommunityException(CommunityError.invalidText);
    }
    // Like the unique (reporter_id, target_type, target_id) key.
    final duplicate = reports.any((r) =>
        r.reporterId == me &&
        r.targetType == targetType &&
        r.targetId == targetId);
    if (duplicate) throw CommunityException(CommunityError.alreadyReported);

    reports.add(Report(
      id: 'report-${reports.length + 1}',
      reporterId: me,
      targetType: targetType,
      targetId: targetId,
      reason: reason,
      details: text.isEmpty ? null : text,
      status: ReportStatus.open,
      createdAt: DateTime.now(),
    ));
  }
}
