# M2 progress: community + events (+ QA lead)

_Last updated: 2026-12-17 (Phase 2)_

## Status by phase
| Phase | Scope | Status |
|---|---|---|
| 0 | Repo inspection, environment, baseline | Done |
| 1 | Community models, contracts, mock data, providers | Done |
| 2 | Communities list, search, join/leave, details (Posts / Questions / Members tabs) | Done, waiting for review |
| 3 | Posts, images, showcase, likes, comments + replies, best answer, edit/delete | Not started |
| 4 | Follow/unfollow, counts, follower/following lists | Not started |
| 5 | Events: list, filters, details, create, RSVP/cancel, capacity | Not started |
| 6 | Reporting posts/comments (+ events/profiles if wanted) | Not started |
| 7 | Supabase implementations | Not started |
| 8 | Tests, QA docs, l10n/dark-mode/regression pass | Not started |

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
- Not yet: tapping a post (details in Phase 3), like button (Phase 3), create-post button (Phase 3), follow from Members (Phase 4).

## Testing results
- Phase 1: `dart format` done. `flutter analyze`: 0 errors, 12 `unused_field` warnings (11 pre-existing + `supabase_community_repository.dart`, gone in Phase 7). `flutter test --no-pub`: 75/75 passed.
- Phase 2: `dart format lib test` (0 changed). `flutter analyze --no-pub`: 0 errors, same 12 `unused_field` warnings. `flutter test --no-pub`: 85/85 passed.
- Without `--no-pub`, the older SDK regenerates `pubspec.lock` + `app_localizations.dart`, and 6 marketplace Arabic/small-phone layout tests then fail. With the committed files they pass. Not caused by M2 code.

## Dependencies on other members
- M4: real auth (`currentUser`), `ProfileRepository.getProfile(id)` for names/avatars, maybe membership via `user_hobbies`.
- M3: `PostCard`, `UserAvatar`, `HobbiesRepository`.
- M1: reuse of `currentUserIdProvider`, `mockUserProvider`, `DevUserSwitcher`, hobby/governorate options (read-only).

## Known issues
- Git SSL fetch failure (local machine config).
- SDK version mismatch with teammates: test with `flutter test --no-pub` and restore `pubspec.lock` / `app_localizations.dart` before committing, or upgrade Flutter to the team's version.

## Next phase
Phase 3 (create/edit/delete posts with images, post details, likes, comments + replies, best answer), after review.
