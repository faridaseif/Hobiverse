# Hobiverse: project context for Claude Code

## What the app is
Hobiverse is a mobile app for Egypt that combines a **hobby marketplace** (buy, sell, swap or give away hobby items) with **hobby discovery** (beginner guides and budget-based starter kits) and **hobby communities** (posts, Q&A, project showcases, local meetups).
Tagline: "Find your hobby. Find your people. Find your stuff."
Hobby categories: photography, art, crochet, music, gaming, baking, plants, sports, LEGO, crafts.

## Code style: course-friendly (all members must follow)
- **Models:** don't use freezed or json_serializable. Models are plain Dart classes with `final` fields, a constructor with named required parameters, a `factory fromMap(Map<String, dynamic>)` and `toMap()`.
- **State:** Riverpod only: `Notifier`/`AsyncNotifier` with `NotifierProvider`/`AsyncNotifierProvider`, `ConsumerWidget`/`ConsumerStatefulWidget`, `ref.watch`/`ref.read`. No code generation (no riverpod_generator).
- **Navigation:** inside a feature, use `Navigator.push` + `MaterialPageRoute`. go_router is only for the bottom-nav tabs.
- **Widgets:** use the ones taught in the course: `Scaffold`, `AppBar`, `GridView.builder`/`ListView.builder`, `Card`, `ListTile`, `Form` + `TextFormField` with validators, `DropdownButtonFormField`, `RefreshIndicator`, `Dismissible`, `CachedNetworkImage`, `SnackBar`, `AlertDialog`, `CircularProgressIndicator`.
- **Async:** use `async`/`await` with `try`/`catch`. No complex stream transformations, extension methods, or generics beyond `List<T>`/`Future<T>`.
- **Images:** compress with image_picker: `imageQuality: 70` and `maxWidth: 1080`.
- **Light and dark mode:** put `ThemeToggleButton` (lib/core/widgets) at the top of your main screen (Feed, Communities, Messages, Profile), as the Marketplace top bar does. Check your screens in both modes.
- **Files and comments:** keep each file short. Add a short comment above every class and public method explaining what it does in plain English.

## Tech stack (fixed: do not suggest alternatives)
- **Flutter** (Dart 3, Material 3) + **Supabase** (Auth, Postgres, Storage, Realtime, Edge Functions)
- State: **flutter_riverpod** · Routing: **go_router** (StatefulShellRoute bottom nav)
- Models: plain Dart classes with `fromMap`/`toMap` (no code generation)
- Images: image_picker (compresses before upload), cached_network_image
- Location: geolocator + governorate picker · Maps: flutter_map (OpenStreetMap)
- Push: firebase_messaging + a Supabase Edge Function (Supabase has no native push)
- Languages: **English + Arabic (RTL)** via flutter_localizations / intl, strings in `lib/l10n/*.arb`
- Config: `.env` loaded with flutter_dotenv (SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY). Never use or commit the service_role key.

## Folder structure (feature-first)
```
lib/core/        constants/ (enums, bucket names) router/ supabase/ theme/ utils/ widgets/
lib/features/<feature>/
  data/models/            plain Dart models
  data/repositories/      <x>_repository.dart (abstract contract)
                          mock_<x>_repository.dart (fake data)
                          supabase_<x>_repository.dart (real impl)
  presentation/screens/ widgets/ providers/
supabase/migrations/      YYYYMMDDHHMMSS_description.sql
supabase/seed.sql         governorates (27), hobbies, sample data
supabase/functions/       edge functions
```

## Team ownership
| Member | Features | Cross-cutting role |
|---|---|---|
| M1 | marketplace (listings, sell/swap/giveaway, offers, saved items, reviews) | Database schema lead |
| M2 | community (posts, comments, likes, Q&A, follows, reports), events (workshops, meetups, RSVP) | QA / testing lead |
| M3 | discovery (hobby guides, starter kits), onboarding, feed | UI/UX lead: theme + shared widgets |
| M4 | auth, profile, location, chat (realtime), notifications, router | Architecture & DevOps lead |

## Hard rules (always follow)
1. **A feature never queries another feature's tables.** It uses that feature's repository interface only.
2. Every repository has an **abstract contract + mock + Supabase implementation**. Expose it with a Riverpod provider so the mock and real versions can be swapped.
3. Get the Supabase client through `supabaseProvider` (lib/core/supabase), never `Supabase.instance` in features.
4. **No hard-coded colors, sizes or user-facing strings.** Use `AppColors`, `AppTheme`, `AppSpacing`, `AppRadius` and the l10n `.arb` files (add both `en` and `ar`). Layouts must work in RTL.
5. Reuse the shared widgets in `lib/core/widgets` (AppButton, ListingCard, PostCard, EmptyState, LoadingState, ErrorState, ...) before creating new ones.
6. Every screen handles **loading, empty and error** states.
7. Enums in `lib/core/constants/enums.dart` must match the Postgres enums in the migrations (Dart camelCase ↔ SQL snake_case, e.g. `likeNew` ↔ `like_new`).
8. Database changes go in a **new migration file**. Never edit an existing one that's merged.

## Database conventions
- `uuid` primary keys (`gen_random_uuid()`), `created_at timestamptz default now()`, snake_case.
- **RLS enabled on every table**, plus explicit `grant`s: a new table needs both, or the app gets "permission denied". Signed-in users can read public content (listings, posts, events, profiles); only the owner (`auth.uid()`) can insert, update or delete their rows. Messages are visible only to conversation members.
- Storage buckets: `avatars`, `listing-images`, `post-images`, `chat-images`. Object paths start with `{user_id}/`; chat images use `{user_id}/{conversation_id}/`. Avatar, listing and post images are viewable by anyone with the URL; `chat-images` is private (use signed URLs). Max 5 MB, JPEG/PNG/WebP only.
- Tables (all created in `supabase/migrations`):
  - shared: governorates, hobbies
  - M4: profiles, user_hobbies, conversations, conversation_members, messages, notifications, device_tokens
  - M1: listings, listing_images, offers, saved_listings, reviews
  - M2: posts, post_images, comments, post_likes, follows, events, event_rsvps, reports
  - M3: hobby_guides
