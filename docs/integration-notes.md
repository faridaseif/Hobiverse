# Integration and redesign notes

Branch: `integration/redesign`. It contains `main` plus M2's work, the links
between the four milestones, Chrome support and the redesign. No table,
migration, policy or Edge Function was changed.

## Changes in each member's code

### M1: marketplace
- `getListings` has a new optional `sellerId`, used for a member's items and your own.
- The seller card opens the seller's community page and has the real Follow button.
- "Message" on an accepted offer opens the chat. "Explore" on the banner opens the starter kit.
- The home governorate starts from your profile.
- Photo uploads go through `lib/core/utils/photo_upload.dart`, so they do not depend on phone files.
- Redesigned: banner, categories, staggered grid, price tags, item page, offer cards.

### M2: community and events
- Being in a community is the same thing as picking the hobby (`user_hobbies`).
- A member's page also shows their clubs, their items and a Message button.
- New "My events" screen, opened from the profile.
- Removed: `AuthorHeader`, `PostTypeBadge`, `PostContent`, `PostStatsRow`, `LikeButton`. `PostTile` now fills the shared `PostCard`.

### M3: discovery, onboarding, feed
- The feed reads M2's repositories (`community_feed_repository.dart`). The feed's own mock data and direct Supabase queries were removed (hard rule 1).
- `UserHobbiesRepository` has `addMyHobby`, `removeMyHobby` and `getMembersByHobby`. Saving your hobbies removes only the ones you dropped.
- Guides open the matching community.
- `EventTicket` moved from the feed to `lib/core/widgets`.
- Changed look in shared widgets: `PostCard`, `ListingCard`, `CategoryTile`, `UserAvatar`, `SectionHeader`, `PillSwitcher`, `EmptyState`.

### M4: auth, profile, chat, notifications, router
- Notifications open the real chat, offer, post, event or profile.
- The profile has My events, My community page and a language switch. Theme and language are remembered (`shared_preferences`, already used by Supabase, is now a direct dependency).
- A chat shows the item it is about, and tapping the name opens the member's page.
- Tab names are translated. The Android release build has the internet permission.
- `useMockCommunity` and `useMockEvents` follow `useMockData` in `lib/core/config/app_mode.dart`. It is false in the app and true only in automated tests.
- `EventsRepository.updateEvent` lets the organizer change an event.

## The look: a hobby club
Each hobby is a club with its own color, icon and pattern. Get them with
`hobbyLook(slug)` in `lib/core/theme/hobby_look.dart`; never pick a color by hand.

| Use | Widget in `lib/core/widgets` |
|---|---|
| A club's color with its pattern | `PatternBox` |
| A club's badge, or its photo in that shape | `HobbyPatch`, `PhotoPatch` |
| An event | `EventTicket`, `Ticket`, `DateStub` |
| A price, "Swap" or "Free" | `PriceTag` |
| A post (question, showcase or discussion) | `PostCard` |
| A finished or confirmed state | `Stamp` |
| A dashed thread line | `Stitches` |
| Press and entrance movement | `TapScale`, `Appear` |

- Use `colorScheme.primary` for small accent text. `AppColors.terracotta` is too light for it.
- Headings use Baloo Bhaijaan 2 and body text uses Cairo. Both cover Arabic.
- New screens go in `test/screens_fit_test.dart`. It checks a 320 px phone in both languages, both themes and with large text.

## Real backend
- M1: `ListingsRepository.getListings` has an `offset`, and the marketplace has "Show more".
- M4: `ChatRepository` has `sendPhoto` and `getPhotoLink` (private bucket, one-day signed links). The inbox updates when a message arrives, and messages that arrive in an open chat are marked read.
- M4: `SessionScope` (lib/core/widgets) rebuilds all state after signing out, so one account's data, filters and searches never show to the next.
- Sample data is in Supabase (`docs/seed-data.md`). `tool/seed.dart` never edits or deletes existing rows.
