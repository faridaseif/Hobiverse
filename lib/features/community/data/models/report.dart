// Owner: M2.
import '../../../../core/constants/enums.dart';

/// A report about a post, comment, event, profile (or a listing or message
/// from other features). Moderators handle reports in the Supabase
/// dashboard; the app only files them.
class Report {
  /// The same limit as the reports table.
  static const maxDetails = 1000;

  /// Creates a report.
  Report({
    required this.id,
    required this.reporterId,
    required this.targetType,
    required this.targetId,
    required this.reason,
    required this.details,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String reporterId;
  final ReportTarget targetType;
  final String targetId; // no foreign key: the report outlives its target
  final ReportReason reason;
  final String? details; // up to 1000 characters
  final ReportStatus status; // always open when filed from the app
  final DateTime createdAt;

  /// Builds a report from a database row.
  factory Report.fromMap(Map<String, dynamic> map) {
    return Report(
      id: map['id'] as String,
      reporterId: map['reporter_id'] as String,
      targetType: ReportTarget.values.byName(map['target_type'] as String),
      targetId: map['target_id'] as String,
      reason: ReportReason.values.byName(map['reason'] as String),
      details: map['details'] as String?,
      status: ReportStatus.values.byName(map['status'] as String),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  /// Turns the report into a row of the reports table.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'reporter_id': reporterId,
      'target_type': targetType.name,
      'target_id': targetId,
      'reason': reason.name,
      'details': details,
      'status': status.name,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
