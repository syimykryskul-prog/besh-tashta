// POST /functions/v1/ai-nickname { "lang": "ru" | "ky", "gender": "male" | "female" | "company" }
// → { "nicknames": ["Ак Шумкар", "Тоо Бүркүтү", "Жаркын Жол"], "source": "ai" | "template" }
// Псевдоним при первом входе (можно оставить или написать свой).
import { fail, handler, json, readJson } from "../_shared/http.ts";
import { adminClient, currentUserId } from "../_shared/db.ts";
import { shortText } from "../_shared/ai.ts";

const FALLBACK = {
  male: ["Ак Шумкар", "Тоо Бүркүтү", "Жаркын Жол", "Кара Куш", "Шамал", "Ала-Тоо"],
  female: ["Асман Жылдыз", "Гүл Шоола", "Ай Нуру", "Мээр Нуру", "Көк Жаз", "Ысык Нур"],
  company: ["Жакшы Иш", "Ак Ниет", "Береке", "Ынтымак", "Мээрим", "Жарык"],
};

Deno.serve(handler(async (req) => {
  const me = await currentUserId(req);
  if (!me) return fail("auth_required", "Войдите", 401);
  const b = await readJson<{ gender?: "male" | "female" | "company" }>(req);
  const gender = b?.gender && b.gender in FALLBACK ? b.gender : "male";

  // Уже занятые псевдонимы — чтобы не повторяться.
  const { data: taken } = await adminClient().from("profiles").select("nickname").not("nickname", "is", null).limit(500);
  const used = new Set((taken ?? []).map((r) => (r.nickname as string).toLowerCase()));

  const ai = await shortText(
    "Придумай псевдонимы для участника благотворительного приложения в Кыргызстане. " +
      "Красивые, добрые, из кыргызских слов (природа, небо, свет, доброта), 1–2 слова, до 20 символов, " +
      "кириллица. Без имён реальных людей, без цифр. Выведи ровно 5 вариантов, по одному в строке, без нумерации.",
    `Кто: ${gender === "female" ? "женщина" : gender === "company" ? "компания" : "мужчина"}\n` +
      `Не повторять: ${[...used].slice(0, 80).join(", ") || "—"}`,
  );

  const parsed = (ai ?? "").split("\n")
    .map((s) => s.replace(/^[\s\-–•\d.)]+/, "").trim())
    .filter((s) => s.length >= 2 && s.length <= 24 && !used.has(s.toLowerCase()));
  if (parsed.length >= 3) return json({ nicknames: parsed.slice(0, 5), source: "ai" });

  const free = FALLBACK[gender].filter((s) => !used.has(s.toLowerCase()));
  const pool = free.length >= 3 ? free : FALLBACK[gender];
  const pick = [...pool].sort(() => Math.random() - 0.5).slice(0, 3);
  return json({ nicknames: pick, source: "template" });
}));
