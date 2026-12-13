# M1 study notes: the marketplace module

**My module in one sentence:** people can sell, swap or give away hobby items, save items they like, send requests (buy, swap or free), and review each other after a deal.

**Where it is:** `lib/features/marketplace/`

**If you only have ten minutes:** read the diagram in part 1, the "accepts the offer" flow in part 3, and the questions in part 7.

---

## 1. The architecture

The code is in layers. Each layer only talks to the one next to it.

```
  SCREENS and WIDGETS      what the user sees and taps
        |      ^
 ref.read|      |ref.watch
  (do it)|      |(show it, and rebuild when it changes)
        v      |
     PROVIDERS             hold the state: loading, error or data
        |      ^
   calls |      | returns models
        v      |
     REPOSITORY            the contract: a list of what the marketplace can do
      /       \
   MOCK     SUPABASE       two versions of the same contract
  (lists in   (the real
   memory)    database)

  MODELS (Listing, Offer, Review...) are the objects passed between layers.
```

| Layer | Its one job | Example |
|---|---|---|
| Model | Hold the data of one thing | `Listing` has a title, price and status |
| Repository | Get and save data | `getListings()`, `toggleSaved()` |
| Provider | Keep the state and tell the screens when it changes | `listingsProvider` |
| Screen | Draw the state and react to taps | `MarketplaceScreen` |

**Why layers?**
- A screen does not know where the data comes from. I change one line, `useMockMarketplace`, to switch from fake data to Supabase. No screen changes.
- The tests use the mock, so they need no internet.
- My teammates could work before the database was ready.

**Right now the app runs on the mock** (`useMockMarketplace = true`), because login is not ready yet. The Supabase version is written and the database is live, but the app has not been run against it yet.

---

## 2. Every file and what it does

### Models: `data/models/`

Plain Dart classes with `final` fields. Those that match database rows have `fromMap` (row → object) and `toMap` (object → row).

| File | What it does |
|---|---|
| `listing.dart` | One item. Its constructor makes giveaways cost 0 and gives swaps no price. `buyerId` says who got it. |
| `listing_image.dart` | One photo of a listing: its path and its position. |
| `offer.dart` | One request: the item wanted, the type (buy, swap, free), who asks, what they give in a swap, and the status. |
| `review.dart` | One rating from 1 to 5, with an optional comment. |
| `deal_person.dart` | A person the seller can pick in "Who got it?". |
| `hobby_option.dart` | A hobby to choose, with English and Arabic names. |
| `governorate_option.dart` | A governorate to choose, with both names. |
| `form_photo.dart` | A photo in the form: already uploaded, or still only on the phone. |

### Repositories: `data/repositories/`

