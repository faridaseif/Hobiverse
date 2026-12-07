# Hobiverse

> Find your hobby. Find your people. Find your stuff.

Flutter + Supabase app. This repo is the **foundation skeleton**: the folder structure,
the core setup and empty feature modules, ready for the 4 members to work in parallel.

## First-time setup
1. Install Flutter (stable).
2. Generate the platform folders (android/ios/web), which are not included here:
   ```bash
   flutter create . --org com.hobiverse --project-name hobiverse --platforms android,ios
   ```
3. Copy `.env.example` to `.env` and fill in the Supabase URL and publishable key.
4. Install the packages and pin the versions once:
   ```bash
   flutter pub get
   flutter pub upgrade --major-versions
   ```
5. Generate the code (freezed/json):
   ```bash
   dart run build_runner build
   ```
6. Run it: `flutter run`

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
      data/models/          freezed models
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
- A feature **never** queries another feature's tables. It uses that feature's repository.
- Every repository has a **mock** implementation so nobody is blocked.
- No hard-coded colours, sizes or strings: use `AppTheme`, `AppSpacing` and the l10n files.

## Workflow
- Each member works on their own branch: `m1`, `m2`, `m3` or `m4`. `main` is protected.
- Before starting new work, pull `main` into your branch (replace `m1` with yours):
  ```bash
  git switch m1
  git pull
  git pull origin main
  ```
- When a feature works, push your branch and open a PR into `main`. PRs need 1 approval.
- Merge with **Create a merge commit** (not squash or rebase), and keep your branch afterwards.

## Ownership
| Member | Modules | Cross-cutting role |
|---|---|---|
| M1 | marketplace | Database schema lead |
| M2 | community, events | QA / testing lead |
| M3 | discovery, onboarding, feed, theme, widgets | UI/UX lead |
| M4 | auth, profile, location, chat, notifications, router | Architecture & DevOps lead |
