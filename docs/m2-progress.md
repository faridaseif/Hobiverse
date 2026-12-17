# M2 progress: community + events (+ QA lead)

_Last updated: 2026-12-17 (Phase 8)_

## Status by phase
| Phase | Scope | Status |
|---|---|---|
| 0 | Repo inspection, environment, baseline | Done |
| 1 | Community models, contracts, mock data, providers | Done |
| 2 | Communities list, search, join/leave, details (Posts / Questions / Members tabs) | Done |
| 3 | Posts, images, showcase, likes, comments + replies, best answer, edit/delete | Done |
| 4 | Follow/unfollow, counts, follower/following lists | Done |
| 5 | Events: list, filters, details, create, RSVP/cancel, capacity | Done |
| 6 | Reporting posts/comments (+ events/profiles if wanted) | Done |
| 7 | Supabase implementations | Done |
| 8 | Tests, QA docs, l10n/dark-mode/regression pass | Done, waiting for review |

## Phase 0 findings

### What exists in my folders
Only stubs: empty `Post`, `Comment`, `Event` models; empty `PostsRepository`, `FollowsRepository`,
`EventsRepository` contracts (+ empty mock and Supabase classes); placeholder screens
`communities_screen`, `community_screen`, `create_post_screen`, `post_details_screen`,
`events_screen`, `event_details_screen`, `create_event_screen`. No providers or widgets.

### Verified infrastructure
- Five-tab shell (go_router). Communities tab already points to `CommunitiesScreen`; no router change needed. Events will open from the Communities screen with `Navigator.push`.
- Schema for my tables exists in `20261207000000_all_feature_tables.sql`: `posts`, `post_images`, `comments`, `post_likes`, `follows`, `events`, `event_rsvps`, `reports`, with RLS + grants.
- DB triggers: event capacity (`This event is full`), reply depth (one level), best answer cleared when a post stops being a question, notifications for comment/like/follow/rsvp (`20261209000000_offers.sql`).
- `mark_best_answer(target_comment_id, is_best)` RPC exists.
- Enums in `enums.dart` match SQL: `PostType {discussion, question, showcase}`, `EventType {workshop, meetup}`, `ReportTarget`, `ReportReason`, `ReportStatus`.
- "Test as" switcher, `mockUserProvider` and `currentUserIdProvider` live in **marketplace (M1)**. Mock users: Farida, Salma, Omar, Youssef.
- Hobby and governorate lists are only available through M1's `hobbyOptionsProvider` / `governorateOptionsProvider`. M3's `HobbiesRepository` and M4's `LocationRepository`, `ProfileRepository`, `AuthRepository` are still empty.
- Shared `PostCard` and `UserAvatar` (M3) are empty stubs.
- Hobby photos exist in `assets/images/hobbies/` (all 10 hobbies).

### Schema facts that shape the implementation
- **No community-membership table.** Communities = the 10 seeded `hobbies`. "Join" needs a home (see decisions).
- **No separate "local group" type.** `event_type` is only `workshop | meetup`.
- Posts: owner may update/delete (all columns). `title` optional (≤200), `body` 1–5000. No `updated_at`.
- Comments: only `body` can be updated by the author; author can delete. Replies only to top-level comments.
- "Recommendation" is **not** a `post_type`; only discussion / question / showcase.
- Reports: insert only; unique per (reporter, target_type, target_id) so a duplicate fails with Postgres `23505`; reporter can read their own reports. **No moderator role in the app**: moderation happens in the Supabase dashboard (CLAUDE.md).
- Events: `governorate_id`, `venue` required; `capacity` null = unlimited; `price` ≥ 0 (0 = free); `ends_at` > `starts_at`; image in `post-images` bucket.
- Notifications are trigger-created: the app must never insert them.