| File | What it does |
|---|---|
| `listings_repository.dart` | The small read-only contract for other members (M3's starter kits). |
| `marketplace_repository.dart` | The full contract for my module. It only lists methods; it has no code inside them. |
| `mock_marketplace_repository.dart` | The fake version. Keeps lists in memory and copies the main database rules. |
| `mock_marketplace_data.dart` | The sample users, listings, offers and reviews. |
| `supabase_marketplace_repository.dart` | The real version. Turns database errors into messages the user can read. |

### Providers: `presentation/providers/`

| File | What it does |
|---|---|
| `marketplace_repository_provider.dart` | Chooses mock or Supabase. Everything else gets the repository from here. |
| `current_user_provider.dart` | The signed-in user's id, or `''` if nobody is signed in. |
| `mock_user_provider.dart` | Test only: which fake user I am. Starts as Farida. |
| `listings_provider.dart` | The browse list and its filters. Also creates, edits, deletes and completes listings. |
| `nearby_listings_provider.dart` | The chosen governorate, and the "Nearby" row. |
| `listing_details_provider.dart` | Four providers: one listing, similar listings, a seller's reviews, and my active listings. |
| `saved_listings_provider.dart` | My saved items, and saving or unsaving. |
| `offers_provider.dart` | My offers: load, send and answer. |
| `my_listings_provider.dart` | All my own listings. |
| `my_purchases_provider.dart` | The items I got from other people. |
| `deal_providers.dart` | Who I still need to review, sending the review, and the list for "Who got it?". |
| `hobby_options_provider.dart` | Loads the hobbies. |
| `governorate_options_provider.dart` | Loads the governorates. |
| `seller_names_provider.dart` | Names by user id. Only the mock has names until M4's profiles are ready. |
| `photo_picker_provider.dart` | Opens the camera or gallery and compresses photos. Tests replace it with a fake. |

### Screens: `presentation/screens/`

| File | What it does |
|---|---|
| `marketplace_screen.dart` | The browse page: search, categories, nearby and fresh listings. |
| `listing_details_screen.dart` | One item. The owner sees `OwnerBar`; other people see `BuyerBar`. |
| `create_listing_screen.dart` | The form for a new listing. The same form edits an old one. |
| `saved_listings_screen.dart` | Saved items. Swipe one away to unsave it, with Undo. |
| `my_listings_screen.dart` | My items in three tabs: Active, Reserved, Completed. |
| `my_purchases_screen.dart` | Items reserved for me or already mine. Completed ones have a "Rate" chip. |
| `my_offers_screen.dart` | Buy, swap and free offers in two tabs: Received and Sent. |
| `marketplace_profile_entry.dart` | Small functions, such as `openMyListings`, for M4's profile menu. |

### Browse widgets: `presentation/widgets/`

| File | What it does |
|---|---|
| `marketplace_top_bar.dart` | Title, filter button, location, theme button and the type switcher. |
| `search_bar_row.dart` | The search field. |
| `hero_banner.dart` | The big picture banner. |
| `category_section.dart` | The row of hobby tiles. |
| `nearby_section.dart` | The sideways row of nearby items. |
| `listing_grid.dart` | The fresh listings, as a grid or a list. |
| `marketplace_card.dart` | Connects one `Listing` to the shared `ListingCard`. |
| `loading_boxes.dart` | Grey boxes shown while loading. |
| `filter_sheet.dart` | Filters: price, type and governorate. |
| `governorate_sheet.dart` | The list of governorates. |
| `dev_user_switcher.dart` | Test only: the "Test as" button. |

### Details widgets: `presentation/widgets/details/`

| File | What it does |
|---|---|
| `photo_gallery.dart` | Photos you can swipe, with dots. |
| `photo_buttons.dart` | Back, share (copies the text) and heart buttons. |
| `details_header.dart` | Title, price, condition, place and age. |
| `seller_card.dart` | Seller's name and average rating. |
| `rating_stars.dart` | Draws five stars for a rating. |
| `reviews_sheet.dart` | The list of a person's reviews. |
| `swap_wanted_box.dart` | What the seller wants in return. |
| `item_details_card.dart` | The description and facts; it opens and closes. |
| `similar_listings.dart` | "More like this". |
| `bottom_bar.dart` | The bar that holds the buttons. |
| `buyer_bar.dart` | Message, and Request to buy / Offer a Swap / Request item. |
| `owner_bar.dart` | Edit, mark as sold, and delete. |
| `completed_label.dart` | The grey "Completed" label. |
| `swap_offer_sheet.dart` | The form that sends a swap offer. |
| `request_sheet.dart` | The form that asks to buy or to have a free item. |
| `details_helpers.dart` | Small shared functions, such as `priceText` and `showMessage`. |

### Deal, offer and form widgets: `widgets/deals/`, `offers/`, `form/`

| File | What it does |
|---|---|
| `deals/buyer_sheet.dart` | "Who got it?" |
| `deals/rate_button.dart` | The "Rate {name}" button or chip. It hides after you review. |
| `deals/review_sheet.dart` | Five stars, a comment and Submit. |
| `deals/person_avatar.dart` | A round photo, or the first letter of the name. |
| `offers/offer_card.dart` | One offer, with Accept, Decline or Cancel. |
| `offers/offer_item.dart` | One of the two items in a swap. |
| `offers/requested_item.dart` | The item of a buy or free request. |
| `offers/listing_summary.dart` | Small photo, title and price on one line. |
| `offers/offer_type_label.dart` | The Buy, Swap or Free label. |
| `offers/status_pill.dart` | The coloured status label. |
| `form/form_section.dart` | A label with a white card under it, and the form's limits. |
| `form/photos_field.dart` | The photo row: 1 to 5 photos. |
| `form/photo_tiles.dart` | The "Add photos" box and each photo. |
| `form/category_field.dart` | Pick a hobby. |
| `form/condition_field.dart` | Pick the condition. |
| `form/type_fields.dart` | Price for a sale, "trade for" for a swap, a note for free items. |

---

## 3. How the data flows

### A. The user opens the browse screen

1. `MarketplaceScreen` builds and calls `ref.watch(listingsProvider)`.
2. It is the first time, so Riverpod runs `build()` in `ListingsNotifier`.
3. `build()` calls `getListings()` in the repository. The state is now **loading**, so the screen shows grey boxes.
4. The repository returns up to 20 active listings, newest first.
5. `build()` removes my own listings, because I don't want to buy my own things.
6. The state is now **data**. The screen rebuilds and shows the cards.
7. If something fails, the state is **error**, and the screen shows a "Try again" button.

### B. The user saves a listing

1. The user taps the heart on a `MarketplaceCard`.
2. The card calls `ref.read(savedListingsProvider.notifier).toggleSaved(id)`.
3. The repository removes the item if it is already saved. If not, it adds it.
4. The notifier calls `ref.invalidateSelf()`. This means "my data is old, load it again".
5. Every card watches `savedListingsProvider`, so the heart fills in everywhere.

If it fails, a SnackBar says so.

### C. The user sends a swap offer

1. On someone's swap item, the user taps **Offer a Swap**. `SwapOfferSheet` opens.
2. The sheet watches `myActiveListingsProvider` to show the user's own items.
3. The user picks an item, writes a message if they want, and taps **Send offer**.
4. The sheet calls `sendOffer()` in `OffersNotifier`, which calls `sendOffer()` in the repository.
5. The rules are checked:
   - the wanted item is an active swap and is not mine;
   - the item I give is active and is mine;
   - I have no other pending offer on that item.
6. The offer is saved as **pending**. The sheet closes and a SnackBar says "Swap offer sent!".
7. The offers load again, so it appears in My offers → Sent.

**Buying and free items work the same way**, with `RequestSheet`: no item to give, and the message is optional. Afterwards the button says "Request sent" and is disabled.

With Supabase, a database trigger also creates a notification for the seller.

### D. The seller accepts the offer

1. In My offers → Received, the seller taps **Accept**. A dialog asks if they are sure.
2. `OfferCard` calls `respond(offerId, accepted)` in `OffersNotifier`.
3. The repository changes the offer's status.
4. The item becomes **reserved** and the buyer is recorded. In a swap, both items are reserved, or neither is.
5. The other pending offers on those items are **declined automatically**. In Supabase, a database trigger does steps 4 and 5 together.
6. The notifier invalidates the offers, browse, saved, details and my-listings providers, because they all show these items.
7. The items leave the browse page and move to the Reserved tab.

After they meet, the seller taps **Mark as sold** (or given away, or swapped). The app already knows the buyer, so it does not ask. Then both people can review each other.

```
Offer:    pending  -> accepted / declined (seller)  or  cancelled (offerer)
Listing:  active   -> reserved (offer accepted)  -> sold (deal done)
          active   -> sold (no request: "Who got it?")
```

---

## 4. Riverpod: what I used and why

### Lecture terms

| Term | Simple meaning | Where I used it | Why |
|---|---|---|---|
| **Notifier** | A class that holds a state and has methods to change it. The value is ready **immediately**. | `HomeGovernorateNotifier` | The chosen governorate is just a number. Nothing to wait for. |
| **AsyncNotifier** | Like Notifier, but the data comes **later**. Its state is loading, error or data. | `ListingsNotifier`, `SavedListingsNotifier`, `OffersNotifier` | Loading from a database takes time and can fail. |
| **NotifierProvider / AsyncNotifierProvider** | The global name that widgets use to find the notifier. | `listingsProvider` | Any screen can use the same state without passing it through constructors. |
| **ref.watch** | "Give me the value, and rebuild me when it changes." | Inside `build()` | The screen always shows the newest data. |
| **ref.read** | "Give me the value once." | Inside taps, such as the heart | A tap does something once. It does not need to rebuild. |
| **ConsumerWidget** | A StatelessWidget that also gets `ref`. | `SavedListingsScreen`, `MarketplaceCard` | It shows provider data and has no state of its own. |
| **ConsumerStatefulWidget** | A StatefulWidget that also gets `ref`. | `CreateListingScreen`, `SearchBarRow` | It needs text controllers or `setState`. |

**Easy rule:** *watch in build, read in taps.*

**setState or Riverpod?** If only one widget needs the value (grid or list, the number of stars tapped), I use `setState`. If several screens need it (saved items, offers), I use Riverpod.

### A real example

```dart
class SavedListingsNotifier extends AsyncNotifier<List<Listing>> {
  @override
  Future<List<Listing>> build() {              // loads the first data
    ref.watch(currentUserIdProvider);          // load again for another user
    return ref.watch(marketplaceRepositoryProvider).getSavedListings();
  }

  Future<void> toggleSaved(String listingId) async {
    await ref.read(marketplaceRepositoryProvider).toggleSaved(listingId);
    ref.invalidateSelf();                      // old data: run build() again
  }
}
```

### Riverpod extras

These may not be in your lectures, so be ready to explain them.

| Term | Say this |
|---|---|
| `Provider` | Gives an object that does not change by itself, like the repository. |
| `ProviderScope` | Wraps the app in `main.dart`. It stores all the provider states. |
| `.notifier` | Gives me the class, so I can call its methods. Without it I get the state. |
| `ref.invalidate` | "This data is old. Load it again." |
| `.family` | One provider that takes an input. `listingDetailsProvider('id-1')` and `('id-2')` are separate. |
| `.autoDispose` | Deletes the state when no screen uses it. Saves memory and gives fresh data next time. |
| `ref.listen` | Runs code when a value changes, without rebuilding. I use it to empty the search box after "Clear filters". |

---

## 5. The database

### My tables

| Table | What one row is |
|---|---|
| `listings` | One item. `seller_id` is the owner and `buyer_id` is who is getting it. |
| `listing_images` | One photo of a listing. The file itself is in Supabase Storage. |
| `offers` | One request on a listing: buy, swap or free. |
| `saved_listings` | "This user saved this listing." |
| `reviews` | One rating from one person about another, for one listing. |

Price rule, checked by the database: a sale is above 0, a giveaway is exactly 0, and a swap has no price (null).

### RLS (Row Level Security)

RLS means **the database checks every row: are you allowed to read or change it?** Even if someone does not use my app and calls the database directly, the rules still work. `auth.uid()` is the id of the signed-in user.

| Table | Who can read | Who can change |
|---|---|---|
| `listings`, `listing_images` | Any signed-in user | Only the seller |
| `saved_listings` | Only me | Only me |
| `offers` | Only the offerer and the seller | The offerer cancels; the seller accepts or declines |
| `reviews` | Any signed-in user | Only the person who wrote it |

There are two locks. A **grant** says "this type of user can use this table". **RLS** says "and only these rows". You need both.

### The rules against fake reviews

1. You cannot review yourself.
2. You can only review after the deal is **completed** (the item is sold).
3. Only the **seller** and the **recorded buyer** can review.
4. They must have really agreed: either an accepted request or swap, or both sent a message about the item.
5. The seller cannot choose any random person as the buyer.
6. A completed deal cannot be reopened, and its buyer cannot be changed.
7. One review per person per listing. The database has a `unique` rule for this.

**Example:** Omar wants to give Farida one star, but he never bought from her. He is not the buyer of any of her items, so the database refuses.

**What it cannot stop:** two friends (or one person with two accounts) can pretend to make a deal and give each other five stars. Stopping that needs more, such as phone verification or in-app payment.

### Two database functions

- **`complete_offer`** marks the items of an accepted offer as sold. In a swap, one of the two items is not mine, so RLS would block me. The function first checks that I am allowed.
- **`listing_buyer_candidates`** returns the people who have a chat with me about my item. Chats belong to M4, so the app does not read those tables itself.

---

## 6. Parts that go beyond the course

Your lectures may cover some of these. Cross out the ones you already know.

| Part | Where | How to explain it simply |
|---|---|---|
| Repository pattern with an abstract class | `marketplace_repository.dart` | "The abstract class is a menu. The mock and Supabase are two kitchens that cook the same menu." |
| RLS | The migrations | "A guard inside the database who checks every row." |
| Triggers | The migrations | "Code the database runs by itself when a row changes." |
| Database functions (`rpc`) | `complete_offer` | "A safe door for one special job that RLS normally blocks." |
| Migrations | `supabase/migrations/` | "Numbered files that build the database step by step, so the whole team has the same one." |
| `family` and `autoDispose` | `listing_details_provider.dart` | "A provider with an input, that cleans up after itself." |
| Updating the screen first | `unsave()` in `saved_listings_provider.dart` | "I remove the card at once, then save. If saving fails, the card comes back." |
| Custom form fields (`FormField`) | `category_field.dart`, `photos_field.dart` | "It lets photos and tiles show a red error, like a text field does." |
| `PopScope` | `create_listing_screen.dart` | "It catches the back button, so I can ask 'Discard changes?'" |
| `Hero` | `listing_card.dart`, `photo_gallery.dart` | "The same photo flies from the card to the next page." |
| `CustomPaint` | `photo_tiles.dart` | "Flutter has no dashed border, so I draw one." |
| Two languages and right-to-left | `lib/l10n/` | "Texts are in two files, English and Arabic. Flutter picks the right one and flips the layout." |
| Widget tests | `test/` | "A robot that taps the app and checks what is on the screen." |

---

## 7. Twenty likely questions

**1. What does your module do?**
It is the marketplace. Users sell, swap or give away hobby items, save items, send swap offers, and review each other after a deal.

**2. Explain your architecture.**
Screens watch providers. Providers call the repository. The repository gets the data and returns models. Each layer has one job.

**3. Why do you need a repository? Why not call Supabase from the screen?**
Then every screen would depend on Supabase. With a repository I can switch to fake data in one line, and test without internet.

**4. What is the difference between Notifier and AsyncNotifier?**
A Notifier has its value immediately. An AsyncNotifier's value comes later, so it can be loading, error or data.

**5. What is the difference between ref.watch and ref.read?**
`watch` rebuilds the widget when the value changes, so I use it in `build`. `read` gets the value once, so I use it in button taps.

**6. What happens if you use ref.read in build?**
The screen shows the first value but does not update when the data changes.

**7. Why Riverpod and not only setState?**
`setState` only updates one widget. Saved items appear on browse, details and the Saved screen, so they need shared state. I still use `setState` for small things inside one widget.

**8. When do you use ConsumerWidget and when ConsumerStatefulWidget?**
ConsumerWidget when I only show provider data. ConsumerStatefulWidget when I also need my own state, such as a text controller.

**9. How do you show loading, error and empty?**
An AsyncNotifier's state tells me if it is loading or has an error. If the list is empty, I show `EmptyState`. An error has a "Try again" button.

**10. What are fromMap and toMap for?**
The database gives me a Map. `fromMap` turns it into a Dart object, so I get types and fewer spelling mistakes. `toMap` turns it back to save it.

**11. What happens when an offer is accepted?**
The offer becomes accepted, the item is reserved for that person, and the other pending offers on it are declined. In a swap both items are reserved. If one is no longer available, everything fails and nothing changes.

**12. What if two offers on the same item are accepted at the same time?**
Only one works. The database only reserves items that are still active, so the second one gets an error.

**13. Why one `offers` table and not three?**
Buy, swap and free are the same idea: someone asks, the owner answers. A `type` column tells them apart, so the rules and screens are written once.

**14. What is RLS?**
Rules inside the database that check every row. For example, only the seller can edit a listing, even if someone does not use my app.

**15. The app already hides the Edit button. Why do you need RLS too?**
Hiding a button is only design. A person can call the database without the app. Real security must be in the database.

**16. How do you stop fake reviews?**
Only the seller and the buyer can review, only after the deal is completed, and only once. The buyer comes from an accepted request or a real chat. Two friends could still cheat together.

**17. How do you validate the form?**
I use a `Form` with validators. The title needs 5 to 60 characters, a sale needs a price above 0, a swap needs "trade for", and there must be at least one photo. The database checks the price again.

**18. How do you handle photos?**
`image_picker` makes them smaller: quality 70 and at most 1080 pixels wide. The file goes to Supabase Storage, and the table only saves its path. `CachedNetworkImage` keeps a copy, so it does not download again.

**19. What is not finished, and what would you improve?**
The app still uses mock data until login is ready. The Message button waits for M4's chat. There is no way to cancel an accepted offer if the other person never comes. Browse shows only 20 items, so I would add loading more while scrolling.

**20. Did you use AI?**
Yes, I used Claude Code to help write the code, and the Git commits say so. *(Finish in your own words: what you decided, what you checked, and one part you can explain line by line.)*

---

## Practise before the exam

1. Draw the diagram from part 1 on paper without looking.
2. Open `saved_listings_provider.dart` and explain every line aloud. It is short and uses most of the Riverpod ideas.
3. Run the app and do one full swap: as Farida, accept Youssef's offer in My offers, mark it as swapped, and leave a review. Say what happens in the code at each step.
