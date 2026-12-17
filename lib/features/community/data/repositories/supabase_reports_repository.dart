// Owner: M2.
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/enums.dart';
import '../models/community_exception.dart';
import '../models/report.dart';
import 'reports_repository.dart';
import 'supabase_community_helpers.dart';

/// Files reports in Supabase. Insert only: the app has no read grant on
/// reports, so the insert does not ask for the new row back.
class SupabaseReportsRepository implements ReportsRepository {
  /// Uses the client from supabaseProvider.
  SupabaseReportsRepository(this._client);
  final SupabaseClient _client;

  @override
  Future<void> report({
    required ReportTarget targetType,
    required String targetId,
    required ReportReason reason,
    String? details,
  }) async {
    final me = signedInUserId(_client);
    final text = details?.trim() ?? '';
    if (text.length > Report.maxDetails) {
      throw CommunityException(CommunityError.invalidText);
    }
    try {
      await _client.from('reports').insert({
        'reporter_id': me,
        'target_type': targetType.name,
        'target_id': targetId,
        'reason': reason.name,
        'details': text.isEmpty ? null : text,
      });
    } catch (e) {
      // A duplicate (23505) becomes CommunityError.alreadyReported.
      throw communityError(e);
    }
  }
}
