// The words of a push, the same as in the app's own list (lib/l10n).
// No imports, so `node --test` can run the tests without Supabase.

export type Settings = {
  language: string;
  messages: boolean;
  offers: boolean;
  community: boolean;
  events: boolean;
};

type Topic = "messages" | "offers" | "community" | "events";
type Text = (name: string, event: string) => string;

const KINDS: Record<string, { topic: Topic; en: Text; ar: Text }> = {
  message: {
    topic: "messages",
    en: (name) => `${name} sent you a message`,
    ar: (name) => `${name} بعتلك رسالة`,
  },
  swap_offer: {
    topic: "offers",
    en: (name) => `Offer update from ${name}`,
    ar: (name) => `تحديث على عرض من ${name}`,
  },
  review: {
    topic: "offers",
    en: (name) => `${name} left you a review`,
    ar: (name) => `${name} كتبلك تقييم`,
  },
  comment: {
    topic: "community",
    en: (name) => `${name} left you a comment`,
    ar: (name) => `${name} سابلك تعليق`,
  },
  like: {
    topic: "community",
    en: (name) => `${name} liked your post`,
    ar: (name) => `${name} عمل لايك على البوست بتاعك`,
  },
  follow: {
    topic: "community",
    en: (name) => `${name} started following you`,
    ar: (name) => `${name} بدأ يتابعك`,
  },
  rsvp: {
    topic: "events",
    en: (name) => `${name} is going to your event`,
    ar: (name) => `${name} هيحضر الإيفنت بتاعك`,
  },
  event_reminder: {
    topic: "events",
    en: (_, event) => `Coming up within a day: ${event}`,
    ar: (_, event) => `فاضل أقل من يوم على: ${event}`,
  },
};

/** The text to send, or null when this person turned the topic off. */
export function pushText(
  type: string,
  name: string,
  event: string,
  settings: Settings | null,
): string | null {
  const kind = KINDS[type];
  if (!kind) return null; // a newer type this function doesn't know
  if (settings && !settings[kind.topic]) return null;
  const arabic = settings?.language === "ar";
  const who = name || (arabic ? "حد" : "Someone");
  return (arabic ? kind.ar : kind.en)(who, event).slice(0, 200);
}
