// Короткие тексты от Claude: благодарности и псевдонимы.
// Ключ ANTHROPIC_API_KEY хранится только в секретах Edge Functions.
// Если ключа нет или ИИ не ответил — используются шаблоны (как в
// lib/data/ai_thanks.dart), пользователь всё равно получает текст.
import Anthropic from "npm:@anthropic-ai/sdk@1";

const MODEL = Deno.env.get("ANTHROPIC_MODEL") ?? "claude-opus-5-5";
const key = Deno.env.get("ANTHROPIC_API_KEY");
const client = key ? new Anthropic({ apiKey: key, timeout: 20_000, maxRetries: 1 }) : null;

/** Один короткий ответ текстом. null — ИИ недоступен или отказал. */
export async function shortText(system: string, prompt: string): Promise<string | null> {
  if (!client) return null;
  try {
    const res = await client.beta.messages.create({
      model: MODEL,
      max_tokens: 2000,
      output_config: { effort: "low" },
      // При отказе модели запрос сам повторится на подходящей модели.
      betas: ["server-side-fallback-2026-07-01"],
      fallbacks: "default",
      system,
      messages: [{ role: "user", content: prompt }],
    });
    if (res.stop_reason === "refusal") return null;
    const text = res.content
      .filter((b): b is Extract<typeof b, { type: "text" }> => b.type === "text")
      .map((b) => b.text)
      .join("")
      .trim();
    return text || null;
  } catch (e) {
    if (e instanceof Anthropic.RateLimitError) console.warn("Claude: rate limit");
    else if (e instanceof Anthropic.APIError) console.error(`Claude API ${e.status}: ${e.message}`);
    else console.error("Claude:", e);
    return null;
  }
}
