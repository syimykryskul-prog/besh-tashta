// Supabase Auth «Send SMS Hook»: Auth генерирует код, эта функция
// отправляет его через SMS-шлюз Кыргызстана.
// Включить: Dashboard → Authentication → Hooks → Send SMS → HTTPS →
//   https://<project>.supabase.co/functions/v1/send-sms
// Секрет хука (v1,whsec_...) положить в SEND_SMS_HOOK_SECRET.
//
// SMS_PROVIDER:
//   log    — не отправлять, а писать код в логи (разработка);
//   nikita — SMSPRO (smspro.nikita.kg): SMS_LOGIN, SMS_PASSWORD, SMS_SENDER.
//            Формат XML-запроса сверить с документацией провайдера.
import { Webhook } from "npm:standardwebhooks@1.0.0";

type HookPayload = { user: { id: string; phone: string; user_metadata?: { lang?: string } }; sms: { otp: string } };

const provider = Deno.env.get("SMS_PROVIDER") ?? "log";

function escapeXml(s: string): string {
  return s.replace(/[<>&'"]/g, (c) => ({ "<": "&lt;", ">": "&gt;", "&": "&amp;", "'": "&apos;", '"': "&quot;" }[c]!));
}

async function sendNikita(phone: string, text: string): Promise<void> {
  const id = crypto.randomUUID().replace(/-/g, "").slice(0, 12);
  const xml = `<?xml version="1.0" encoding="UTF-8"?>
<message>
  <login>${escapeXml(Deno.env.get("SMS_LOGIN")!)}</login>
  <pwd>${escapeXml(Deno.env.get("SMS_PASSWORD")!)}</pwd>
  <id>${id}</id>
  <sender>${escapeXml(Deno.env.get("SMS_SENDER") ?? "BeshTashta")}</sender>
  <text>${escapeXml(text)}</text>
  <phones><phone>${phone}</phone></phones>
</message>`;
  const res = await fetch("https://smspro.nikita.kg/api/message", {
    method: "POST",
    headers: { "Content-Type": "application/xml; charset=utf-8" },
    body: xml,
  });
  const out = await res.text();
  // Ответ провайдера: <status>0</status> — принято (сверить коды с документацией).
  if (!res.ok || !/<status>0<\/status>/.test(out)) throw new Error(`SMS provider: ${res.status} ${out}`);
}

function hookError(message: string, status = 500): Response {
  // Формат ошибки, который понимает Supabase Auth.
  return new Response(JSON.stringify({ error: { http_code: status, message } }), {
    status, headers: { "Content-Type": "application/json" },
  });
}

Deno.serve(async (req) => {
  const payload = await req.text();
  const secret = (Deno.env.get("SEND_SMS_HOOK_SECRET") ?? "").replace("v1,whsec_", "");
  let data: HookPayload;
  try {
    data = new Webhook(secret).verify(payload, Object.fromEntries(req.headers)) as HookPayload;
  } catch {
    return hookError("Invalid signature", 401);
  }

  const phone = data.user.phone.replace(/\D/g, "");
  const ky = data.user.user_metadata?.lang === "ky";
  const text = ky
    ? `Беш Ташта: кирүү коду ${data.sms.otp}. Эч кимге айтпаңыз.`
    : `Беш Ташта: код для входа ${data.sms.otp}. Никому не сообщайте.`;

  try {
    if (provider === "nikita") await sendNikita(phone, text);
    else console.log(`[sms:dev] ${phone}: ${text}`);
  } catch (e) {
    console.error(e);
    return hookError("SMS не отправлено, попробуйте позже");
  }
  return new Response("{}", { headers: { "Content-Type": "application/json" } });
});
