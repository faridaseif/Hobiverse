// Checks what comes in from the app and what comes back from the AI.
// No imports, so `node --test` can run the tests without Supabase.

/** What the app is told when something goes wrong. */
export type Problem =
  | "bad_request"
  | "signed_out"
  | "not_found"
  | "limit"
  | "refused"
  | "unavailable";

/** An error with the HTTP status and the word the app understands. */
export class AiError extends Error {
  problem: Problem;
  status: number;
  constructor(problem: Problem, status: number) {
    super(problem);
    this.problem = problem;
    this.status = status;
  }
}

export const LANGUAGES = ["ar", "en"] as const;
export const LEVELS = ["beginner", "some", "experienced"] as const;
export const CONTENT = ["post", "comment", "listing", "event"] as const;

type Row = Record<string, unknown>;
const bad = () => new AiError("bad_request", 400);

/** The value if it is one of the allowed ones. */
function oneOf<T extends string>(value: unknown, allowed: readonly T[]): T {
  if (typeof value === "string" && (allowed as readonly string[]).includes(value)) {
    return value as T;
  }
  throw bad();
}

/** Trimmed text up to [max] characters. */
function text(value: unknown, max: number): string {
  if (value === undefined || value === null) return "";
  if (typeof value !== "string" || value.trim().length > max) throw bad();
  return value.trim();
}

/** A number inside the range. */
function number(value: unknown, min: number, max: number): number {
  if (typeof value !== "number" || !Number.isFinite(value) || value < min || value > max) {
    throw bad();
  }
  return value;
}

function uuid(value: unknown): string {
  if (typeof value === "string" && /^[0-9a-f-]{36}$/i.test(value)) return value;
  throw bad();
}

/** The request for a translation. */
export function readTranslate(body: Row) {
  return {
    type: oneOf(body.content_type, CONTENT),
    id: uuid(body.content_id),
    language: oneOf(body.language, LANGUAGES),
  };
}

/** The answers of the hobby finder. */
export function readDiscover(body: Row) {
  const interests = body.interests;
  if (!Array.isArray(interests) || interests.length < 1 || interests.length > 10) throw bad();
  return {
    interests: interests.map((item) => text(item, 60)).filter((item) => item !== ""),
    level: oneOf(body.level, LEVELS),
    budget: number(body.budget, 0, 1_000_000),
    hours: number(body.hours, 1, 60),
    preferences: text(body.preferences, 300),
    language: oneOf(body.language, LANGUAGES),
  };
}

/** The form of the kit planner. */
export function readPlan(body: Row) {
  return {
    hobbyId: uuid(body.hobby_id),
    level: oneOf(body.level, LEVELS),
    budget: number(body.budget, 1, 1_000_000),
    preferences: text(body.preferences, 300),
    language: oneOf(body.language, LANGUAGES),
  };
}

const MINUTE = 7800; // Groq's free tokens a minute, with a little to spare

/**
 * How long an answer may be, in tokens, so that the request and its answer fit
 * in one free minute. Arabic takes about one token for every two letters.
 */
export function answerRoom(request: string, most: number): number {
  const latin = request.replace(/[^\x00-\x7f]/g, "").length;
  const asked = Math.ceil(latin / 3.5 + (request.length - latin) / 2);
  return Math.max(1000, Math.min(most, MINUTE - asked));
}

const string = { type: "string" };

export const translationSchema = {
  type: "object",
  properties: { title: string, body: string },
  required: ["title", "body"],
  additionalProperties: false,
};

/** Only hobbies that exist in the database can be answered. */
export function discoverSchema(slugs: string[]) {
  return {
    type: "object",
    properties: {
      matches: {
        type: "array",
        items: {
          type: "object",
          properties: { hobby: { type: "string", enum: slugs }, why: string, first_step: string },
          required: ["hobby", "why", "first_step"],
          additionalProperties: false,
        },
      },
    },
    required: ["matches"],
    additionalProperties: false,
  };
}

export const planSchema = {
  type: "object",
  properties: {
    advice: string,
    items: {
      type: "array",
      items: {
        type: "object",
        properties: {
          name_en: string,
          name_ar: string,
          note: string,
          essential: { type: "boolean" },
          est_price: { type: "number" },
          listing_ids: { type: "array", items: string },
        },
        required: ["name_en", "name_ar", "note", "essential", "est_price", "listing_ids"],
        additionalProperties: false,
      },
    },
  },
  required: ["advice", "items"],
  additionalProperties: false,
};

const unusable = () => new AiError("unavailable", 502);
const cut = (value: unknown, max: number) =>
  typeof value === "string" ? value.trim().slice(0, max) : "";

/** Text without our own listing ids ("L1"), which mean nothing to people. */
const withoutIds = (value: unknown, max: number) =>
  cut(value, max + 100)
    .replace(/\s*\(?(?:(?:from|in|listing|من|في|رقم)\s+)*\bL\d{1,2}\b\)?/gi, "")
    .trim().slice(0, max);

/** The translation, or an error when a text went missing. */
export function checkTranslation(answer: Row, original: { title: string; body: string }) {
  const title = cut(answer.title, 1000);
  const body = cut(answer.body, 20000);
  if ((original.title && !title) || (original.body && !body)) throw unusable();
  return { title: original.title ? title : "", body: original.body ? body : "" };
}

/** Whether [texts] are in the language that was asked for. Names may differ. */
export function isInLanguage(texts: string[], language: string): boolean {
  const all = texts.join(" ");
  const arabic = (all.match(/[\u0600-\u06ff]/g) ?? []).length;
  const latin = (all.match(/[a-z]/gi) ?? []).length;
  return arabic + latin === 0 || (arabic > latin) === (language === "ar");
}

/** Up to three different real hobbies, each with a reason. */
export function checkMatches(answer: Row, slugs: string[]) {
  const seen = new Set<string>();
  const matches = [];
  for (const item of Array.isArray(answer.matches) ? answer.matches as Row[] : []) {
    const hobby = item?.hobby;
    const why = cut(item?.why, 600);
    if (typeof hobby !== "string" || !slugs.includes(hobby) || seen.has(hobby) || !why) continue;
    seen.add(hobby);
    matches.push({ hobby, why, first_step: cut(item.first_step, 400) });
    if (matches.length === 3) break;
  }
  if (matches.length === 0) throw unusable();
  return matches;
}

/**
 * Up to 12 kit items. Prices stay estimates; a listing id that was not in the
 * list we sent is dropped, and one listing covers only one item.
 */
export function checkPlan(answer: Row, listingIds: string[]) {
  const used = new Set<string>();
  const items = [];
  for (const item of Array.isArray(answer.items) ? answer.items as Row[] : []) {
    const nameEn = cut(item?.name_en, 80);
    const nameAr = cut(item?.name_ar, 80);
    const price = item?.est_price;
    if (!nameEn || !nameAr || typeof price !== "number" || !(price >= 0) || price > 1_000_000) {
      continue;
    }
    const ids = [];
    for (const id of Array.isArray(item.listing_ids) ? item.listing_ids : []) {
      if (typeof id !== "string" || !listingIds.includes(id) || used.has(id)) continue;
      used.add(id);
      ids.push(id);
    }
    items.push({
      name_en: nameEn,
      name_ar: nameAr,
      note: withoutIds(item.note, 300),
      essential: item.essential === true,
      est_price: Math.round(price),
      listing_ids: ids.slice(0, 3),
    });
    if (items.length === 12) break;
  }
  if (!items.some((item) => item.essential)) throw unusable();
  return { advice: withoutIds(answer.advice, 600), items };
}
