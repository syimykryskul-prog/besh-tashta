// POST /functions/v1/elqr-webhook — уведомление Элдик Банка об оплате.
// Вызывается банком (без JWT: в config.toml verify_jwt = false), подлинность
// проверяется подписью. Повторные уведомления безопасны: payment_succeeded
// идемпотентна. Банку всегда отвечаем 200, кроме неверной подписи — иначе
// он будет слать повторно бесконечно.
import { fail, handler, json } from "../_shared/http.ts";
import { adminClient } from "../_shared/db.ts";
import { parseWebhook } from "../_shared/elqr.ts";

Deno.serve(handler(async (req) => {
  const ev = await parseWebhook(req);
  if (!ev) return fail("bad_signature", "Неверная подпись", 401);

  const db = adminClient();
  if (ev.status === "paid") {
    const { data, error } = await db.rpc("payment_succeeded", {
      p_payment: ev.paymentId,
      p_provider_id: ev.providerPaymentId,
      p_amount: ev.amount,
      p_raw: ev.raw,
    });
    if (error) {
      // Сумма не совпала или платёж не найден — разбирает бухгалтер.
      console.error("payment_succeeded:", error.message, ev);
      return json({ ok: false, error: error.message });
    }
    return json({ ok: true, donation_id: data });
  }

  await db.rpc("payment_failed", { p_payment: ev.paymentId, p_status: ev.status, p_raw: ev.raw });
  return json({ ok: true });
}));