- Notifications: **database triggers create every row** (type: message, swap_offer, comment, like, follow, rsvp, review). The app never inserts into `notifications`; it only reads, marks as read and deletes. M4's trigger on `notifications` + Edge Function sends the push.

## Database decisions (final)
**Everyone**
- Some writes go through a database function (`supabase.rpc(...)`), because direct writes are blocked: `open_conversation`, `register_device_token`, `mark_best_answer`, `complete_offer`.
- Profile and listing coordinates are rounded to about 1 km, because every signed-in user can read them. Event venues are exact.
- Notifications store no text. The app builds it from `type` + `actor_id` in the user's language. `entity_id` is what to open: message → conversation, swap_offer → offer (buy, swap or free), comment/like → post, rsvp → event, review → review, follow → null (open the actor's profile). The target may have been deleted, so handle "not found".

**M1: marketplace**
- Buyer: `listings.buyer_id` is who is getting the item. Accepting an offer records it. Without an accepted offer, marking a listing `sold` saves someone from `listing_buyer_candidates(about_listing_id)` (people with a chat about it), or null for someone outside Hobiverse. A completed deal cannot be reopened or changed.
- Price: `sell` > 0, `giveaway` = 0 (so budget filters include giveaways), `swap` = null.
- Offers (`offers.type`): `buy` on a `sell` listing and `free` on a `giveaway` (optional message, no offered listing), `swap` on a `swap` listing (a listing, a message, or both). One pending offer per user per listing. The offerer can cancel; the seller can accept or decline. Accepting sets the listing (both, for a swap) to `reserved`, records the buyer, declines the other pending offers on it, and fails if a listing is no longer active. `complete_offer(offer_id)` sets them to `sold`: the seller, or either person in a swap.
- Reviews are allowed only between the seller and the recorded buyer, after the listing is `sold`, when they agreed through an accepted offer or both messaged in a chat about it. One review per person per listing.

**M2: community, events**
- Comments have one level of replies (`parent_id` must be a top-level comment on the same post).
- Best answer: `mark_best_answer(target_comment_id, is_best)`. Post author only, `question` posts only, one per post.
- An RSVP row means "going"; cancelling deletes it. The database rejects RSVPs to a full event.
- Reports are handled in the Supabase dashboard; there is no in-app moderation.

**M3: discovery, onboarding, feed**
- Starter-kit essentials are in `hobby_guides.starter_items` (JSON): `[{name_en, name_ar, est_price, essential}]`. Match them to real items through `ListingsRepository`.
- `governorates` and `hobbies` are readable before sign-in. Guides are read-only in the app.

**M4: auth, profile, chat, notifications**
- A trigger creates the profile row at sign-up, so **update** the profile and never insert or upsert it. Pass `username`, `full_name` and `avatar_url` in the sign-up `data`. A missing or taken username becomes `user_xxxxxxxxxxxx`, so let the user change it in onboarding.
- One conversation per pair of users **per listing**. Always use `open_conversation(other_user_id, about_listing_id)`; it returns the existing one or creates it.
- Register push tokens with `register_device_token(device_token, device)` after every sign-in, and delete the token on sign-out.

## Cross-module contracts
- M4 → all: AuthRepository.currentUser, ProfileRepository.getProfile(id), LocationService (current governorate, nearby search)
- M1 → M3: ListingsRepository.getListings({hobbyIds, maxPrice, governorateId, type, limit})
- M2 → M3: PostsRepository.getPosts({hobbyIds, limit}), EventsRepository.getUpcoming({hobbyIds, governorateId})
- M4 → M1/M2: ChatRepository.openConversation(otherUserId, listingId?)

## Workflow
- Each member works on their own branch (`m1`, `m2`, `m3`, `m4`) and only in their own feature folders (see the ownership table).
- To share work, merge your branch into `main` directly and push.
- A few files are shared by design: `lib/l10n/*.arb`, `pubspec.yaml` and `supabase/migrations/`. Add only what your feature needs. `lib/core/` belongs to M3 (theme, widgets) and M4 (router, the rest): ask the owner before changing it.

You don't need to type git commands. Give Claude Code one of these two prompts:

### "Save and share my work"
Puts your work on GitHub and into `main`, so the team can get it.
1. Checks that you're on your own branch.
2. Runs `dart format lib test`, `flutter analyze` and `flutter test`. Errors or failing tests stop here: nothing is shared until they're fixed.
3. Commits your changes and pushes your branch.
4. Merges the latest `main` into your branch, and checks again if anything came in.
5. Merges your branch into `main`, pushes, and switches back to your branch.

### "Get the team's latest work"
Brings what others have shared into your branch. Run it before starting something new.
1. Checks that you're on your own branch, and commits any unfinished changes there first.
2. Pulls your branch, then merges the latest `main` into it.
3. Runs `flutter pub get`.
4. Tells you what changed, including any new migration. It doesn't touch the database.

If a merge has a conflict in another member's files, stop and ask that member. Never force-push.

## Before finishing a task
- Run: `dart format lib test`, `flutter analyze`, `flutter test`.
- Keep changes inside the feature you were asked to work on. If another module's contract needs to change, say so instead of editing it.
