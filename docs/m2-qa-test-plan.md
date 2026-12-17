# M2 QA test plan: community + events

_Owner: M2 (QA / testing lead). Last updated: 2026-12-17 (Phase 8)._

This plan covers M2's features: communities, posts, comments, best answers, follows, events, RSVPs and reporting. Teammates can copy the "Before you share" checklist for their own features.

## 1. How to test

| What | How |
|---|---|
| Automated | `flutter test --no-pub` (use `--no-pub` with the older local SDK, see Known issues) |
| Static checks | `dart format lib test`, `flutter analyze --no-pub` (0 errors expected) |
| Manual | Android emulator, small phone (360×640) and a normal phone |
| Users | The "Test as" switcher on Communities (Farida, Salma, Omar, Nour, Mariam, Youssef) |
| Languages | English and Arabic (RTL) |
| Themes | Light and dark (`ThemeToggleButton` on Communities and Events) |
| Data | Mock repositories (`useMockCommunity`, `useMockEvents` = true). Press capital **R** after code changes to reset the mock data. |

## 2. Automated tests

| File | Covers |
|---|---|
| `community_models_test.dart` | `fromMap` / `toMap` of the community models |
| `community_repository_test.dart` | Mock rules: join, posts, likes, comments, replies, best answer, follows, owner-only changes |
| `community_providers_test.dart` | Providers reload after changes |
| `communities_screen_test.dart` | Communities list, search, All / Joined, join and leave |
| `posts_screens_test.dart` | New post with photos, likes, comments, replies, edit and delete, best answer |
| `follow_screens_test.dart` | Follow / unfollow, counts, follower and following lists, member page |
| `events_repository_test.dart` | Upcoming order, filters, RSVP, full event, organizer-only delete, create limits |
| `events_screens_test.dart` | Events list and filters, RSVP and cancel, full event, cancel event, form validation |
| `reports_test.dart` | One report per target, details limit, report dialog on posts, comments, members, events |
| `supabase_mapping_test.dart` | Supabase rows, embedded counts, local event times, error codes, search cleanup |
| `m2_regression_test.dart` | All 10 M2 screens × en/ar × light/dark at 320 px wide; loading, deleted and error states; accent color contrast; en/ar strings match |

## 3. Manual test cases

Run as Farida unless the case says otherwise. "Both" means English and Arabic, light and dark.

### Communities
| ID | Steps | Expected |
|---|---|---|
| C1 | Open Communities | 10 hobby communities, A–Z, with member and post counts |
| C2 | Search "pho", then clear | Only Photography, then all again |
| C3 | Tap Joined | Only Art, Crochet, Photography, Plants |
| C4 | Join LEGO, then leave it | Button changes, member count goes up and down, SnackBar each time |
| C5 | Search "zzz" | Empty state, not a blank screen |

### Posts and comments
| ID | Steps | Expected |
|---|---|---|
| P1 | Crochet → New post, press Post with an empty text | Validation message, nothing posted |
| P2 | Write a showcase with 2 photos | Post appears first with both photos |
| P3 | Like and unlike a post | Heart fills and empties, count changes everywhere |
| P4 | Comment, then reply to a comment | Reply is indented (right side in Arabic); a reply has no Reply button |
| P5 | Edit and delete your own comment | Text changes; after confirming, it is gone |
| P6 | Open someone else's post or comment menu | Only Report, no Edit or Delete |
| P7 | As Omar, open "Best beginner lens…", mark Farida's answer best | It moves to the top with the "Best answer" label; only one best answer |
| P8 | As Farida, open the same question's menu | No "Mark as best answer" |
| P9 | Edit and delete your own post | "Post updated.", then "Post deleted." and back to the list |

### Follows
| ID | Steps | Expected |
|---|---|---|
| F1 | Tap a post author | Their member page with counts and posts |
| F2 | Follow, then unfollow | Follower count changes, SnackBar, your own Following count changes too |
| F3 | Open your own page (badge icon) | No Follow button, no ⋮ menu |
| F4 | Tap the follower count | Followers and Following tabs; empty tab shows an empty state |

### Events
| ID | Steps | Expected |
|---|---|---|
| E1 | Communities → calendar icon | Upcoming events, soonest first; the past "LEGO build-off" is hidden |
| E2 | Workshops + Alexandria | Only "Sourdough basics", marked Full |
| E3 | Meetups + Alexandria, then Clear filters | Empty state with Clear filters, then the list again |
| E4 | Crochet community → calendar icon | Events filtered to Crochet |
| E5 | "Padel mixer" → I'm going, then cancel | "1 of 8 places taken", you appear under Who's going; then back to 0 |
| E6 | Open "Sourdough basics" | Button says Full and cannot be pressed |
| E7 | Create event: publish empty, then a start time in the past, then an end before the start | The matching validation message each time |
| E8 | Create a valid event with 1 place | Appears in the list with "1 spot left" |
| E9 | Your own event → ⋮ → Cancel event | Confirmation, then gone from the list |

