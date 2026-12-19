// POST /functions/v1/push-dispatch { "notification_id": uuid }
// Вызывается триггером БД (pg_net) на каждое новое уведомление.
// Защита: заголовок x-push-secret = PUSH_DISPATCH_SECRET.
//   Личное уведомление → на все устройства пользователя, на его языке.
//   Рассылка (user_id = null) → в темы FCM "all_ru" и "all_ky"
//   (приложение подписывается на тему своего языка).
import { fail, handler, json, readJson, safeEqual } from "../_shared/http.ts";
import { adminClient } from "../_shared/db.ts";
import { sendPush } from "../_shared/fcm.ts";

Deno.serve(handler(async (req) => {
  const secret = Deno.env.get("PUSH_DISPATCH_SECRET") ?? "";
  if (!secret || !safeEqual(req.headers.get("x-push-secret") ?? "", secret)) {
    return fail("forbidden", "Неверный секрет", 403);
  }
  const b = await readJson<{ notification_id?: string }>(req);
  if (!b?.notification_id) return fail("invalid", "Нет notification_id");

  const db = adminClient();
  const { data: n } = await db.from("notifications").select("*").eq("id", b.notification_id).single();
  if (!n) return fail("not_found", "Уведомление не найдено", 404);
  if (n.pushed_at) return json({ ok: true, skipped: "already_pushed" });

  const data: Record<string, string> = { notification_id: n.id, kind: n.kind };
  for (const [k, v] of Object.entries(n.data ?? {})) data[k] = String(v);
  const text = (lang: string) => ({
    title: lang === "ky" ? n.title_ky ?? n.title : n.title,
    body: lang === "ky" ? n.body_ky ?? n.body : n.body,
  });

  let sent = 0;
  if (n.user_id) {
    const [{ data: p }, { data: tokens }] = await Promise.all([
      db.from("profiles").select("lang").eq("id", n.user_id).single(),
      db.from("push_tokens").select("token").eq("user_id", n.user_id),
    ]);
    const t = text(p?.lang ?? "ru");
    for (const { token } of tokens ?? []) {
      const r = await sendPush({ token }, t.title, t.body, data);
      if (r === "invalid_token") await db.from("push_tokens").delete().eq("token", token);
      if (r === "ok") sent++;
    }
  } else {
    for (const lang of ["ru", "ky"]) {
      const t = text(lang);
      if ((await sendPush({ topic: `all_${lang}` }, t.title, t.body, data)) === "ok") sent++;
    }
  }

  await db.from("notifications").update({ pushed_at: new Date().toISOString() }).eq("id", n.id);
  return json({ ok: true, sent });
}));
