// Run with: node --test --experimental-strip-types supabase/functions/push/texts.test.ts
import assert from "node:assert/strict";
import { test } from "node:test";

import { pushText } from "./texts.ts";

const all = { language: "en", messages: true, offers: true, community: true, events: true };

test("follows the language and falls back to English", () => {
  assert.equal(pushText("like", "Salma", "", null), "Salma liked your post");
  assert.equal(pushText("like", "سلمى", "", { ...all, language: "ar" }), "سلمى عمل لايك على البوست بتاعك");
  assert.match(pushText("event_reminder", "Salma", "Photo walk", all)!, /Photo walk/);
  assert.equal(pushText("message", "", "", all), "Someone sent you a message");
});

test("sends nothing for a topic that is off", () => {
  const off = { ...all, community: false, events: false };
  for (const type of ["comment", "like", "follow", "rsvp", "event_reminder"]) {
    assert.equal(pushText(type, "Salma", "Walk", off), null);
  }
  for (const type of ["message", "swap_offer", "review"]) {
    assert.notEqual(pushText(type, "Salma", "", off), null);
  }
  assert.equal(pushText("something_new", "Salma", "", all), null);
});