### Reporting
| ID | Steps | Expected |
|---|---|---|
| R1 | Someone's post → ⋮ → Report → Send report without a reason | "Choose one" |
| R2 | Pick Spam and send | "Thanks. Your report was sent to the moderators." |
| R3 | Report the same post again | "You already reported this." |
| R4 | Report a comment, a member and an event | Same dialog, title names what is reported |

### Every screen (both languages, both themes)
| ID | Check |
|---|---|
| X1 | No yellow-and-black overflow stripes on a small phone |
| X2 | Arabic: text and icons mirror (back arrow, reply indent, chips) |
| X3 | Dark mode: all text readable, including "Best answer", "You're going", "Full", Joined / Following buttons, liked hearts |
| X4 | Pull to refresh works on lists |
| X5 | Plural forms: 0, 1, 2, 3 and 11 of members, posts, likes, followers, spots |

## 4. Supabase check (Phase 7, needs a real project)

To run once M4's sign-in is ready and `useMockCommunity` / `useMockEvents` are set to `false`. Use two test accounts, A and B.

| ID | Steps | Expected (rule) |
|---|---|---|
| S1 | A posts with a photo | Photo saved under `A's id/post id/` in `post-images` |
| S2 | B tries to edit or delete A's post | "You can't do that." (row level security) |
| S3 | B comments, A replies, B replies to the reply | The last one is refused (one level of replies) |
| S4 | A marks the best answer on a question; B tries | A succeeds; B is refused (`mark_best_answer`) |
| S5 | A creates an event with 1 place; A RSVPs; B RSVPs | B sees "Sorry, this event is full." (capacity trigger) |
| S6 | B reports A's post twice | Second time: "You already reported this." (unique key) |
| S7 | Check B's notifications after S3–S5 | Comment, like, follow and RSVP notifications come from triggers, once each |
| S8 | Sign out, then like or RSVP | "Sign in to do this.", no crash |

## 5. Bugs found and fixed

| Phase | Bug | Fix |
|---|---|---|
| 4 | Likes and comments line overflowed by 8 px in Arabic on small phones | `PostStatsRow` uses a `Wrap` |
| 7 | Cleaned search text kept a trailing space | Trim after removing filter characters |
| 8 | Dark mode: sage text ("Best answer", "You're going", Joined / Following) was 1.9:1 on dark cards | `CommunityColors.positive` uses sand in dark mode (5.3:1) |
| 8 | Dark mode: red "Full" was 1.3:1 on dark cards | Uses the theme's error color (light red in dark mode) |
| 8 | Liked heart and count were 3.3:1 (light) and 2.7:1 (dark) | `CommunityColors.liked`: terracottaDark / sand |
| 8 | White on terracotta in M2's "New post" and "Create event" buttons was 3.3:1 | terracottaDark (4.6:1), like Join and Follow |
| 8 | Arabic "1 رايحين" (plural after one) | Arabic plural: "واحد رايح" |

## 6. Known issues and notes for other members

- **M1 / M3:** the Marketplace floating button also uses white on terracotta (3.3:1). M3 may want a darker primary for buttons with text.
- **M3:** sage text on the cream page is 4.3:1, just under 4.5:1 (Joined / Following buttons in light mode).
- **Everyone:** the local Flutter SDK is older than the team's. `flutter pub get`, `flutter gen-l10n` and `flutter test` without `--no-pub` rewrite `pubspec.lock` and `app_localizations.dart`; restore both before committing.
- Community membership is kept in memory with Supabase until M4 approves `user_hobbies`.
- Names on posts and members come from mock data until M4's `ProfileRepository` is ready.

## 7. Before you share (checklist)

- [ ] `dart format lib test`: no changes left
- [ ] `flutter analyze --no-pub`: 0 errors
- [ ] `flutter test --no-pub`: all passed
- [ ] `pubspec.lock` and `lib/l10n/app_localizations.dart` header unchanged
- [ ] New strings in both `app_en.arb` and `app_ar.arb`
- [ ] Screens checked in Arabic and dark mode on a small phone
- [ ] No `.env` or service_role key in the commit
