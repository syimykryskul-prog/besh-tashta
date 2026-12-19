// POST /functions/v1/elqr-create  (Authorization: Bearer <JWT пользователя>)
// { "purpose": "donation" | "monthly" | "auction", "amount"?: 1000,
//   "fundraiser_id"?: uuid, "lot_id"?: uuid, "anonymous"?: false }
// → { payment_id, amount, qr, pay_url, expires_at }
//
// Проверки (сбор активен, сумма в пределах, лот выиграл именно он,
// не заблокирован) делает RPC create_payment от имени пользователя.
// На iOS pay_url открывается во внешнем браузере (правила App Store).
import { fail, fromDbError, handler, json, readJson } from "../_shared/http.ts";
import { adminClient, userClient } from "../_shared/db.ts";
import { createQr, type PaymentRow } from "../_shared/elqr.ts";

type Body = {
  purpose?: "donation" | "monthly" | "auction";
  amount?: number;
  fundraiser_id?: string;
  lot_id?: string;
  anonymous?: boolean;
};

Deno.serve(handler(async (req) => {
  const b = await readJson<Body>(req);
  if (!b?.purpose) return fail("invalid", "Укажите purpose");
  if (b.amount != null && (!Number.isInteger(b.amount) || b.amount <= 0)) {
    return fail("invalid", "Сумма — целое число сом");
  }

  const { data: pay, error } = await userClient(req).rpc("create_payment", {
    p_purpose: b.purpose,
    p_amount: b.amount ?? null,
    p_fundraiser: b.fundraiser_id ?? null,
    p_lot: b.lot_id ?? null,
    p_anonymous: b.anonymous ?? false,
  }).single<PaymentRow & { fundraiser_id: string | null }>();
  if (error) return fromDbError(error);

  const db = adminClient();
  let description = "Пожертвование фонду «Беш Ташта»";
  if (pay.fundraiser_id) {
    const { data: f } = await db.from("fundraisers").select("title").eq("id", pay.fundraiser_id).single();
    if (f) description = `Беш Ташта: ${f.title}`;
  }

  try {
    const qr = await createQr(pay, description);
    await db.from("payments").update({
      provider_payment_id: qr.providerPaymentId,
      qr_payload: qr.qrPayload,
      pay_url: qr.payUrl,
      raw: qr.raw,
    }).eq("id", pay.id);
    return json({
      payment_id: pay.id,
      amount: pay.amount,
      qr: qr.qrPayload,
      pay_url: qr.payUrl,
      expires_at: pay.expires_at,
    });
  } catch (e) {
    console.error(e);
    await db.rpc("payment_failed", { p_payment: pay.id, p_status: "failed", p_raw: { error: String(e) } });
    return fail("bank_unavailable", "Банк не ответил. Попробуйте ещё раз через минуту.", 502);
  }
}));
