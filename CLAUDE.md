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
- **RLS enabled on every table.** Signed-in users can read public content (listings, posts, events, profiles); only the owner (`auth.uid()`) can insert, update or delete their rows. Messages are visible only to conversation members.
- Storage buckets: `avatars`, `listing-images`, `post-images`, `chat-images`. Object paths start with `{user_id}/`.
- Planned tables:
  - shared: governorates, hobbies
  - M4: profiles, user_hobbies, conversations, conversation_members, messages, notifications, device_tokens
  - M1: listings, listing_images, swap_offers, saved_listings, reviews
  - M2: posts, post_images, comments, post_likes, follows, events, event_rsvps, reports
  - M3: hobby_guides
- Notifications: features insert a row into `notifications` (type: message, swap_offer, comment, like, follow, rsvp, review). M4's trigger + Edge Function sends the push.

## Cross-module contracts
- M4 → all: AuthRepository.currentUser, ProfileRepository.getProfile(id), LocationService (current governorate, nearby search)
- M1 → M3: ListingsRepository.getListings({hobbyIds, maxPrice, governorateId, type, limit})
- M2 → M3: PostsRepository.getPosts({hobbyIds, limit}), EventsRepository.getUpcoming({hobbyIds, governorateId})
- M4 → M1/M2: ChatRepository.openConversation(otherUserId, listingId?)

## Workflow
- Branches: `main` (protected) ← `develop` ← `feature/m<n>-<short-name>`. PRs need 1 approval.
- Before finishing a task, run: `dart format lib test`, `flutter analyze`, `flutter test`.
- Keep changes inside the feature you were asked to work on. If another module's contract needs to change, say so instead of editing it.
