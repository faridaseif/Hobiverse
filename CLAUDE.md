# Hobiverse: project context for Claude Code

## What the app is
Hobiverse is a mobile app for Egypt that combines a **hobby marketplace** (buy, sell, swap or give away hobby items) with **hobby discovery** (beginner guides and budget-based starter kits) and **hobby communities** (posts, Q&A, project showcases, local meetups).
Tagline: "Find your hobby. Find your people. Find your stuff."
Hobby categories: photography, art, crochet, music, gaming, baking, plants, sports, LEGO, crafts.

## Tech stack (fixed: do not suggest alternatives)
- **Flutter** (Dart 3, Material 3) + **Supabase** (Auth, Postgres, Storage, Realtime, Edge Functions)
- State: **flutter_riverpod** · Routing: **go_router** (StatefulShellRoute bottom nav)
- Models: **freezed + json_serializable** (run `dart run build_runner build`)
- Images: image_picker, flutter_image_compress (compress before upload), cached_network_image
- Location: geolocator + governorate picker · Maps: flutter_map (OpenStreetMap)
- Push: firebase_messaging + a Supabase Edge Function (Supabase has no native push)
- Languages: **English + Arabic (RTL)** via flutter_localizations / intl, strings in `lib/l10n/*.arb`
- Config: `.env` loaded with flutter_dotenv (SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY). Never use or commit the service_role key.

## Folder structure (feature-first)
```
lib/core/        constants/ (enums, bucket names) router/ supabase/ theme/ utils/ widgets/
lib/features/<feature>/
  data/models/            freezed models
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
| M1 | marketplace (listings, sell/swap/giveaway, swap offers, saved items, reviews) | Database schema lead |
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
  - M1: listings, listing_images, swap_offers, saved_listings, reviews
  - M2: posts, post_images, comments, post_likes, follows, events, event_rsvps, reports
  - M3: hobby_guides
- Notifications: **database triggers create every row** (type: message, swap_offer, comment, like, follow, rsvp, review). The app never inserts into `notifications`; it only reads, marks as read and deletes. M4's trigger on `notifications` + Edge Function sends the push.

## Database decisions (final)
**Everyone**
- Some writes go through a database function (`supabase.rpc(...)`), because direct writes are blocked: `open_conversation`, `register_device_token`, `mark_best_answer`.
- Profile and listing coordinates are rounded to about 1 km, because every signed-in user can read them. Event venues are exact.
- Notifications store no text. The app builds it from `type` + `actor_id` in the user's language. `entity_id` is what to open: message → conversation, swap_offer → swap offer, comment/like → post, rsvp → event, review → review, follow → null (open the actor's profile). The target may have been deleted, so handle "not found".

**M1: marketplace**
- Price: `sell` > 0, `giveaway` = 0 (so budget filters include giveaways), `swap` = null.
- Swap offers: one pending offer per user per listing. The offerer can cancel; the seller can accept or decline. Accepting sets both listings to `reserved`, and fails if either is no longer active. The seller sets `sold`.
- Reviews are allowed between the seller and the other person when (a) the listing is `sold` and both have messaged in a chat about it, or (b) the seller accepted that person's swap offer on it. One review per person per listing.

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
- Branches: `main` (protected) plus one long-lived branch per member: `m1`, `m2`, `m3`, `m4`. There is no `develop` branch and there are no feature branches.
- Each member works on their own branch and opens a PR into `main` when a feature works. PRs need 1 approval.
- Before starting new work, pull `main` into your branch: `git switch m<n>`, `git pull`, `git pull origin main`.
- Merge PRs with **Create a merge commit** (not squash or rebase), and don't delete the `m<n>` branch afterwards.
- Before finishing a task, run: `dart format lib test`, `flutter analyze`, `flutter test`.
- Keep changes inside the feature you were asked to work on. If another module's contract needs to change, say so instead of editing it.
