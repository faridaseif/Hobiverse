// Owner: M4. One switch for the whole app.

/// False: the app always uses the real database and real sign-in, and shows an
/// error when Supabase cannot be reached (it never falls back to sample data).
/// Only test/flutter_test_config.dart sets this to true, so the automated
/// tests run without Supabase.
bool useMockData = false;
