# Sample data for Supabase

What `dart tool/seed.dart --apply` adds. It comes from the mock repositories, keeps fixed ids, and never edits or deletes existing rows. Database triggers create the matching notifications.

## Accounts and communities (6)
| Email | Name | Governorate | Bio | Joined |
|---|---|---|---|---|
| farida@hobiverse.test | Farida Seif | Cairo | Crochet and film photography. Always up for a swap! | art, crochet, photography, plants |
| salma@hobiverse.test | Salma Adel | Giza | Baker on weekends, plant mom every day. | art, crochet, crafts, lego |
| nour@hobiverse.test | Nour Hassan | Alexandria | Painting the Alexandria sea, one canvas at a time. | crochet, plants, baking, music |
| omar@hobiverse.test | Omar Khaled | Cairo | Gamer and guitar learner. | photography, gaming, sports |
| mariam@hobiverse.test | Mariam Fathy | Dakahlia | LEGO builder and crafts teacher. | photography, baking |
| youssef@hobiverse.test | Youssef Ali | Ismailia | Padel on Fridays, photography the rest of the week. | crafts, gaming |

## Listings, one photo each (12)
| Title | Seller | Hobby | Type | Price (EGP) | Governorate | Status |
|---|---|---|---|---|---|---|
| Canon EOS 700D with 18-55mm lens | Nour | photography | sell | 9500 | Cairo | active |
| Yamaha F310 acoustic guitar | Omar | music | sell | 4200 | Alexandria | active |
| Leftover cotton yarn bundle | Farida | crochet | giveaway | 0 | Cairo | active |
| PS4 game: The Last of Us Part II | Farida | gaming | swap |  | Cairo | active |
| PS4 game: God of War | Youssef | gaming | swap |  | Giza | active |
| Pothos cuttings | Nour | plants | giveaway | 0 | Dakahlia | active |
| Winsor & Newton watercolour set (24) | Salma | art | sell | 850 | Cairo | active |
| LEGO Creator 3-in-1 set | Omar | lego | swap |  | Alexandria | active |
| Stand mixer, 5 litre bowl | Farida | baking | sell | 2300 | Cairo | active |
| Pair of padel rackets | Youssef | sports | sell | 1800 | Ismailia | active |
| Resin art starter kit | Omar | crafts | sell | 600 | Giza | sold to Mariam |
| LEGO Technic racing car | Salma | lego | swap |  | Cairo | active |

## Offers (3)
| From | For | Offering | Message | Status |
|---|---|---|---|---|
| Youssef | PS4 game: The Last of Us Part II | PS4 game: God of War | My God of War for your game? | pending |
| Salma | LEGO Creator 3-in-1 set | LEGO Technic racing car | Would you take my Technic car? | pending |
| Mariam | Resin art starter kit |  |  | accepted (extra: the sold item needs it) |

## Reviews (2)
| From | About | Item | Stars | Text |
|---|---|---|---|---|
| Mariam | Omar | Resin art starter kit | 5 | Exactly as described and easy to meet in Dokki. |
| Salma | Nour |  | 4 | Friendly and on time. |

## Posts (15)
| Author | Hobby | Type | Title or text | Photo | Liked by |
|---|---|---|---|---|---|
| Salma | crochet | showcase | My finished crochet bag | yes | Farida, Nour, Mariam |
| Omar | photography | question | Best beginner lens under 8,000 EGP? |  | Salma |
| Nour | plants | discussion | Where to buy cheap plants in Giza |  | Farida, Omar |
| Youssef | gaming | discussion | Anyone up for a weekly FIFA night in Nasr City? Thinking Thursdays after 8 pm. |  |  |
| Mariam | baking | showcase | First sourdough loaf | yes | Salma, Youssef |
| Farida | art | question | Acrylic or gouache for beginners? |  | Omar |
| Omar | sports | discussion | Cheap padel courts in New Cairo |  |  |
| Salma | lego | showcase | Weekend LEGO build | yes | Farida |
| Nour | music | question | Oud teacher in Alexandria? |  |  |
| Youssef | crafts | discussion | Tip: sand resin coasters with wet 1000-grit paper for a glass finish. |  |  |
| Mariam | crochet | showcase | My first blanket is done! | yes |  |
| Salma | art | showcase | Daily sketch challenge, day 30 | yes | Farida, Mariam, Nour |
| Farida | baking | discussion | No-knead bread that never fails | yes |  |
| Omar | music | question | Where to fix a guitar in Alex? |  |  |
| Omar | lego | question | Technic or Creator first? |  |  |

## Comments (7)
| Author | Post | Text | Notes |
|---|---|---|---|
| Nour | My finished crochet bag | Gorgeous colors! How much yarn did it take? |  |
| Salma | My finished crochet bag | Four balls of 100 g each. | reply |
| Farida | Best beginner lens under 8,000 EGP? | A used 50 mm f/1.8 is perfect for street. |  |
| Omar | Best beginner lens under 8,000 EGP? | Thanks! Is autofocus fast enough? | reply |
| Mariam | Best beginner lens under 8,000 EGP? | Get the 50 mm f/1.8 STM. It is about 6,500 EGP and very sharp. | best answer |
| Salma | Acrylic or gouache for beginners? | Acrylics. They dry fast and forgive mistakes. |  |
| Omar | Anyone up for a weekly FIFA night in Nasr City? Thinking Thursdays after 8 pm. | Count me in! |  |

## Follows (7)
| Follower | Follows |
|---|---|
| Farida | Salma |
| Farida | Omar |
| Salma | Farida |
| Nour | Farida |
| Omar | Salma |
| Mariam | Salma |
| Mariam | Farida |

## Events, one photo each (10)
| Title | Organizer | Hobby | Type | Days from seeding | Price (EGP) | Places | Going |
|---|---|---|---|---|---|---|---|
| Amigurumi for beginners | Salma | crochet | workshop | 3 | 350 | 12 | Farida, Nour, Mariam |
| Golden hour photo walk on Al-Muizz Street | Omar | photography | meetup | 5 | 0 |  | Farida, Salma |
| Plant swap at Al-Azhar Park | Nour | plants | meetup | 7 | 0 |  |  |
| Sourdough basics | Mariam | baking | workshop | 4 | 450 | 2 | Salma, Nour |
| FIFA night | Youssef | gaming | meetup | 2 | 0 | 16 | Omar |
| Sketching the Pyramids | Farida | art | workshop | 10 | 200 | 10 | Salma |
| Padel mixer | Omar | sports | meetup | 6 | 300 | 8 |  |
| LEGO build-off | Salma | lego | meetup | -10 | 0 |  |  |
| Watercolour basics in Zamalek | Salma | art | workshop | 12 | 250 | 8 |  |
| Acoustic jam at Stanley | Omar | music | meetup | 14 | 0 |  |  |

## Chat messages (4)
| Chat with Farida | About | From | Text |
|---|---|---|---|
| Salma | Stand mixer, 5 litre bowl | Salma | Hi Farida! Is the stand mixer still available? |
| Salma | Stand mixer, 5 litre bowl | Farida | Yes it is 😊 It works perfectly. |
| Salma | Stand mixer, 5 litre bowl | Salma | Could we meet in Nasr City on Friday? |
| Omar |  | Omar | Loved your crochet post, where do you buy yarn? |
