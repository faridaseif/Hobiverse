# SWE410 grading matrix

Last checked: 29 December 2026, branch `integration/redesign`.

"Phone" means a real Samsung Galaxy J5 Prime (SM-G570F, Android 8.0, 32-bit,
1.8 GB of memory, 720 x 1280) running the release build, signed in to the live
Supabase project with a test account.

## The 50 marks

| # | Criterion | Marks | Status | Evidence |
|---|---|---|---|---|
| 1 | Platform | 7 | Verified on the phone | Installs, starts in 2 to 5 seconds, and ran without a crash in the final build |
| 2 | Screens and navigation | 7 | Verified on the phone | 38 screen files, 5 tabs, back button and nested pages |
| 3 | UI design | 5 | Verified on the phone | Portrait and sideways, light and dark, English and Arabic; tablet sizes in automated tests only |
| 4 | Dart basics | 3 | Met | `flutter analyze` finds no issues |
| 5 | State management | 6 | Verified on the phone | 58 Riverpod notifiers; changing the language or the theme updates every screen |
| 6 | Forms and validation | 5 | Met | Automated tests for sign-in and sign-up errors; the listing and checklist forms were used on the phone |
| 7 | Local storage | 8 | Verified on the phone | SQLite create, read, update and delete, kept after closing the app and after an update |
| 8 | Backend or API | 9 | Verified on the phone; wording to confirm | Live sign-in, reading and writing; see the note below |
| 9 | Device feature | Optional | Camera and GPS verified on the phone | Push notifications are not live yet |

**Criterion 8, ask the instructor:** the text says "Firebase with
authentication OR REST API". Hobiverse uses Supabase for sign-in and data, which
is a REST API returning JSON. Get this confirmed before the presentation.

## Where to find it in the code

### 1. Platform
- Android setup: `android/app/build.gradle.kts`
- Build and run: `tool/dev.dart` (`dart tool/dev.dart phone` or `apk`)
- **Show:** open the app on the phone.

### 2. Screens and navigation
- `lib/core/router/app_router.dart`: `StatefulShellRoute.indexedStack` for the tabs
- `lib/core/router/scaffold_with_nav_bar.dart`: the bottom bar, or a side rail when sideways
- Inside a feature: `Navigator.push` with `MaterialPageRoute`
- Package: `go_router`
- **Show:** go through the five tabs, open a listing, then go back.

### 3. UI design
- `lib/core/theme/app_theme.dart`: `AppTheme.light` and `AppTheme.dark` (Material 3)
- `lib/core/utils/responsive.dart`: `isWideWindow`, `columnsFor`
- `lib/core/widgets/`: 32 shared widgets, such as `AppButton`, `ListingCard`, `PostCard`
- Tests: `test/responsive_test.dart`, `test/screens_fit_test.dart`, `test/small_phone_test.dart`
- **Show:** press the moon button, switch the language in Profile, turn the phone.

### 4. Dart basics
- `lib/features/checklists/data/models/checklist.dart`: null-safe model with `fromMap` and `toMap`
- `lib/features/marketplace/data/repositories/supabase_marketplace_repository.dart`: `async`/`await`, `List` and `Map`

### 5. State management
- `lib/features/auth/presentation/providers/auth_provider.dart`: `AuthNotifier`
- `lib/features/checklists/presentation/providers/checklists_provider.dart`: `ChecklistsNotifier`
- `lib/core/theme/theme_mode_provider.dart`: `ThemeModeNotifier`
- Package: `flutter_riverpod`
- **Show:** press the moon button on Feed, then open the other tabs.

### 6. Forms and validation
- `lib/features/auth/presentation/screens/login_screen.dart` and `sign_up_screen.dart`: `Form` and `TextFormField`
- `lib/features/auth/presentation/widgets/auth_helpers.dart`: `validateEmail`, `validatePassword`
- Test: `test/auth_test.dart`
- **Show:** press Log in with empty fields, then with a wrong email.

### 7. Local storage
- `lib/core/database/local_database.dart` and `local_schema.dart`: the file, its version and upgrades
- `lib/features/checklists/data/repositories/local_checklists_repository.dart`: `createChecklist`, `getChecklists`, `saveItem`, `deleteChecklist`
- `lib/features/drafts/data/repositories/local_drafts_repository.dart`: `saveDraft`, `getDrafts`, `getDraft`, `deleteDraft`
- Packages: `sqflite`, and `sqflite_common_ffi_web` for Chrome
- Tests: `test/local_database_test.dart`, `test/drafts_checklists_test.dart`
- **Show:** Profile > My checklists > New checklist, add an item, tick it, close
  the app completely, open it again, then delete the list.

### 8. Backend
- `lib/features/auth/data/repositories/supabase_auth_repository.dart`: sign-in
- `supabase_*_repository.dart` in each feature: JSON to models with `fromMap`
- `lib/core/widgets/loading_state.dart`, `error_state.dart`, `empty_state.dart`
- Package: `supabase_flutter`
- Tests against the live project: `test_live/`, `test_live_ai/`
- **Show:** open the crochet community and join it: the member count goes up. Leave
  it and the count goes back.
- The no-connection message is covered by automated tests. Try it once on the phone
  (Wi-Fi off, open a tab, Wi-Fi on, Try again) before showing it.

### 9. Device features
- Camera: `lib/features/marketplace/presentation/providers/photo_picker_provider.dart` (`image_picker`)
- GPS: `lib/features/location/data/services/gps_location_service.dart` (`geolocator`)
- Map: `lib/features/events/presentation/screens/events_map_screen.dart` (`flutter_map`)
- **Show:** take a photo for a listing, then Communities > Events > map > the location button.

## Extra features

| Feature | Status |
|---|---|
| See Translation (Egyptian Arabic and English) | Verified on the phone: an English post into Arabic. The other direction, the saved copy and edits: live tests |
| AI hobby finder | Verified on the phone in Arabic; English in a live test |
| AI starter kit planner | Verified on the phone in Arabic, with a real listing, saved as a checklist; English in a live test |
| Nearby events map | Tiles, permission, position and distance circle verified on the phone. Pins and opening an event were tested in Chrome only, because no live event has a pin yet |
| Saved drafts | Verified on the phone with a camera photo |

## Not verified, or not live yet
- **Push notifications:** written and tested locally. They need the Firebase project and an approved migration.
- **Public confirmation page:** built and tested locally. It needs a host and an email provider. Until then, Supabase's own sender only reaches the project's team members.
- **Hobby guides:** the migration waits for the database owner.
- **Creating an account on the phone:** not done, to avoid adding real accounts. Sign-in was done on the phone by hand.
- **Chat, offers and reviews between two phones:** tested in Chrome and in the live tests, not on two phones.
- **Tablets and newer Android versions:** tablet layouts are tested automatically; only one phone was available.

- **No-connection message on the phone:** automated tests only.

## Limits to mention if asked
- The free AI tier allows about 100 requests a day for the whole app.
- AI prices are estimates and are labelled so. Arabic written by the AI has occasional slips.
- The map can show no events until organizers add a pin.
