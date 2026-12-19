// POST /functions/v1/ai-thanks { "amount": 1000, "fundraiser_id"?: uuid, "lang": "ru" | "ky" }
// → { "text": "...", "source": "ai" | "template" }
// Тёплая благодарность после оплаты (показывается на экране с конфетти).
import { fail, handler, json, readJson } from "../_shared/http.ts";
import { adminClient, currentUserId } from "../_shared/db.ts";
import { shortText } from "../_shared/ai.ts";

const TEMPLATES = {
  ru: [
    "Рахмат! Ваши {amount} сом помогут: {title}. Вы делаете добро реальным.",
    "Спасибо! {amount} сом — это шаг к цели «{title}». Вместе мы сильнее.",
    "Рахмат за доброе сердце! Ваша помощь {amount} сом уже в деле: {title}.",
  ],
  ky: [
    "Рахмат! Сиздин {amount} сом жардамыңыз «{title}» үчүн чоң колдоо.",
    "Чоң рахмат! {amount} сом — «{title}» максатына дагы бир кадам.",
    "Ак жүрөгүңүзгө рахмат! {amount} сом жардамыңыз «{title}» үчүн иште.",
  ],
};

Deno.serve(handler(async (req) => {
  const me = await currentUserId(req);
  if (!me) return fail("auth_required", "Войдите", 401);
  const b = await readJson<{ amount?: number; fundraiser_id?: string; lang?: "ru" | "ky" }>(req);
  const amount = Math.max(0, Math.round(Number(b?.amount ?? 0)));
  const lang = b?.lang === "ky" ? "ky" : "ru";

  const db = adminClient();
  let title = lang === "ky" ? "фонд «Беш Ташта»" : "фонд «Беш Ташта»";
  let story = "";
  if (b?.fundraiser_id) {
    const { data: f } = await db.from("fundraisers").select("title, title_ky, story").eq("id", b.fundraiser_id).single();
    if (f) { title = (lang === "ky" ? f.title_ky : null) ?? f.title; story = f.story.slice(0, 400); }
  }
  const { data: p } = await db.from("profiles").select("name, nickname, show_name").eq("id", me).single();
  const name = p?.show_name ? p.name : p?.nickname ?? "";

  const system = lang === "ky"
    ? "Сен «Беш Ташта» кайрымдуулук фондунун атынан жылуу, кыска ыраазычылык жазасың. Кыргыз тилинде, 1–2 сүйлөм, 220 белгиден ашпасын. Эмодзи, хэштег, тырмакча жана суммадан башка сандарды колдонбо. Ыраазычылыктын текстин гана жаз."
    : "Ты пишешь от имени благотворительного фонда «Беш Ташта» тёплую короткую благодарность. По-русски, 1–2 предложения, не больше 220 символов. Без эмодзи, хэштегов и пафоса, без выдуманных фактов. Можно одно кыргызское слово («Рахмат»). Выведи только текст благодарности.";
  const prompt = `Имя: ${name || "не указано"}\nСумма: ${amount} сом\nКому помогли: ${title}\nИстория: ${story || "—"}`;

  const ai = await shortText(system, prompt);
  if (ai && ai.length <= 400) return json({ text: ai, source: "ai" });

  const list = TEMPLATES[lang];
  const text = list[Math.floor(Math.random() * list.length)]
    .replace("{amount}", amount.toLocaleString("ru-RU")).replace("{title}", title);
  return json({ text, source: "template" });
}));
