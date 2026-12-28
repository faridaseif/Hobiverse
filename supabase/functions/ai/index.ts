// The AI features of the app: translation, hobby finder and kit planner.
// The Anthropic key stays here; the app only sends what the person chose.
//
// Each request: check who is asking, check the input, read the real content
// from the database, count the request, ask Claude, check the answer.
import Anthropic from "npm:@anthropic-ai/sdk@^1.25.0";
import { createClient, type SupabaseClient } from "npm:@supabase/supabase-js@^2";

import { discoverPrompt, planPrompt, translatePrompt } from "./prompts.ts";
import {
  AiError,
  checkMatches,
  checkPlan,
  checkTranslation,
  discoverSchema,
  planSchema,
  readDiscover,
  readPlan,
  readTranslate,
  translationSchema,
} from "./rules.ts";

const MODEL = "claude-haiku-5-5";
const APP_LIMIT = 1000; // requests a day for everyone together
const USER_LIMITS = { translate: 60, discover: 10, plan: 10 }; // a day per person

const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

type Row = Record<string, unknown>;
type Kind = keyof typeof USER_LIMITS;

/** The server's database key. Supabase provides it: the new kind, or the older one. */
function serverKey(): string {
  const keys = Deno.env.get("SUPABASE_SECRET_KEYS");
  const key = keys ? JSON.parse(keys).default : null;
  return key ?? Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
}

/** What a request needs: who is asking and two ways into the database. */
interface Caller {
  userId: string;
  asUser: SupabaseClient; // sees what this person may see
  asServer: SupabaseClient; // only for the cache and the counter
}

const claude = new Anthropic({ timeout: 45_000, maxRetries: 1 }); // reads ANTHROPIC_API_KEY

function reply(status: number, body: unknown): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...CORS, "Content-Type": "application/json" },
  });
}

/** The signed-in person, or an error. */
async function identify(req: Request): Promise<Caller> {
  const token = req.headers.get("Authorization") ?? "";
  const url = Deno.env.get("SUPABASE_URL")!;
  const publicKey = req.headers.get("apikey") ?? Deno.env.get("SUPABASE_ANON_KEY")!;
  const options = { auth: { persistSession: false, autoRefreshToken: false } };
  const asUser = createClient(url, publicKey, {
    ...options,
    global: { headers: { Authorization: token } },
  });
  const { data } = await asUser.auth.getUser(token.replace(/^Bearer /i, ""));
  if (!data.user) throw new AiError("signed_out", 401);
  const asServer = createClient(url, serverKey(), options);
  return { userId: data.user.id, asUser, asServer };
}

/** Counts one request, or stops when the day's limit is reached. */
async function takeTurn(caller: Caller, kind: Kind) {
  const { data, error } = await caller.asServer.rpc("take_ai_turn", {
    for_user: caller.userId,
    turn_kind: kind,
    user_limit: USER_LIMITS[kind],
    app_limit: APP_LIMIT,
  });
  if (error) throw error;
  if (data !== true) throw new AiError("limit", 429);
}

/** Asks Claude for JSON that follows [schema]. */
async function ask(system: string, data: unknown, schema: Row, effort: "low" | "medium") {
  const message = await claude.messages.create({
    model: MODEL,
    max_tokens: 16000,
    system,
    messages: [{ role: "user", content: JSON.stringify(data) }],
    output_config: { effort, format: { type: "json_schema", schema } },
  });
  if (message.stop_reason === "refusal") throw new AiError("refused", 422);
  if (message.stop_reason !== "end_turn") throw new AiError("unavailable", 502);
  const answer = message.content.findLast((block) => block.type === "text");
  if (answer?.type !== "text") throw new AiError("unavailable", 502);
  return JSON.parse(answer.text) as Row;
}

async function sha256(text: string): Promise<string> {
  const bytes = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(text));
  return [...new Uint8Array(bytes)].map((b) => b.toString(16).padStart(2, "0")).join("");
}

// Where each kind of content keeps its text.
const TEXTS = {
  post: { table: "posts", title: "title", body: "body" },
  comment: { table: "comments", title: null, body: "body" },
  listing: { table: "listings", title: "title", body: "description" },
  event: { table: "events", title: "title", body: "description" },
};

