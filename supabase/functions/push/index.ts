// Sends one notification to the person's phones with Firebase Cloud Messaging.
// Only the database calls this, with a shared secret: deploy it with
// --no-verify-jwt. Secrets: PUSH_SECRET and FIREBASE_SERVICE_ACCOUNT (the JSON
// key of a service account that may only send messages).
import { createClient } from "npm:@supabase/supabase-js@^2";

import { pushText } from "./texts.ts";

type Account = { project_id: string; client_email: string; private_key: string };

const encoder = new TextEncoder();
let saved = { token: "", until: 0 }; // Google's access token, for an hour

/** The server's database key. Supabase provides it: the new kind, or the older one. */
function serverKey(): string {
  const keys = Deno.env.get("SUPABASE_SECRET_KEYS");
  const key = keys ? JSON.parse(keys).default : null;
  return key ?? Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
}

/** Compares two secrets without showing how much of them matched. */
async function sameSecret(given: string, expected: string): Promise<boolean> {
  if (!expected) return false;
  const [a, b] = await Promise.all(
    [given, expected].map((text) => crypto.subtle.digest("SHA-256", encoder.encode(text))),
  );
  const left = new Uint8Array(a);
  const right = new Uint8Array(b);
  let different = 0;
  for (let i = 0; i < left.length; i++) different |= left[i] ^ right[i];
  return different === 0;
}

function base64url(data: Uint8Array | string): string {
  const bytes = typeof data === "string" ? encoder.encode(data) : data;
  let binary = "";
  for (const byte of bytes) binary += String.fromCharCode(byte);
  return btoa(binary).replaceAll("+", "-").replaceAll("/", "_").replace(/=+$/, "");
}

/** Signs in to Google as the service account. */
async function accessToken(account: Account): Promise<string> {
  const now = Math.floor(Date.now() / 1000);
  if (saved.until > now + 60) return saved.token;
  const pem = account.private_key.replace(/-----[^-]+-----|\s/g, "");
  const key = await crypto.subtle.importKey(
    "pkcs8",
    Uint8Array.from(atob(pem), (letter) => letter.charCodeAt(0)),
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const claims = {
    iss: account.client_email,
    scope: "https://www.googleapis.com/auth/firebase.messaging",
    aud: "https://oauth2.googleapis.com/token",
    iat: now,
    exp: now + 3600,
  };
  const unsigned = `${base64url(JSON.stringify({ alg: "RS256", typ: "JWT" }))}.${
    base64url(JSON.stringify(claims))
  }`;
  const signature = await crypto.subtle.sign("RSASSA-PKCS1-v1_5", key, encoder.encode(unsigned));
  const response = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion: `${unsigned}.${base64url(new Uint8Array(signature))}`,
    }),
  });
  if (!response.ok) throw new Error(`google sign-in ${response.status}`);
  const answer = await response.json();
  saved = { token: answer.access_token, until: now + answer.expires_in };
  return saved.token;
}

Deno.serve(async (req) => {
  const secret = Deno.env.get("PUSH_SECRET") ?? "";
  if (!await sameSecret(req.headers.get("x-push-secret") ?? "", secret)) {
    return new Response("no", { status: 401 });
  }
  try {
    const { notification_id: id } = await req.json();
    const db = createClient(
      Deno.env.get("SUPABASE_URL")!,
      serverKey(),
      { auth: { persistSession: false, autoRefreshToken: false } },
    );
    const { data: row, error } = await db.from("notifications")
      .select("id, user_id, actor_id, type, entity_id").eq("id", id).maybeSingle();
    if (error) throw new Error(`database ${error.code}`);
    if (!row) return new Response("gone");

    const [actor, settings, tokens, event] = await Promise.all([
      db.from("profiles").select("full_name, username").eq("id", row.actor_id).maybeSingle(),
      db.from("notification_settings").select().eq("user_id", row.user_id).maybeSingle(),
      db.from("device_tokens").select("token").eq("user_id", row.user_id),
      row.type === "event_reminder"
        ? db.from("events").select("title").eq("id", row.entity_id).maybeSingle()
        : Promise.resolve({ data: null }),
    ]);
    const name = actor.data?.full_name || actor.data?.username || "";
    const body = pushText(row.type, name, event.data?.title ?? "", settings.data);
    if (body === null || !tokens.data?.length) return new Response("nothing to send");

    const account = JSON.parse(Deno.env.get("FIREBASE_SERVICE_ACCOUNT")!) as Account;
    const google = await accessToken(account);
    await Promise.all(tokens.data.map(async ({ token }) => {
      const response = await fetch(
        `https://fcm.googleapis.com/v1/projects/${account.project_id}/messages:send`,
        {
          method: "POST",
          headers: { Authorization: `Bearer ${google}`, "Content-Type": "application/json" },
          body: JSON.stringify({
            message: {
              token,
              notification: { title: "Hobiverse", body },
              // What to open; the same columns as in the app's own list.
              data: {
                id: row.id,
                type: row.type,
                actor_id: row.actor_id,
                entity_id: row.entity_id ?? "",
              },
              // A second message in one chat replaces the first notification.
              android: {
                priority: "HIGH",
                notification: { tag: `${row.type}-${row.entity_id ?? row.actor_id}` },
              },
            },
          }),
        },
      );
      if (response.ok) return;
      const problem = JSON.stringify(await response.json().catch(() => ({})));
      if (problem.includes("UNREGISTERED")) {
        // The app was removed from that phone.
        await db.from("device_tokens").delete().eq("token", token);
      } else {
        console.error("push failed:", response.status);
      }
    }));
    return new Response("sent");
  } catch (error) {
    console.error("push failed:", error instanceof Error ? error.message : "unknown");
    return new Response("failed", { status: 500 });
  }
});
