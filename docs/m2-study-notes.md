# M2 study notes: community feature

Simple explanations for the oral exam. Updated after Phase 2.

## 1. The layers (feature-first)
```
lib/features/community/
  data/models/          plain Dart classes  (Post, Comment, Community, Follow, PostImage)
  data/repositories/    contract (abstract) + mock + Supabase
  presentation/providers/  Riverpod: who holds the state
  presentation/screens/    full pages
  presentation/widgets/    small reusable pieces
```
Data flows one way: **screen → provider → repository → (mock store or Supabase)**, and the result comes back as `AsyncValue` (loading / data / error).

## 2. Models
- Each model has `final` fields, a constructor with named `required` parameters, `factory fromMap(Map)` (database row → object) and `toMap()` (object → row).
- `fromMap` uses the **database column names** (`author_id`, `created_at`), so the same model works for mock and Supabase.
- `Post` also has `likeCount`, `commentCount`, `likedByMe`. They are **computed** (not columns), so `toMap` leaves them out.
- `PostType.values.byName('question')` turns the SQL enum text into the Dart enum.

## 3. Repository pattern (contract + mock + Supabase)
- `PostsRepository` is **abstract**: it only lists the methods. Other members (M3's feed) use this interface, never our tables.
- `MockPostsRepository` keeps data in memory and copies the database rules (owner-only edit, one level of replies, best answer only for the question author).
- `SupabasePostsRepository` will talk to the real database in Phase 7.
- Switch: `useMockCommunity` in `community_repository_providers.dart`.
- **Why?** The team can build UIs before the backend is ready, and tests run without internet.

## 4. MockCommunityStore
One object holds all fake posts, comments, likes, members and follows. All three mock repositories share it, and its provider is created once, so data **survives navigation and "Test as" switching**.

## 5. Riverpod concepts used
| Concept | Where | What it means |
|---|---|---|
| `Provider` | repository providers, `communityCurrentUserProvider` | a value that never changes by itself |
| `AsyncNotifier` + `AsyncNotifierProvider` | `communitiesProvider` | loads data with `build()`, has methods (`search`, `toggleJoin`) |
| `.family` | `communityDetailsProvider(hobbyId)` | one provider instance per argument (per community) |
| `.autoDispose` | details / posts / members | freed when the screen closes |
| `ref.watch` | inside `build` | rebuild when that provider changes |
| `ref.read` | in button handlers | read once, don't subscribe |
| `ref.invalidate` / `invalidateSelf` | after join/leave | throw away the old value and load again |
| `ConsumerWidget` / `ConsumerStatefulWidget` | screens | widgets that can use `ref` |

Why does the list change when you switch test user? `build()` calls `ref.watch(communityCurrentUserProvider)`, so a new user → `build()` runs again → `isJoined` is recalculated.

## 6. Screens (Phase 2)
- **CommunitiesScreen**: search field → `notifier.search(text)`; All/Joined is local `setState` (no need to reload); `GridView.builder` of `CommunityCard`; `RefreshIndicator`; loading/empty/error.
- **CommunityScreen**: `DefaultTabController` + `TabBar` + `TabBarView` with Posts, Questions, Members. Posts and Questions share one provider and filter by `type`.
- Navigation: `Navigator.of(context, rootNavigator: true).push(MaterialPageRoute(...))`, so the page covers the bottom bar (same as the marketplace).

## 7. UI rules followed
- Colors only from `AppColors`, sizes from `AppSpacing` / `AppRadius` / `AppSizes`.
- Every string from `AppLocalizations` (`app_en.arb` + `app_ar.arb`), with Arabic plural forms (`=2`, `few`, `other`).
- RTL: `Row` + `EdgeInsets` symmetric/all and `AlignmentDirectional` mirror by themselves.
- `ThemeToggleButton` on the main screen; tested in light and dark.

## 8. Likely exam questions
1. *Why an abstract repository?* So the UI depends on a contract; mock and Supabase can be swapped, and other features can't touch our tables.
2. *Difference between `ref.watch` and `ref.read`?* `watch` subscribes and rebuilds; `read` gets the value once (use in callbacks).
3. *Why `autoDispose.family`?* One state per community id, cleaned up when the page closes.
4. *How do you handle errors?* `try/catch` around repository calls; show a `SnackBar`; screens show `ErrorState` with "Try again".
5. *How is "join" stored?* Behind `CommunityRepository`. Mock for now; planned table is M4's `user_hobbies`, waiting for approval.
6. *How are notifications created for comments/likes?* Database triggers, never the app.
7. *How do you stop someone editing another person's post?* RLS policy `author_id = auth.uid()` in the database; the mock throws `CommunityException(notOwner)`.
