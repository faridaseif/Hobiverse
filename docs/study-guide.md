# Study guide for the discussion

Which files each member should study, in reading order. The file names are links.
The code is on the branch `integration/redesign`.

**How to use it**
1. Everyone reads part 0.
2. Read your own part. **Must know** means you can open the file and explain it
   line by line. **Skim** means you know what it is for.
3. Do your demo once on a phone or in Chrome.
4. Answer your questions aloud without looking.

| Member | Studies | Strongest on criteria |
|---|---|---|
| [M1](#m1-marketplace) | Marketplace, offers, reviews, database design | 6 forms, 8 backend, 9 camera |
| [M2](#m2-community-events-drafts-translation) | Communities, posts, events, map, drafts, translation, testing | 5 state, 7 local storage, 8 backend |
| [M3](#m3-discovery-onboarding-feed-checklists-theme) | Guides, starter kits, AI finder and planner, checklists, feed, design | 3 design, 5 state, 7 local storage |
| [M4](#m4-sign-in-profile-chat-notifications-location-navigation) | Sign-in, profile, chat, notifications, location, navigation | 2 navigation, 6 forms, 8 backend, 9 GPS |

The criteria and their marks are in [grading-matrix.md](grading-matrix.md).

---

## 0. Everyone

The instructor can ask anyone about these.

| Read | Know this |
|---|---|
| [main.dart](../lib/main.dart) | Loads `.env`, starts Supabase, then runs the app |
| [app_mode.dart](../lib/core/config/app_mode.dart) | `useMockData` is `false` in the app and `true` only in the automated tests |
| [app_router.dart](../lib/core/router/app_router.dart) | The five tabs, and the login redirect |
| [local_database.dart](../lib/core/database/local_database.dart), [local_schema.dart](../lib/core/database/local_schema.dart) | SQLite on the phone: drafts and checklists only |
| [enums.dart](../lib/core/constants/enums.dart) | Dart enums that match the database enums |
| [grading-matrix.md](grading-matrix.md) | Where each mark is shown, and what is not verified yet |

**The path of the data, the same in every feature**

```
Screen  ->  Provider (Riverpod)  ->  Repository (contract)  ->  Supabase or SQLite
        <-  loading / error / data  <-  model made by fromMap  <-
```

**Questions anyone can get**
- *Why a repository?* The screen doesn't know where the data comes from. The tests
  use a mock version of the same contract, without internet.
- *`ref.watch` or `ref.read`?* `watch` in `build`, to redraw when the value changes.
  `read` in a button, to use it once.
- *`Notifier` or `AsyncNotifier`?* `Notifier` has its value at once. `AsyncNotifier`
  loads it, so its state is loading, error or data.
- *What is in SQLite and what is in Supabase?* Private, unfinished things stay on the
  phone (drafts, checklists). Everything shared is in Supabase.
- *What protects the data?* Row Level Security: the database checks every row. Hiding
  a button is only design.
- *Why Supabase and not Firebase?* It has sign-in, and a REST API that returns JSON
  from a Postgres database. **Ask the instructor to confirm that this satisfies criterion 8.**
- *Did you use AI to write the code?* Yes, Claude Code, and the commits say so. Say
  what you decided and checked yourself, and explain one part line by line.

---

## M1: marketplace

**In one sentence:** people sell, swap or give away hobby items, answer requests, and
review each other after a deal.

Your full notes with 20 questions: [m1-study-notes.md](m1-study-notes.md). Three things in them are old:
- The app now runs on the **real database**, not on the mock.
- The "Test as" button and `mock_user_provider.dart` are gone.
- The chat is connected, names come from M4's profiles, and browsing has "Show more".

### Must know

| # | File | What to explain |
|---|---|---|
| 1 | [listing.dart](../lib/features/marketplace/data/models/listing.dart) | `fromMap` and `toMap`; the price is null for a swap |
| 2 | [marketplace_repository.dart](../lib/features/marketplace/data/repositories/marketplace_repository.dart) | The contract: everything the marketplace can do |
| 3 | [supabase_marketplace_repository.dart](../lib/features/marketplace/data/repositories/supabase_marketplace_repository.dart) | One read, one insert, and the call to `complete_offer` |
| 4 | [listings_provider.dart](../lib/features/marketplace/presentation/providers/listings_provider.dart) | Filters, loading more, creating and deleting |
| 5 | [saved_listings_provider.dart](../lib/features/marketplace/presentation/providers/saved_listings_provider.dart) | Short; uses most Riverpod ideas |
| 6 | [offers_provider.dart](../lib/features/marketplace/presentation/providers/offers_provider.dart) | Sending and answering an offer |
| 7 | [create_listing_screen.dart](../lib/features/marketplace/presentation/screens/create_listing_screen.dart) | The form and its validators |
| 8 | [photo_picker_provider.dart](../lib/features/marketplace/presentation/providers/photo_picker_provider.dart) | Camera and gallery, compressed before upload |
| 9 | [listing_details_screen.dart](../lib/features/marketplace/presentation/screens/listing_details_screen.dart) | Loading, error and data on one screen |

### Database
- [20261207000000_all_feature_tables.sql](../supabase/migrations/20261207000000_all_feature_tables.sql): the tables and the security rules
- [20261208000000_listing_buyer.sql](../supabase/migrations/20261208000000_listing_buyer.sql): who the buyer is
- [20261209000000_offers.sql](../supabase/migrations/20261209000000_offers.sql): buy, swap and free offers, and `complete_offer`

You are the database lead, so also know the tables of the other members in the first file.

### Skim
[offer.dart](../lib/features/marketplace/data/models/offer.dart), [review.dart](../lib/features/marketplace/data/models/review.dart), [listings_repository.dart](../lib/features/marketplace/data/repositories/listings_repository.dart) (what M3 uses),
[deal_providers.dart](../lib/features/marketplace/presentation/providers/deal_providers.dart), [review_sheet.dart](../lib/features/marketplace/presentation/widgets/deals/review_sheet.dart), [offer_card.dart](../lib/features/marketplace/presentation/widgets/offers/offer_card.dart), [photo_upload.dart](../lib/core/utils/photo_upload.dart)

### Tests
[marketplace_test.dart](../test/marketplace_test.dart), [deal_cycle_test.dart](../test/deal_cycle_test.dart), [create_listing_test.dart](../test/create_listing_test.dart)

### Demo
Marketplace > filter > open an item > save it. Then add a listing with a camera photo,
after first pressing the button with empty fields to show the errors.

### Questions
- *What happens when an offer is accepted?* The item becomes `reserved`, the buyer is
  recorded and the other pending offers are declined. A database trigger does it.
- *Two offers accepted at the same time?* Only one works, because an item that is no
  longer active can't be reserved.
- *How do you stop fake reviews?* Only the seller and the recorded buyer, only after
  the item is sold, once each. The database checks it.
- *Why is `complete_offer` a database function?* In a swap one of the items isn't
  yours, so the security rules would block a direct change.

---

## M2: community, events, drafts, translation

**In one sentence:** hobby communities with posts, questions and comments, local events
on a map, drafts kept on the phone, and translation.

Your full notes with 23 questions: [m2-study-notes.md](m2-study-notes.md)

### Must know

| # | File | What to explain |
|---|---|---|
| 1 | [post.dart](../lib/features/community/data/models/post.dart) | `fromMap`; likes and comments are counted, not stored |
| 2 | [posts_repository.dart](../lib/features/community/data/repositories/posts_repository.dart) | The contract, also used by M3's feed |
| 3 | [supabase_posts_repository.dart](../lib/features/community/data/repositories/supabase_posts_repository.dart) | One read, one insert, and `mark_best_answer` |
| 4 | [post_providers.dart](../lib/features/community/presentation/providers/post_providers.dart) | Liking and commenting |
| 5 | [community_changes_provider.dart](../lib/features/community/presentation/providers/community_changes_provider.dart) | One counter that makes every list load again |
| 6 | [create_post_screen.dart](../lib/features/community/presentation/screens/create_post_screen.dart) | One form for new and edit, with validators |
| 7 | [event_details_provider.dart](../lib/features/events/presentation/providers/event_details_provider.dart) | Joining an event and the number of people |
| 8 | [events_map_provider.dart](../lib/features/events/presentation/providers/events_map_provider.dart) | The area, the distance, and nearest first |
| 9 | [local_drafts_repository.dart](../lib/features/drafts/data/repositories/local_drafts_repository.dart) | SQLite create, read, update and delete, with photos |
| 10 | [ai_providers.dart](../lib/features/ai/presentation/providers/ai_providers.dart) | The translation and the original, one state per text |

### Database
In [20261207000000_all_feature_tables.sql](../supabase/migrations/20261207000000_all_feature_tables.sql): `posts`, `comments`, `post_likes`, `follows`,
`events`, `event_rsvps`, `reports`, and the functions `check_event_capacity`,
`check_comment_parent` and `mark_best_answer`.

For translation: [20261229000000_ai_features.sql](../supabase/migrations/20261229000000_ai_features.sql) and `translate` in
[index.ts](../supabase/functions/ai/index.ts).

### Skim
[post_details_screen.dart](../lib/features/community/presentation/screens/post_details_screen.dart), [supabase_community_repository.dart](../lib/features/community/data/repositories/supabase_community_repository.dart), [event.dart](../lib/features/events/data/models/event.dart),
[supabase_events_repository.dart](../lib/features/events/data/repositories/supabase_events_repository.dart), [events_map_screen.dart](../lib/features/events/presentation/screens/events_map_screen.dart), [create_event_screen.dart](../lib/features/events/presentation/screens/create_event_screen.dart),
[draft_guard.dart](../lib/features/drafts/presentation/widgets/draft_guard.dart), [shown_text.dart](../lib/features/ai/presentation/widgets/shown_text.dart), [report_dialog.dart](../lib/features/community/presentation/widgets/report_dialog.dart)

### Tests (you are the QA lead)
[community_repository_test.dart](../test/community_repository_test.dart), [events_repository_test.dart](../test/events_repository_test.dart),
[drafts_checklists_test.dart](../test/drafts_checklists_test.dart), [ai_test.dart](../test/ai_test.dart), and the plan [m2-qa-test-plan.md](m2-qa-test-plan.md).
Know the three kinds: automated tests with the mock, live tests against Supabase
(`test_live/`), and checks by hand on the phone.

### Demo
Join a community and watch the member count change. Write half a post, leave, keep it as a
draft, close the app and open the draft again. Then press See Translation on a post.

### Questions
- *What stops a 13th person joining a 12-place event?* The trigger
  `check_event_capacity`. The app also disables the button, but only the database is
  safe when two people tap together.
- *Why can't you reply to a reply?* The trigger `check_comment_parent` refuses it.
- *How is joining a community stored?* As a row in `user_hobbies`, through M3's
  repository, because a feature never uses another feature's tables.
- *Why does saving a draft use a transaction?* All or nothing: never the new text with
  only some of the photos.
- *Where is the AI key?* Only on the server, in the Edge Function. The app has no key.
- *Is each translation paid for again?* No. It is saved with a hash of the original.
  If the text is edited, the hash is different and it is translated again.

---

## M3: discovery, onboarding, feed, checklists, theme

**In one sentence:** helps people find a hobby, plan a starter kit within a budget, keep
a checklist, and see everything on one home feed.

### Must know

| # | File | What to explain |
|---|---|---|
| 1 | [hobby_guide.dart](../lib/features/discovery/data/models/hobby_guide.dart), [starter_item.dart](../lib/features/discovery/data/models/starter_item.dart) | The guide, and its items read from JSON |
| 2 | [listings_starter_kit_repository.dart](../lib/features/discovery/data/repositories/listings_starter_kit_repository.dart) | Matches items to real listings: essentials first, cheapest first, within the budget |
| 3 | [kit_planner_provider.dart](../lib/features/discovery/presentation/providers/kit_planner_provider.dart) | The AI plan becomes a kit (`kitFromPlan`) |
| 4 | [checklists_provider.dart](../lib/features/checklists/presentation/providers/checklists_provider.dart) | Changes SQLite, then shows what is stored |
| 5 | [local_checklists_repository.dart](../lib/features/checklists/data/repositories/local_checklists_repository.dart) | SQLite create, read, update and delete |
| 6 | [feed_providers.dart](../lib/features/feed/presentation/providers/feed_providers.dart) | Four sections from the other members' repositories |
| 7 | [my_hobbies_provider.dart](../lib/features/onboarding/presentation/providers/my_hobbies_provider.dart) | Your hobbies, which the feed watches |
| 8 | [app_theme.dart](../lib/core/theme/app_theme.dart), [theme_mode_provider.dart](../lib/core/theme/theme_mode_provider.dart) | Light and dark mode |
| 9 | [responsive.dart](../lib/core/utils/responsive.dart) | Phone, sideways and tablet layouts |

### Database
In [20261207000000_all_feature_tables.sql](../supabase/migrations/20261207000000_all_feature_tables.sql): `hobby_guides`; in [20261206000000_init.sql](../supabase/migrations/20261206000000_init.sql):
`hobbies` and `user_hobbies`. SQLite tables: version 2 in [local_schema.dart](../lib/core/database/local_schema.dart).

For the finder and planner: `discover` and `plan` in [index.ts](../supabase/functions/ai/index.ts),
the instructions in [prompts.ts](../supabase/functions/ai/prompts.ts), and the checks in [rules.ts](../supabase/functions/ai/rules.ts).

### Skim
[discover_screen.dart](../lib/features/discovery/presentation/screens/discover_screen.dart), [hobby_finder_screen.dart](../lib/features/discovery/presentation/screens/hobby_finder_screen.dart), [kit_planner_screen.dart](../lib/features/discovery/presentation/screens/kit_planner_screen.dart),
[checklist_screen.dart](../lib/features/checklists/presentation/screens/checklist_screen.dart), [feed_screen.dart](../lib/features/feed/presentation/screens/feed_screen.dart), [onboarding_gate.dart](../lib/features/onboarding/presentation/widgets/onboarding_gate.dart),
[hobby_look.dart](../lib/core/theme/hobby_look.dart), [empty_state.dart](../lib/core/widgets/empty_state.dart), [error_state.dart](../lib/core/widgets/error_state.dart), and the design part of
[integration-notes.md](integration-notes.md)

### Tests
[discovery_test.dart](../test/discovery_test.dart), [drafts_checklists_test.dart](../test/drafts_checklists_test.dart), [responsive_test.dart](../test/responsive_test.dart),
[screens_fit_test.dart](../test/screens_fit_test.dart)

### Demo
Discover > choose a hobby and a budget > plan a kit > save it as a checklist > tick an item
> close the app and open it again. Then press the moon button and turn the phone.

### Questions
- *Can the AI invent an item or a price?* It only suggests which listings fit. The
  listing and its price come from our database, and an unknown id is ignored. For items
  without a listing it gives an estimate, and the app labels it so.
- *How does the kit stay within the budget?* Each listing found is subtracted from what
  is left, and one that costs more than that is skipped.
- *How does the feed get listings and posts?* Through M1's and M2's repositories, never
  their tables.
- *Why does changing your hobbies update the feed?* The feed watches `myHobbiesProvider`.
- *What if the app gets a new SQLite table?* Raise `localSchemaVersion` and add the new
  statements. Older phones run only what they are missing.
- *What if someone deletes a checklist?* Its items go too, because of `ON DELETE CASCADE`.

---

## M4: sign-in, profile, chat, notifications, location, navigation

**In one sentence:** accounts, the profile, live chat, notifications, GPS, and how the
whole app is navigated.

### Must know

| # | File | What to explain |
|---|---|---|
| 1 | [auth_provider.dart](../lib/features/auth/presentation/providers/auth_provider.dart) | `AuthNotifier` holds the id of the signed-in user |
| 2 | [supabase_auth_repository.dart](../lib/features/auth/data/repositories/supabase_auth_repository.dart) | Sign up, sign in, sign out and their errors |
| 3 | [login_screen.dart](../lib/features/auth/presentation/screens/login_screen.dart), [sign_up_screen.dart](../lib/features/auth/presentation/screens/sign_up_screen.dart), [auth_helpers.dart](../lib/features/auth/presentation/widgets/auth_helpers.dart) | Forms and validators |
| 4 | [app_router.dart](../lib/core/router/app_router.dart) | `redirect`, and `StatefulShellRoute` for the tabs |
| 5 | [scaffold_with_nav_bar.dart](../lib/core/router/scaffold_with_nav_bar.dart) | Bottom bar, or a side rail when sideways |
| 6 | [chat_providers.dart](../lib/features/chat/presentation/providers/chat_providers.dart) | Loads the messages, then adds new ones live |
| 7 | [supabase_chat_repository.dart](../lib/features/chat/data/repositories/supabase_chat_repository.dart) | `watchNewMessages` (Realtime) and private photos |
| 8 | [notifications_providers.dart](../lib/features/notifications/presentation/providers/notifications_providers.dart) | The live list, and the number on the bell |
| 9 | [profile_providers.dart](../lib/features/profile/presentation/providers/profile_providers.dart) | Loading and saving the profile |
| 10 | [gps_location_service.dart](../lib/features/location/data/services/gps_location_service.dart) | Permission, position, and what can fail |

### Database
In [20261206000000_init.sql](../supabase/migrations/20261206000000_init.sql): `profiles`. In [20261207000000_all_feature_tables.sql](../supabase/migrations/20261207000000_all_feature_tables.sql):
`conversations`, `messages`, `notifications`, `device_tokens`, and the functions
`create_profile`, `open_conversation` and `notify_on_activity`.

### Skim
[chat_screen.dart](../lib/features/chat/presentation/screens/chat_screen.dart), [edit_profile_screen.dart](../lib/features/profile/presentation/screens/edit_profile_screen.dart), [session_scope.dart](../lib/core/widgets/session_scope.dart),
[notification_open.dart](../lib/features/notifications/presentation/widgets/notification_open.dart), [location_providers.dart](../lib/features/location/presentation/providers/location_providers.dart), [confirm_email_screen.dart](../lib/features/auth/presentation/screens/confirm_email_screen.dart),
[push_providers.dart](../lib/features/notifications/presentation/providers/push_providers.dart), [firebase_push_service.dart](../lib/features/notifications/data/services/firebase_push_service.dart),
[20261230000000_push_notifications.sql](../supabase/migrations/20261230000000_push_notifications.sql), [services-setup.md](services-setup.md)

### Tests
[auth_test.dart](../test/auth_test.dart), [auth_session_test.dart](../test/auth_session_test.dart), [chat_test.dart](../test/chat_test.dart),
[notifications_test.dart](../test/notifications_test.dart), [profile_test.dart](../test/profile_test.dart), [push_test.dart](../test/push_test.dart)

### Demo
Press Log in with empty fields, then with a wrong email, then sign in. Go through the five
tabs, open the notifications, and edit the profile with "Use my location".

### Questions
- *How does the app open the login screen by itself?* The router listens to
  `authProvider`. When the id is null, `redirect` returns the login page.
- *How do messages arrive live?* The app subscribes to new rows in `messages` for that
  conversation, through Supabase Realtime. It stops when the chat closes.
- *Why isn't your own message shown twice?* It also comes back from Realtime, so `_add`
  skips an id that is already in the list.
- *Who creates the notifications?* Database triggers, never the app, so none can be
  forgotten or faked.
- *Who creates the profile?* A trigger when the account is created. The app only updates it.
- *What if location is refused or switched off?* Two different exceptions, so the screen
  can explain which one. You can still pick a governorate by hand.
- *Do push notifications work?* **Say this honestly:** the code is written and tested,
  but it isn't live. It still needs a Firebase project and a database change. The
  notifications inside the app are live.

---

## Say these honestly if asked

- Push notifications and the public confirmation page are not live yet.
- The app was tested on one Android phone. Tablet layouts were tested automatically only.
- The free AI allows about 100 requests a day for the whole app, so don't practise the
  AI again and again on the day of the discussion.
- The full list is in [grading-matrix.md](grading-matrix.md) under "Not verified, or not live yet".
