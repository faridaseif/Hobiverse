# Hobiverse

> Find your hobby. Find your people. Find your stuff.

Flutter + Supabase app. This repo is the **foundation skeleton**: the folder structure,
the core setup and empty feature modules, ready for the 4 members to work in parallel.

## First-time setup
1. Install Flutter 3.47 or newer (stable).
2. Copy `.env.example` to `.env` and fill in the Supabase URL and publishable key.
   The app always uses the real database. Only the automated tests use the in-memory
   sample data (test/flutter_test_config.dart).
3. Install the packages: `dart tool/dev.dart setup`

## Everyday commands
| Command | What it does |
|---|---|
| `dart tool/dev.dart chrome` | Runs the app in Chrome. Narrow the window for the phone layout, widen it for the tablet one. `r` reloads, `R` restarts, `q` quits |
| `dart tool/dev.dart serve` | For any browser, at http://localhost:5050. Wait for "is being served"; restart it to see changes |
| `dart tool/dev.dart l10n` | Regenerates the texts after you edit an `.arb` file |
| `dart tool/dev.dart check` | Format, analyze and test: run it before you share |
| `flutter test --no-pub test_live` | Tests the real database with tester1 and tester2 (needs `.env.seed`), then cleans up |
| `flutter test --no-pub test_live_ai` | Asks the real AI in both languages; uses some of the day's free requests |
| `dart tool/seed.dart` | Shows which sample data is missing in Supabase; `--apply` adds it (needs `.env.seed`) |
| `dart tool/dev.dart phone` | Runs on a connected Android phone (see below) |
| `dart tool/dev.dart apk` | Builds `build/app/outputs/flutter-apk/app-release.apk` to install by hand |

Use these instead of plain `flutter pub get` or `flutter gen-l10n`: some Flutter
versions rewrite `app_localizations.dart` and `analysis_options.yaml`, and this
puts them back. In widget tests use `appDelegates` (lib/core/config), not
`AppLocalizations.localizationsDelegates`.

## Running on an Android phone (USB debugging)
1. On the phone: Settings > About phone > tap **Build number** seven times. Then
   Settings > System > Developer options > turn on **USB debugging**. On Xiaomi also turn on
   **Install via USB**.
2. Connect it with a data cable, unlock it, and accept **Allow USB debugging**.
3. `flutter devices` should list the phone. If it doesn't, set the USB mode to *File transfer*.
4. `dart tool/dev.dart phone`. The first build downloads the Android tools and takes long;
   later ones are much faster. `r` reloads, `q` quits.

If the build says *"did not install NDK 30.0.16248370"*, install it once with
`android sdk install ndk/30.0.16248370` (in `Android/Sdk/cmdline-tools/latest/bin`) or in
Android Studio > SDK Manager > SDK Tools > NDK (Side by side).

## Confirming an email
New accounts must open the link in the confirmation email before they can log in.
- **Keep the app running** when you open the link, on the same address you signed up on
  (use `serve`, http://localhost:5050, and sign up in your normal browser). If the page
  can't be reached, the email is still confirmed: start the app and log in.
- A link works **once**, and only the newest one works. The app explains an old or used
  link and can send a new one.
- In another browser the link confirms the email, but you log in yourself.
- On phones the link is `com.hobiverse.hobiverse://confirm`. It only works when that is in
  Supabase under Authentication > URL Configuration > Redirect URLs.

## AI, push and the confirmation page
These need outside accounts and a database change. The steps are in
[docs/services-setup.md](docs/services-setup.md); the app works without them.

## Folder structure
```
lib/
  main.dart                 app entry: loads .env, initialises Supabase
  app.dart                  MaterialApp.router, theme, localisation
  core/
    constants/              enums & constants shared by everyone
    router/                 go_router + bottom-nav shell
    supabase/               Supabase client provider
    theme/                  AppTheme, colours, text, spacing (M3)
    utils/                  helpers
    widgets/                shared widgets (M3)
  features/
    auth/ profile/ location/ chat/ notifications/   -> Member 4
    marketplace/                                     -> Member 1
    community/ events/                               -> Member 2
    discovery/ onboarding/ feed/                     -> Member 3
      data/models/          plain Dart models
      data/repositories/    <name>_repository.dart (contract) + mock + supabase impl
      presentation/screens/ presentation/widgets/ presentation/providers/
  l10n/                     app_en.arb, app_ar.arb
supabase/
  migrations/               one file per change: YYYYMMDDHHMMSS_description.sql
  functions/                edge functions (push notifications, etc.)
  seed.sql                  governorates, hobbies, sample data
assets/images  assets/icons
test/
```

## Rules
- Follow **Code style: course-friendly** in [CLAUDE.md](CLAUDE.md).
- A feature **never** queries another feature's tables. It uses that feature's repository.
- Every repository has a **mock** implementation so nobody is blocked.
- No hard-coded colours, sizes or strings: use `AppTheme`, `AppSpacing` and the l10n files.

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

## Ownership
| Member | Modules | Cross-cutting role |
|---|---|---|
| M1 | marketplace | Database schema lead |
| M2 | community, events | QA / testing lead |
| M3 | discovery, onboarding, feed, theme, widgets | UI/UX lead |
| M4 | auth, profile, location, chat, notifications, router | Architecture & DevOps lead |
