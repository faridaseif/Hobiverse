// Owner: M2.
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/enums.dart';
import 'reports_repository.dart';

/// The real implementation: an insert into reports (no select, because
/// the app has no read grant; a duplicate is error code 23505). Phase 7.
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
  }) =>
      throw UnimplementedError('Phase 7');
}
