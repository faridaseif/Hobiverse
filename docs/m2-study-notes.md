# M2 study notes: community and events features

Simple explanations for the oral exam. Start with [study-guide.md](study-guide.md): it lists the files to read, in order, and covers the newer parts (drafts, map, translation).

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
- `SupabasePostsRepository` talks to the real database. The app always uses it.
- Switch: `useMockData` in `lib/core/config/app_mode.dart`. It is true only in the automated tests.
- **Why?** The team can build UIs before the backend is ready, and tests run without internet.

## 4. MockCommunityStore
One object holds all fake posts, comments, likes, members and follows. All three mock repositories share it, and its provider is created once, so data **survives navigation and a change of test user**.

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

## 6b. Posts, comments and best answers (Phase 3)
- **CreatePostScreen** is one `Form` for create and edit (`post == null` means new). Each `TextFormField` has a `validator`; `_formKey.currentState!.validate()` runs them all before saving.
- **Limits live on the models** (`Post.maxBody`, `Comment.maxBody`): the form, the edit dialog and the mock repository use the same numbers as the database `check` constraints.
- **Photos**: `image_picker` with `imageQuality: 70, maxWidth: 1080` (compressed before upload). The picker sits behind a provider, so tests replace it with a fake.
- **PostDetailsScreen** keeps `_replyTo` in `setState`: tapping Reply remembers the parent comment, and sending passes `parentId`. Replies have no Reply button, which matches the database rule "one level of replies".
- **Best answer**: only the question's author sees the menu item. In Supabase it calls `rpc('mark_best_answer', {target_comment_id, is_best})`, which checks the author again on the server.
- **Keeping counts right**: after a like or comment, the notifier calls `ref.invalidate(...)` on the other providers that show the same numbers (the post, the community list).
- **Confirm before deleting**: `showDialog<bool>` with an `AlertDialog`; it returns `true` only for Delete.

## 6c. Following (Phase 4)
- The **follows** table has one row per pair (follower_id, followee_id). Its primary key stops duplicates and a `check` stops following yourself.
- `followStatsProvider(userId)` loads three things with `await`, one after another: followers, following, and "do I follow them?". They go into a small `FollowStats` class (screen state, not a table, so no `fromMap`).
- After follow/unfollow, `toggleFollow` invalidates **two** providers: the person's stats (their follower count) and **my** stats (my following count).
- `FollowButton` returns `SizedBox.shrink()` on your own page, so the UI never offers a self-follow.
- `PersonRow` is used by the Members tab and both follow lists, so a person looks the same everywhere.
- `Wrap` instead of `Row` for the likes/comments line: if the Arabic text is too wide, it moves to the next line instead of overflowing.

## 6d. Events (Phase 5)
- An **events** row is a workshop or a meetup. A local hobby group is just a repeating meetup, so there is no groups table.
- An **event_rsvps** row means "going". Cancelling deletes the row. The count of rows is `goingCount`.
- **Capacity**: `capacity` null means no limit. The database trigger `check_event_capacity` refuses an RSVP when the event is full; the mock throws `EventException(full)` the same way, and the screen shows "Sorry, this event is full." The button is disabled when `isFull`, but the database check is the real guard (two people could tap at the same time).
- `eventsProvider` keeps the filters as fields on the notifier (`hobbyId`, `governorateId`, `type`). `setFilters` changes them and calls `ref.invalidateSelf()`, so `build` runs again with the new filters.
- After RSVP, `toggleRsvp` invalidates the list, the attendees and the event, so every screen shows the new count.
- The create form uses read-only `TextFormField`s that open `showDatePicker` and `showTimePicker`, so the validators still work on date and time.

## 6e. Reporting (Phase 6)
- A **reports** row says who reported what (`target_type` + `target_id`), why (`reason`), and optional `details`. `target_id` has no foreign key, so the report stays even if the post is deleted.
- RLS lets you insert only your own report with status `open`. The table has no select grant, so the app cannot read reports back. Moderators use the Supabase dashboard.
- `unique (reporter_id, target_type, target_id)`: reporting the same thing twice fails, and the app shows "You already reported this."
- `showReportDialog` returns the message to show. The dialog pops with it, and the caller shows the SnackBar on its own `ScaffoldMessenger`.
- A `PopupMenuButton<VoidCallback>` lets each item carry the function to run, so the menu can mix Edit, Delete and Report.

