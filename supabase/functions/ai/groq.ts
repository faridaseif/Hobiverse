// Talks to Groq, the service that runs the AI model. Free tier: about 10
// requests and 8,000 tokens a minute, and 100 requests a day, for everyone.
import { AiError, answerRoom } from "./rules.ts";

const ENDPOINT = "https://api.groq.com/openai/v1/chat/completions";
const MODEL = "openai/gpt-oss-120b"; // multilingual, and keeps to a JSON schema
const PATIENCE = 22_000; // ms for one try; the app gives up after 60 seconds
const LONGEST_WAIT = 12; // seconds to wait for a new minute before trying again

/** What the model needs for one answer. */
export interface Question {
  system: string;
  data: unknown;
  schemaName: string;
  schema: Record<string, unknown>;
  effort: "low" | "medium";
  maxAnswer: number; // tokens
}

/** Asks the model for JSON that follows the schema. Tries again once. */
export async function ask(question: Question, lastTry = false): Promise<Record<string, unknown>> {
  const { system, schemaName: name, schema } = question;
  const content = JSON.stringify(question.data);
  const response = await fetch(ENDPOINT, {
    method: "POST",
    signal: AbortSignal.timeout(PATIENCE),
    headers: {
      Authorization: `Bearer ${Deno.env.get("GROQ_API_KEY")}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({
      model: MODEL,
      messages: [{ role: "system", content: system }, { role: "user", content }],
      reasoning_effort: question.effort,
      include_reasoning: false,
      max_completion_tokens: answerRoom(system + JSON.stringify(schema) + content, question.maxAnswer),
      response_format: { type: "json_schema", json_schema: { name, strict: true, schema } },
    }),
  });

  if (!response.ok) {
    await response.body?.cancel();
    // The log gets the status, never what people wrote.
    console.error("groq answered", response.status);
    const wait = Number(response.headers.get("retry-after") ?? 1);
    const busy = response.status === 429;
    if ((busy || response.status >= 500) && !lastTry && wait <= LONGEST_WAIT) {
      await new Promise((done) => setTimeout(done, wait * 1000));
      return ask(question, true);
    }
    // No requests left today, or a long wait: the day's share is used up.
    const dayIsOver = response.headers.get("x-ratelimit-remaining-requests") === "0" || wait > 120;
    if (busy && dayIsOver) throw new AiError("limit", 429);
    throw new AiError("unavailable", 502);
  }

  const choice = (await response.json()).choices?.[0];
  if (choice?.message?.refusal) throw new AiError("refused", 422);
  // "length" means the answer was cut off.
  if (choice?.finish_reason !== "stop" || !choice.message?.content) {
    throw new AiError("unavailable", 502);
  }
  return JSON.parse(choice.message.content);
}
