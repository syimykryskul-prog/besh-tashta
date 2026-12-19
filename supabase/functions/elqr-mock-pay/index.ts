// POST /functions/v1/elqr-mock-pay { "payment_id": uuid }
// Только для разработки и демо (ELQR_MODE=mock): «оплатить» свой QR без
// банка. В боевом режиме функция отключена.
import { fail, fromDbError, handler, json, readJson } from "../_shared/http.ts";
import { adminClient, currentUserId } from "../_shared/db.ts";
import { mode } from "../_shared/elqr.ts";

Deno.serve(handler(async (req) => {
  if (mode !== "mock") return fail("forbidden", "Доступно только в тестовом режиме", 403);
  const me = await currentUserId(req);
  if (!me) return fail("auth_required", "Войдите", 401);
  const b = await readJson<{ payment_id?: string }>(req);
  if (!b?.payment_id) return fail("invalid", "Укажите payment_id");

  const db = adminClient();
  const { data: pay } = await db.from("payments").select("id, user_id, amount, provider_payment_id")
    .eq("id", b.payment_id).single();
  if (!pay || pay.user_id !== me) return fail("not_found", "Платёж не найден", 404);

  const { data, error } = await db.rpc("payment_succeeded", {
    p_payment: pay.id, p_provider_id: pay.provider_payment_id, p_amount: pay.amount, p_raw: { mock: true },
  });
  if (error) return fromDbError(error);
  return json({ ok: true, donation_id: data });
}));