## 6f. Supabase repositories (Phase 7)
- Each Supabase repository implements the same contract as the mock, so screens and providers did not change. Switching is one flag (`useMockData`).
- **Embedded counts**: `select('*, post_likes(count)')` returns `post_likes: [{count: 3}]`; `embeddedCount` reads the number.
- **Row level security does not throw on update/delete**: it just changes 0 rows. So we add `.select()` and treat an empty result as "not yours".
- **Error codes**: 42501 permission, 23514 check constraint, 23503 foreign key, 23505 unique key, P0001 a message from our own trigger (e.g. "This event is full").
- **Times**: `timestamptz` comes back in UTC; `toLocal()` shows Cairo time. We send `toUtc().toIso8601String()`.
- **Search**: characters like `,` and `(` have a meaning in a PostgREST `or` filter, so `cleanSearch` removes them first.

## 6g. QA and accessibility (Phase 8)
- **Contrast ratio**: (lighter luminance + 0.05) / (darker luminance + 0.05). Text needs at least 4.5:1, icons and borders 3:1. Flutter gives the luminance with `Color.computeLuminance()`.
- The same accent can pass in light mode and fail in dark mode, so `CommunityColors` checks `Theme.of(context).brightness`.
- The regression test pumps every screen in 4 combinations (en/ar × light/dark) on a 320 px phone and checks `tester.takeException()` is null, which catches overflows.
- Error states are tested with a fake repository that throws (a subclass of the mock that overrides one method).
- `ProviderScope` cannot change its overrides between two `pumpWidget` calls, so each fake repository gets its own test.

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
5. *How is "join" stored?* As a row in `user_hobbies`: being in a community is the same as picking the hobby. `CommunityRepository` goes through M3's `UserHobbiesRepository`.
6. *How are notifications created for comments/likes?* Database triggers, never the app.
7. *How do you stop someone editing another person's post?* RLS policy `author_id = auth.uid()` in the database; the mock throws `CommunityException(notOwner)`; the UI only shows Edit/Delete to the owner.
8. *Why can't you reply to a reply?* The database trigger `check_comment_parent` rejects it; the UI hides Reply on replies.
9. *How does the like button update the count everywhere?* The notifier saves the like, then invalidates the providers that show the post, so they load the new count.
10. *Why use `Builder` around the New post button?* To get a `context` under `DefaultTabController`, so `DefaultTabController.of(context).index` tells which tab is open.
11. *Is the member page the same as the Profile tab?* No. The Profile tab is M4's. The member page only shows community things (follows and posts), and M4 can reuse `FollowButton` and `followStatsProvider`.
12. *How do the follower counts update after you follow someone?* `toggleFollow` invalidates both people's `followStatsProvider`, so both load again.

13. *What stops a 13th person joining a 12-place workshop?* The `check_event_capacity` trigger in the database. The app also disables the button, but only the database is safe from two taps at the same moment.
14. *How do the event filters work?* The notifier stores them and rebuilds with `invalidateSelf()`; `getUpcoming` gets them as optional parameters.
15. *Why is the RSVP notification not created by the app?* A database trigger creates it, so it can't be forgotten or duplicated.

16. *Can a user see the reports they sent?* No. The table only grants insert; the reporter-read policy exists, but without a select grant it is never used.
17. *What stops someone spamming reports on one post?* The unique key on (reporter_id, target_type, target_id).

18. *How does the app know you can't edit someone else's post with Supabase?* The update returns no rows (row level security), and the repository turns that into `notOwner`.
19. *Why one extra query for "liked by me"?* The counts come with the posts, but whether *you* liked each one needs your user id; one `inFilter` query covers the whole list.
20. *Why doesn't the community code query `user_hobbies` itself?* A feature never uses another feature's table, so it calls M3's `UserHobbiesRepository`.

21. *How do you know a screen works in Arabic?* A test pumps it with `locale: Locale('ar')` on a small phone and fails on any overflow; the manual plan checks that things mirror.
22. *Why did "Best answer" change color in dark mode?* Sage on the dark card was 1.9:1, unreadable; sand is 5.3:1.
23. *What is in the QA test plan?* How to test, which test file covers what, manual cases with expected results, a Supabase check for row level security with two accounts, and a bug log.
