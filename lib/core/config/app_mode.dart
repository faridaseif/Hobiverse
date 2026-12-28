// Owner: M4. One switch for the whole app.

/// True: every feature uses its mock repository and fake sample users,
/// so the app runs without Supabase. False: the real database and real
/// sign-in. Flip it once everyone's Supabase repositories are ready.
const useMockData = true;
