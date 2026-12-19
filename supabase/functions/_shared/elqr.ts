// Адаптер оплаты ELQR (Элдик Банк).
//
// ВАЖНО: точный формат API Элдик Банка (адреса, поля, подпись) нужно взять
// из договора/документации банка при подключении мерчанта. Здесь — один
// адаптер с понятными точками подстановки, чтобы остальной код не менялся:
//   createQr()      — создать динамический QR на сумму платежа;
//   parseWebhook()  — проверить подпись уведомления банка и достать поля.
//
// Режимы (ELQR_MODE):
//   mock  — без банка: QR-заглушка, оплата подтверждается функцией elqr-mock-pay;
//   eldik — настоящий банк (ELQR_API_URL, ELQR_MERCHANT_ID, ELQR_API_KEY, ELQR_WEBHOOK_SECRET).
import { hmacSha256Hex, safeEqual } from "./http.ts";

export type PaymentRow = {
  id: string;
  amount: number;
  purpose: "donation" | "auction" | "monthly";
  expires_at: string;
};

export type QrResult = { providerPaymentId: string; qrPayload: string; payUrl: string | null; raw: unknown };

export type WebhookEvent = {
  paymentId: string;          // наш payments.id (передаём банку как order_id)
  providerPaymentId: string;
  amount: number;             // сом
  status: "paid" | "failed" | "expired" | "cancelled";
  raw: unknown;
};

export const mode = (Deno.env.get("ELQR_MODE") ?? "mock") as "mock" | "eldik";

function env(name: string): string {
  const v = Deno.env.get(name);
  if (!v) throw new Error(`Не задана переменная окружения ${name}`);
  return v;
}

export async function createQr(p: PaymentRow, description: string): Promise<QrResult> {
  if (mode === "mock") {
    return {
      providerPaymentId: `mock-${p.id}`,
      qrPayload: `ELQR-MOCK|${p.id}|${p.amount}`,
      payUrl: null,
      raw: { mock: true },
    };
  }

  // Элдик Банк: создание динамического QR. Поля сверить с документацией банка.
  const body = {
    merchant_id: env("ELQR_MERCHANT_ID"),
    order_id: p.id,
    amount: p.amount * 100,                   // в тыйынах (уточнить у банка)
    currency: "KGS",
    description,
    expires_at: p.expires_at,
    callback_url: env("ELQR_CALLBACK_URL"),  // https://<project>.supabase.co/functions/v1/elqr-webhook
  };
  const res = await fetch(`${env("ELQR_API_URL")}/qr/create`, {
    method: "POST",
    headers: { "Content-Type": "application/json", Authorization: `Bearer ${env("ELQR_API_KEY")}` },
    body: JSON.stringify(body),
  });
  const raw = await res.json().catch(() => ({}));
  if (!res.ok) throw new Error(`ELQR create failed: ${res.status} ${JSON.stringify(raw)}`);
  return {
    providerPaymentId: String(raw.payment_id ?? raw.id),
    qrPayload: String(raw.qr ?? raw.qr_payload),
    payUrl: raw.pay_url ?? raw.deeplink ?? null,
    raw,
  };
}

/** Проверить подпись и разобрать уведомление банка. null — подпись неверна. */
export async function parseWebhook(req: Request): Promise<WebhookEvent | null> {
  const text = await req.text();
  // Подпись: HMAC-SHA256(тело, ELQR_WEBHOOK_SECRET) в заголовке X-Signature (сверить с банком).
  const expected = await hmacSha256Hex(env("ELQR_WEBHOOK_SECRET"), text);
  const got = (req.headers.get("x-signature") ?? "").toLowerCase();
  if (!safeEqual(expected, got)) return null;

  const raw = JSON.parse(text);
  const s = String(raw.status ?? "").toLowerCase();
  return {
    paymentId: String(raw.order_id),
    providerPaymentId: String(raw.payment_id ?? raw.id ?? ""),
    amount: Math.round(Number(raw.amount) / 100),   // тыйыны → сомы (уточнить у банка)
    status: s === "success" || s === "paid" ? "paid"
      : s === "expired" ? "expired"
      : s === "cancelled" || s === "canceled" ? "cancelled" : "failed",
    raw,
  };
}