/** Translates one text, from the cache when it was done before. */
async function translate(caller: Caller, body: Row) {
  const { type, id, language } = readTranslate(body);
  const place = TEXTS[type];
  // Read as the user, so nobody can translate what they may not see.
  const columns = place.title ? `${place.title}, ${place.body}` : place.body;
  const { data, error } = await caller.asUser
    .from(place.table).select(columns).eq("id", id).maybeSingle();
  if (error) throw error;
  if (!data) throw new AiError("not_found", 404);
  const row = data as unknown as Record<string, string | null>;
  const original = {
    title: (place.title && row[place.title]) || "",
    body: row[place.body] || "",
  };

  const hash = await sha256(JSON.stringify(original));
  const saved = await caller.asServer.from("translations").select("source_hash, texts")
    .match({ content_type: type, content_id: id, target_lang: language }).maybeSingle();
  if (saved.data?.source_hash === hash) return saved.data.texts;

  await takeTurn(caller, "translate");
  const answer = await ask(translatePrompt(language), original, translationSchema, "low");
  const texts = checkTranslation(answer, original);
  // A failure to save costs a second translation later, nothing more.
  await caller.asServer.from("translations").upsert({
    content_type: type,
    content_id: id,
    target_lang: language,
    source_hash: hash,
    texts,
    created_at: new Date().toISOString(),
  });
  return texts;
}

/** Recommends up to three of the app's hobbies. */
async function discover(caller: Caller, body: Row) {
  const { language, ...person } = readDiscover(body);
  const { data: hobbies, error } = await caller.asUser
    .from("hobbies").select("id, slug, name_en, name_ar");
  if (error) throw error;
  const slugs = hobbies.map((hobby) => hobby.slug as string);

  await takeTurn(caller, "discover");
  const answer = await ask(
    discoverPrompt(language),
    { person, hobbies: hobbies.map(({ slug, name_en }) => ({ slug, name: name_en })) },
    discoverSchema(slugs),
    "medium",
  );
  return {
    matches: checkMatches(answer, slugs).map(({ hobby, ...rest }) => ({
      hobby_id: hobbies.find((row) => row.slug === hobby)!.id,
      ...rest,
    })),
  };
}

/** Plans a starter kit and points to real listings that fit. */
async function plan(caller: Caller, body: Row) {
  const { hobbyId, language, ...person } = readPlan(body);
  const [hobby, guides, listings] = await Promise.all([
    caller.asUser.from("hobbies").select("name_en").eq("id", hobbyId).maybeSingle(),
    caller.asUser.from("hobby_guides").select("starter_items").eq("hobby_id", hobbyId),
    caller.asUser.from("listings").select("id, title, description, type, price, condition")
      .match({ hobby_id: hobbyId, status: "active" })
      .in("type", ["sell", "giveaway"])
      .neq("seller_id", caller.userId)
      .lte("price", person.budget)
      .order("created_at", { ascending: false }).limit(60),
  ]);
  if (hobby.error || listings.error) throw hobby.error ?? listings.error;
  if (!hobby.data) throw new AiError("not_found", 404);

  await takeTurn(caller, "plan");
  const answer = await ask(
    planPrompt(language),
    {
      hobby: hobby.data.name_en,
      person,
      guide_items: (guides.data ?? []).flatMap((guide) => guide.starter_items ?? []),
      listings: listings.data.map((row) => ({
        ...row,
        description: String(row.description ?? "").slice(0, 200),
      })),
    },
    planSchema,
    "medium",
  );
  return checkPlan(answer, listings.data.map((row) => row.id as string));
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: CORS });
  try {
    if (req.method !== "POST") throw new AiError("bad_request", 405);
    const caller = await identify(req);
    const body = await req.json().catch(() => null) as Row | null;
    if (body === null || typeof body !== "object") throw new AiError("bad_request", 400);
    switch (body.action) {
      case "translate":
        return reply(200, await translate(caller, body));
      case "discover":
        return reply(200, await discover(caller, body));
      case "plan":
        return reply(200, await plan(caller, body));
      default:
        throw new AiError("bad_request", 400);
    }
  } catch (error) {
    if (error instanceof AiError) return reply(error.status, { error: error.problem });
    // The log gets the kind of failure, never what people wrote.
    console.error("ai failed:", error instanceof Error ? error.name : "database error");
    return reply(503, { error: "unavailable" });
  }
});
