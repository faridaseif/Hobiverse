// Run with: node --test --experimental-strip-types supabase/functions/ai/rules.test.ts
import assert from "node:assert/strict";
import { test } from "node:test";

import * as prompts from "./prompts.ts";
import * as rules from "./rules.ts";

const id = "11111111-1111-4111-8111-111111111111";
const other = "22222222-2222-4222-8222-222222222222";
const item = {
  name_en: "Yarn", name_ar: "خيط", note: "Cotton", essential: true, est_price: 149.6,
  listing_ids: [] as string[],
};

test("refuses input that is missing, too long or of the wrong kind", () => {
  const good = { interests: ["art"], level: "beginner", budget: 500, hours: 3, language: "ar" };
  assert.equal(rules.readDiscover(good).preferences, "");
  for (const change of [
    { interests: [] }, { interests: "art" }, { level: "expert" }, { budget: -1 },
    { budget: "500" }, { hours: 0 }, { language: "fr" }, { preferences: "x".repeat(301) },
  ]) {
    assert.throws(() => rules.readDiscover({ ...good, ...change }), /bad_request/);
  }
  assert.throws(() => rules.readTranslate({ content_type: "message", content_id: id, language: "ar" }));
  assert.throws(() => rules.readTranslate({ content_type: "post", content_id: "1 or 1=1", language: "ar" }));
  assert.throws(() => rules.readPlan({ hobby_id: id, level: "some", budget: 0, language: "en" }));
});

test("keeps only hobbies that exist, once each, three at most", () => {
  const match = (hobby: string) => ({ hobby, why: "Because", first_step: "Start" });
  const slugs = ["art", "music", "lego", "plants"];
  const found = rules.checkMatches(
    { matches: ["art", "falconry", "art", "music", "lego", "plants"].map(match) }, slugs);
  assert.deepEqual(found.map((m) => m.hobby), ["art", "music", "lego"]);
  assert.throws(() => rules.checkMatches({ matches: [match("falconry")] }, slugs), /unavailable/);
});

test("drops invented listings and uses a real one once", () => {
  const plan = rules.checkPlan({
    advice: "Start small",
    items: [
      { ...item, listing_ids: [other, id] },
      { ...item, name_en: "Hook", listing_ids: [id] },
    ],
  }, [id]);
  assert.deepEqual(plan.items.map((i) => i.listing_ids), [[id], []]);
  assert.equal(plan.items[0].est_price, 150);
});

test("refuses a kit with bad prices or nothing essential", () => {
  assert.throws(() => rules.checkPlan({ items: [{ ...item, est_price: -5 }] }, []));
  assert.throws(() => rules.checkPlan({ items: [{ ...item, est_price: NaN }] }, []));
  assert.throws(() => rules.checkPlan({ items: [{ ...item, essential: false }] }, []));
  assert.throws(() => rules.checkPlan({}, []));
});

test("a translation must have every text the original has", () => {
  const original = { title: "Hello", body: "Text" };
  assert.deepEqual(rules.checkTranslation({ title: "أهلا", body: "نص" }, original),
    { title: "أهلا", body: "نص" });
  assert.throws(() => rules.checkTranslation({ title: "أهلا", body: "" }, original), /unavailable/);
  assert.equal(rules.checkTranslation({ title: "made up", body: "نص" }, { title: "", body: "Text" }).title, "");
});

test("leaves room for the answer in one free minute", () => {
  assert.equal(rules.answerRoom("short", 5000), 5000);
  // The longest post, in either language, still gets a full answer.
  assert.ok(rules.answerRoom("a".repeat(5200 + 1500), 5000) >= 5000);
  assert.ok(rules.answerRoom("ا".repeat(5200) + "a".repeat(1500), 5000) >= 4500);
  assert.equal(rules.answerRoom("ا".repeat(90000), 5000), 1000);
});

test("every field is required, as strict mode needs", () => {
  const check = (schema: Record<string, any>) => {
    if (schema.type === "array") return check(schema.items);
    if (schema.type !== "object") return;
    assert.deepEqual([...schema.required].sort(), Object.keys(schema.properties).sort());
    assert.equal(schema.additionalProperties, false);
    Object.values(schema.properties).forEach((child) => check(child as Record<string, any>));
  };
  [rules.translationSchema, rules.planSchema, rules.discoverSchema(["art"])].forEach(check);
});

test("our own listing ids never reach the reader", () => {
  const kit = rules.checkPlan({
    advice: "خليك مع الخيط المجاني ده من L1 واختار إبرة 4 mm.",
    items: [{ ...item, note: "Take the yarn (listing L12), size XL2 is fine" }],
  }, []);
  assert.equal(kit.advice, "خليك مع الخيط المجاني ده واختار إبرة 4 mm.");
  assert.equal(kit.items[0].note, "Take the yarn, size XL2 is fine");
});

test("knows an answer in the wrong language", () => {
  assert.ok(rules.isInLanguage(["Crochet is calm", "Try a كروشيه stitch"], "en"));
  assert.ok(rules.isInLanguage(["جرب LEGO في البيت مع صاحبك"], "ar"));
  assert.ok(!rules.isInLanguage(["إنت بتحب الهدوء"], "en"));
  assert.ok(!rules.isInLanguage(["You like calm"], "ar"));
});

test("English prompts say nothing about writing in Arabic, apart from item names", () => {
  assert.doesNotMatch(prompts.discoverPrompt("en"), /Arabic|[\u0600-\u06ff]/);
  assert.doesNotMatch(prompts.planPrompt("en"), /dialect|[\u0600-\u06ff]/);
  assert.match(prompts.discoverPrompt("ar"), /Egyptian Arabic.*masculine/s);
});
