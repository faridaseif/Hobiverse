// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_mode.dart';
import '../../../../core/supabase/supabase_provider.dart';
import '../../../community/presentation/providers/community_session_provider.dart';
import '../../data/repositories/events_repository.dart';
import '../../data/repositories/mock_events_repository.dart';
import '../../data/repositories/supabase_events_repository.dart';

/// Follows M4's one switch for the whole app.
bool get useMockEvents => useMockData;

/// Events and RSVPs. Created once, so mock changes survive navigation
/// and switching test users. The signed-in user comes from M2's
/// community session bridge.
final eventsRepositoryProvider = Provider<EventsRepository>((ref) {
  if (useMockEvents) {
    return MockEventsRepository(() => ref.read(communityCurrentUserProvider));
  }
  return SupabaseEventsRepository(ref.watch(supabaseProvider));
});
