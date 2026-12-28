/// Shared enums. The values MUST match the Postgres enums in supabase/migrations.
enum ListingType { sell, swap, giveaway }

enum ListingCondition { brandNew, likeNew, good, fair }

enum ListingStatus { active, reserved, sold }

enum PostType { discussion, question, showcase }

enum EventType { workshop, meetup }

enum NotificationType {
  message,
  swapOffer,
  comment,
  like,
  follow,
  rsvp,
  review,
  eventReminder,
}

enum OfferType { buy, swap, free }

enum OfferStatus { pending, accepted, declined, cancelled }

enum ReportTarget { listing, post, comment, event, profile, message }

enum ReportReason { spam, scam, inappropriate, harassment, other }

enum ReportStatus { open, resolved, dismissed }

enum DevicePlatform { android, ios }
