import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Use this everywhere instead of calling Supabase.instance directly.
final supabaseProvider =
    Provider<SupabaseClient>((ref) => Supabase.instance.client);
