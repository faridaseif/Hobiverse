/// Shared enums. The values MUST match the Postgres enums in supabase/migrations.
enum ListingType { sell, swap, giveaway }

enum ListingCondition { brandNew, likeNew, good, fair }

enum ListingStatus { active, reserved, sold }

enum PostType { discussion, question, showcase }

enum EventType { workshop, meetup }

enum NotificationType { message, swapOffer, comment, like, follow, rsvp, review }