### Environment
- Flutter 3.47.9 (stable). Teammates appear to use a newer SDK: `flutter pub get` rewrites `pubspec.lock` (3 transitive packages downgraded) and `app_localizations.dart`. I restored both; **don't commit those diffs**.
- `.env` was missing, which breaks `flutter test` (it's a declared asset). A placeholder copy of `.env.example` was created locally (gitignored). The app runs on mock data, so real keys are only needed for Phase 7.
- `git fetch` fails: `SSL certificate ... unable to get local issuer certificate` (git uses `http.sslBackend=openssl`). GitHub Desktop may still work.

### Baseline results (before any M2 change)
- `flutter analyze`: 0 errors, 11 `unused_field` warnings (pre-existing `_client` in empty Supabase stubs; 3 are mine and disappear in Phase 7).
- `flutter test`: 53/53 passed (all marketplace tests).

### Branch sync
- Local `m2` == local `origin/main` (bdc95a1). `origin/m2` is 26 commits behind local `m2` (needs a push later, with your approval).
- Could not confirm whether remote `main` has newer commits because fetch failed.

## Decisions (approved 2026-12-15)
- Communities = the 10 seeded hobbies (community id = hobby id).
- Membership sits behind `CommunityRepository`, mock state only. `user_hobbies` (user_id, hobby_id, level; readable by signed-in users, owner writes) fits, but real persistence waits for M4/schema lead approval.
- Recommendations = `discussion` posts; finished projects = `showcase`.
- Local gatherings = `meetup` / `workshop` events. No groups schema.
- Reporting only (Phase 6); moderation in the Supabase dashboard.
- Best answer uses the `mark_best_answer` RPC in Supabase.
- M1's test user, hobby and governorate providers are reused through one bridge file (`community_session_provider.dart`).
- Feature-local widgets while shared `PostCard`/`UserAvatar` are unfinished.
- Never insert notifications; no new migrations, dependencies or unapproved shared-file changes.
- May add `community`/`event`-prefixed keys to both `.arb` files.

## Phase 1: completed
- Models (`community/data/models`): `Post`, `PostImage`, `Comment`, `Follow`, `Community`, plus `CommunityException`/`CommunityError`.
- Contracts: `CommunityRepository` (new), `PostsRepository`, `FollowsRepository`.
- Mock: `mock_community_data.dart` (10 Egyptian sample posts, comments, likes, members, follows), `MockCommunityStore` (shared in-memory state), `MockCommunityRepository`, `MockPostsRepository`, `MockFollowsRepository`.
- The mocks enforce the DB rules: owner-only edit/delete, text limits, one reply level, best answer (question author only, one per post, cleared when the type changes), no self-follow, no duplicate likes/follows/joins, cascade deletes.
- Supabase classes compile against the contracts and throw `UnimplementedError('Phase 7')`.
- Providers: `community_session_provider.dart` (the only bridge to M1), `community_repository_providers.dart` (`useMockCommunity` switch, store kept alive), `communities_provider.dart` (list, search, join/leave; reloads when the test user changes).
- Tests: `community_models_test.dart`, `community_repository_test.dart`, `community_providers_test.dart` (22 tests).

## Phase 2: completed
- `CommunitiesScreen` (Communities tab): title, "Test as" (mock only), `ThemeToggleButton`, rounded search (filters as you type, English or Arabic names), All / Joined `PillSwitcher`, 2-column grid of `CommunityCard`s (hobby photo, name, member count, Join/Joined button with spinner), pull to refresh, loading / empty / error states, SnackBars for join, leave and errors.
- `CommunityScreen(hobbyId)` (opened with `Navigator.push` on the root navigator, above the bottom bar): `CommunityHeader` (photo, member + post counts, join button) and Posts / Questions / Members tabs. Posts = discussion + showcase; Questions = question. Every tab has loading / empty / error states. Handles a deleted community ("not found").
- Providers: `community_details_provider.dart` with three `autoDispose.family` notifiers (details + `toggleJoin`, posts, members). Joining in the details refreshes the list and the members tab.
- Feature-local widgets: `CommunityCard`, `JoinButton`, `CommunitySearchField`, `CommunityHeader`, `CommunityPostsTab`, `CommunityMembersTab`, `PostTile`, `PostTypeBadge`, `PersonAvatar`, `communityErrorMessage`.
- Bridge: `community_session_provider.dart` also re-exports M1's `DevUserSwitcher`.
- Strings: 26 `community*` keys (`communityLeave` is reserved for the leave confirmation later) in `app_en.arb` + `app_ar.arb` (Egyptian Arabic, Arabic plural forms). Reuses existing `postedAgo`, `you`, `clearSearch`, `somethingWentWrong`, `tryAgain`.
- Generated l10n: the older SDK rewrites the header of `app_localizations.dart`; I put the committed header back, so the diff only adds the new strings.
- Tests: `test/communities_screen_test.dart` (10 widget tests: list, search empty state, join + Joined filter, tabs, leave updates members, error + retry, small phone in en/ar × light/dark).
- Left for later phases at the time: post details, likes and "New post" (done in Phase 3), follow from Members (Phase 4).

## Phase 3: completed
- `CreatePostScreen(hobbyId, post?, initialType)`: one form for new and edited posts. `DropdownButtonFormField` for the type (with a hint that recommendations are discussions and finished projects are showcases), optional title, required body, validators using `Post.maxTitle` / `Post.maxBody`, up to `Post.maxPhotos` (4) photos from camera or gallery, `AppButton` with a spinner. Editing changes type, title and text; photos stay as posted (noted on the form).
- Photos: M1's `PhotoPicker` (imageQuality 70, maxWidth 1080) through the bridge, so tests use a fake. `PostPhoto` shows assets, URLs or picked files. The mock keeps file paths; Supabase will upload to `post-images/{user_id}/...` in Phase 7.
- `PostDetailsScreen(postId)`: full post with all photos, like button, comment count; owner-only Edit/Delete menu with an `AlertDialog` confirmation; comments with one level of replies (indented from the start edge, so RTL works), "Replying to …" with cancel, owner-only Edit (dialog with validator) / Delete (confirmation, removes replies); on questions the header says Answers, the best answer is shown first with a sage border, and only the question author sees Mark / Remove best answer. Pull to refresh; loading / empty / error / deleted states.
- Lists: `PostTile` opens the details and has a working `LikeButton`. Community page has a "New post" button; from the Questions tab it starts a question.
- Providers: `post_providers.dart` (`postDetailsProvider`, `postCommentsProvider`, both `autoDispose.family`); `CommunityPostsNotifier` gained `toggleLike` and `createPost`. Every change refreshes the counts on the list, header and community grid.
- Rules shared by form and mock: `Post.maxTitle/maxBody/maxPhotos`, `Comment.maxBody`. `communityErrorMessage` now maps every `CommunityError`.
- 40 new strings in both `.arb` files (reused `edit`, `delete`, `cancel`, `saveChanges`, `addPhotos`, `removePhoto`, `photoFailed`, `camera`, `gallery`).
- Tests: `test/posts_screens_test.dart` (9 widget tests: create showcase with photo + validation, question default from the Questions tab, like/unlike, comment + reply + edit + delete, best answer by the author, no best-answer option for others, author edits and deletes, small dark phone in en/ar).
- Notifications for comments and likes come from the database triggers; the app does not create them.

## Phase 4: completed
- `CommunityMemberScreen(userId)`: a hobbyist's page in the communities, with avatar, name, follower and following counts (tap to open the lists), Follow / Following button, and their posts (open, like). Opened from post authors, comment avatars, Members rows, follower lists, and the new "My community page" button on the Communities top bar. It is **not** M4's profile: no bio, photo or settings.
- `FollowListScreen(userId, showFollowing)`: Followers and Following tabs; each row is a `PersonRow` (avatar, name, Follow button or "You"); empty states for both tabs.
- `FollowButton(userId)`: reusable, hidden on your own page (no self-follow), spinner while saving, SnackBars for follow, unfollow and errors. M4 can use it on the profile screen, and M1 can replace the "Following is coming soon" placeholder on the seller card with it.
- Members tab rows now have Follow buttons and open the member page.
- `follow_providers.dart`: `followStatsProvider(userId)` (followers, following, followed-by-me, `toggleFollow` which also refreshes your own counts) and `memberPostsProvider(userId)` (posts by author, `toggleLike`).
- New `AuthorHeader` (tappable author on post cards and the post page) and `PostStatsRow` (likes and comments in a `Wrap`). The Wrap fixes an overflow the Arabic small-phone test found on post cards with longer counts.
- 11 new strings in both `.arb` files; reuses the existing `follow` and `you`.
- Follow notifications come from the database trigger; the app does not create them.
- Tests: `test/follow_screens_test.dart` (9 widget tests: unfollow + follow with counts, own page without button, new member with zero counts and no posts, follower/following lists and navigation, empty lists, follow from Members, author tap, small dark phone in en/ar).

## Phase 5: completed
- `Event` model (all columns of `events`, plus `goingCount` and `isGoing`, with `isFull` and `spotsLeft`), `EventException` (notSignedIn, notFound, notOwner, full, invalid).
- `EventsRepository` contract: `getUpcoming({hobbyIds, governorateId, type, limit})` (the M3 contract), `getEventById`, `createEvent`, `deleteEvent`, `rsvp`, `cancelRsvp`, `getAttendeeIds`, `getImageUrl`. The mock enforces the database rules: capacity (like the `check_event_capacity` trigger), RSVP twice does nothing, organizer-only delete, title/venue/description limits, `ends_at > starts_at`, capacity > 0, price >= 0. The Supabase class is a Phase 7 stub.
- 8 sample events in Cairo, Giza and Alexandria with dates relative to today (one in the past, one full: "Sourdough basics", 2 of 2).
- Providers: `eventsProvider` (filters hobby, governorate, type; `createEvent`), `eventDetailsProvider(id)` (`toggleRsvp`, `deleteEvent`), `eventAttendeesProvider(id)`. The current user comes from the community bridge.
- `EventsScreen`: All / Workshops / Meetups switcher, hobby and governorate dropdowns, cards with photo, type, price, time, place and "spots left / Full / You're going", pull to refresh, empty state with "Clear filters", "Create event" button. Opened from the Communities top bar (calendar icon) and from each community page (filtered to that hobby).
- `EventDetailsScreen`: organizer (opens the member page), when, where, price, places ("3 of 12 places taken" or "No limit"), description, who is going, and a bottom button: "I'm going", "Cancel my RSVP", or a disabled "Full". The organizer can cancel (delete) the event after a confirmation.
- `CreateEventScreen`: type, hobby, title, description, governorate, venue, date and start/end time pickers, places (empty = no limit), price (0 = free), one optional photo, all with validators. Local hobby groups are meetups (helper text says so).
- `PostPhotosField` got an optional `maxPhotos` (events use 1).
- 57 `event*` strings in both `.arb` files, with Arabic plurals for "spots left".
- RSVP notifications come from the database trigger; the app does not create them. Venues are exact, as decided.
- Not done: editing an event (the contract has no update yet), map pin / lat-lng (needs M4's location picker).
- Tests: `test/events_repository_test.dart` (9: round trip, upcoming order, filters, RSVP/cancel, full event, organizer delete, create limits, signed out, provider filters + create) and `test/events_screens_test.dart` (9: list order, filters + clear, RSVP and cancel, full event, organizer cancels, no menu for others, form validation, small dark phone in en/ar).

## Phase 6: completed
- `Report` model (all columns of `reports`) and `ReportsRepository.report({targetType, targetId, reason, details})`. Other members can use the same contract for listings and messages.
- The app can only file reports: the database grants insert but not select, so there is no "my reports" list. Moderators work in the Supabase dashboard (approved decision). The mock follows the table: one report per person per target (`CommunityError.alreadyReported`, the unique key; error 23505 in Phase 7), details up to 1000 characters, status always `open`. The Supabase class is a Phase 7 stub.
- `ReportDialog` (`showReportDialog`): an `AlertDialog` with a reason dropdown (spam, scam, inappropriate, harassment, other), optional details with a validator, Cancel and Send; a SnackBar says "sent" or "You already reported this."
- Report is in the 'More actions' menu of someone else's post, comment, event and member page. It never appears on your own content; your own post or comment menu keeps Edit and Delete, and your own event keeps Cancel event.
- 16 `communityReport*` strings in both `.arb` files.
- Tests: `test/reports_test.dart` (9: round trip, one report per target, long details and signed out, report a post twice with validation and cancel, a comment, a member but not yourself, an event, the dialog on a small dark phone in en/ar). Post and event tests now find the right menu (app bar or a specific comment), because other people's content has a menu too.

## Phase 7: completed
- Real Supabase versions of all five M2 repositories: posts (with photos, likes, comments, replies, best answer through the `mark_best_answer` RPC), community, follows, events (with RSVPs) and reports. Each one gets the client from `supabaseProvider` and relies on row level security and the triggers; it never uses the service_role key.
- Counts come from PostgREST embedded counts (`post_likes(count)`, `comments(count)`, `event_rsvps(count)`), plus one query for "liked by me" / "I'm going". No new columns, views or migrations.
- Writes check the result: an update or delete that changes no row (row level security) becomes `notOwner`. Comments only update `body` (the column grant). Reports are inserted without asking for the row back (no read grant).
- Database errors are mapped to the same `CommunityException` / `EventException` as the mock (`supabase_community_helpers.dart`, `SupabaseEventsRepository.eventError`): 42501 not owner, 23514 invalid text, 23503 not found, 23505 duplicate (ignored for likes, follows and RSVPs; "already reported" for reports), and the trigger messages for replies, best answers and "This event is full".
- Photos go to the `post-images` bucket under `{user_id}/{post_id}/` (posts) and `{user_id}/events/` (events). A failed photo upload removes the half-made post; deleting a post or event also removes its files.
- Event times are sent as UTC and shown in local time (`Event.fromMap` uses `toLocal()`).
- Communities: the shared `hobbies` table (reference data, as M1 also reads it) and counts from `posts`. **Membership is not saved yet** (approved decision): joins are kept in memory for the session, and a community's members are the people who posted in it plus you if you joined. Saving it needs M4's approval to use `user_hobbies`.
- `useMockCommunity` and `useMockEvents` are still `true`. Switching them to `false` also needs M4's real sign-in (`communityCurrentUserProvider` still follows M1's mock user) and `ProfileRepository` for names (`communityUserName` uses mock names).
- Not tested against a live Supabase project (the local `.env` is a placeholder). `test/supabase_mapping_test.dart` (7 tests) checks row mapping, embedded counts, local event times, error mapping and search cleanup without a network.

## Phase 8: completed
- Audit of all M2 code: no hard-coded UI strings, colors or sizes, no left/right-only layout (only the dev mock data has literal sample text). English and Arabic have the same keys and placeholders.
- Dark-mode contrast fixes (measured with the WCAG formula): sage text on dark cards was 1.9:1, red "Full" 1.3:1, the liked heart 2.7:1. New `CommunityColors` (positive, liked) picks sand in dark mode; "Full" uses the theme's error color; M2's "New post" and "Create event" buttons use terracottaDark (4.6:1).
- Arabic: "1 going" now has a singular form ("واحد رايح").
- `test/m2_regression_test.dart`: all 10 M2 screens in English and Arabic, light and dark, at 320 px wide; loading, deleted ("This post was deleted.", "This event was cancelled.") and error states with Try again; accent colors at least 4.5:1 on cards in both themes; en/ar strings and placeholders match.
- `docs/m2-qa-test-plan.md`: how to test, the automated test map, 36 manual test cases, 8 Supabase checks for two accounts, the bug log, known issues for other members, and a "before you share" checklist.
- Not done: the live Supabase check (section 4 of the QA plan), which needs a real project and M4's sign-in.

## Testing results
- Phase 1: `dart format` done. `flutter analyze`: 0 errors, 12 `unused_field` warnings (11 pre-existing + `supabase_community_repository.dart`, gone in Phase 7). `flutter test --no-pub`: 75/75 passed.
- Phase 2: `dart format lib test` (0 changed). `flutter analyze --no-pub`: 0 errors, same 12 `unused_field` warnings. `flutter test --no-pub`: 85/85 passed.
- Phase 3: `dart format lib test` (0 changed). `flutter analyze --no-pub`: 0 errors, same 12 `unused_field` warnings. `flutter test --no-pub`: 94/94 passed.
- Phase 4: `dart format lib test` (0 changed). `flutter analyze --no-pub`: 0 errors, same 12 `unused_field` warnings. `flutter test --no-pub`: 103/103 passed.
- Phase 5: `dart format lib test` (0 changed). `flutter analyze --no-pub`: 0 errors, same 12 `unused_field` warnings. `flutter test --no-pub`: 121/121 passed.
- Phase 6: `dart format lib test` (0 changed). `flutter analyze --no-pub`: 0 errors, 13 `unused_field` warnings (the 12 before + the `supabase_reports_repository.dart` stub, gone in Phase 7). `flutter test --no-pub`: 130/130 passed. `flutter gen-l10n` also rewrites `pubspec.lock` with the older SDK; it was restored with `git checkout`.
- Phase 7: `dart format lib test` (0 changed). `flutter analyze --no-pub`: 0 errors, 8 `unused_field` warnings, all in other members' stub repositories (M2 has none now). `flutter test --no-pub`: 137/137 passed.
- Phase 8: `dart format lib test` (0 changed). `flutter analyze --no-pub`: 0 errors, the same 8 `unused_field` warnings in other members' stubs. `flutter test --no-pub`: 147/147 passed.
- Without `--no-pub`, the older SDK regenerates `pubspec.lock` + `app_localizations.dart`, and 6 marketplace Arabic/small-phone layout tests then fail. With the committed files they pass. Not caused by M2 code.

## Dependencies on other members
- M4: approval to save community membership in `user_hobbies`, real sign-in for `communityCurrentUserProvider`, and names from `ProfileRepository`, before `useMockCommunity` / `useMockEvents` can be switched off.
- M4: real auth (`currentUser`), `ProfileRepository.getProfile(id)` for names/avatars, maybe membership via `user_hobbies`. M4 can show follow counts and `FollowButton` on the profile screen through `FollowsRepository` / `followStatsProvider`.
- M3: the feed can call `EventsRepository.getUpcoming({hobbyIds, governorateId})` through `eventsRepositoryProvider`.
- M4: a venue map pin (lat/lng) once the location picker exists.
- M1 (optional): listings and chat messages can be reported with `ReportsRepository` and `showReportDialog` (`ReportTarget.listing`, `ReportTarget.message`).
- M1 (optional): the seller card's "Follow" placeholder can use `FollowButton`.
- M3: `PostCard`, `UserAvatar`, `HobbiesRepository`.
- M1: reuse of `currentUserIdProvider`, `mockUserProvider`, `DevUserSwitcher`, `PhotoPicker`, hobby/governorate options (read-only, all through `community_session_provider.dart`).

## Known issues
- M1 / M3: the Marketplace floating button uses white on terracotta (3.3:1); sage text on the cream page is 4.3:1. Reported in the QA plan, not changed (not M2's files).
- Git SSL fetch failure (local machine config).
- SDK version mismatch with teammates: test with `flutter test --no-pub` and restore `pubspec.lock` / `app_localizations.dart` before committing, or upgrade Flutter to the team's version.
- Editing a post cannot add or remove photos yet (the schema allows it; left out to keep the form simple).

## Next phase
All M2 phases are done. Left: the live Supabase check with two test accounts (QA plan section 4) once M4's sign-in is ready, and M4's decision on `user_hobbies` for saving community membership.
