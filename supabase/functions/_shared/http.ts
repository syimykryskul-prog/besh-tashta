// Общие ответы HTTP и CORS для Edge Functions.
export const cors: Record<string, string> = {
  "Access-Control-Allow-Origin": Deno.env.get("ALLOWED_ORIGIN") ?? "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

export function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...cors, "Content-Type": "application/json; charset=utf-8" },
  });
}

/** Ошибка с машинным кодом, как в RPC: { error: "too_low", message: "..." }. */
export function fail(code: string, message: string, status = 400): Response {
  return json({ error: code, message }, status);
}

/** Ошибки Postgres «code: текст» → HTTP-ответ с тем же кодом. */
export function fromDbError(e: { message?: string; code?: string }): Response {
  const msg = e.message ?? "unknown";
  const m = msg.match(/^([a-z_]+):\s*(.*)$/s);
  const code = m?.[1] ?? "server_error";
  const status = code === "auth_required" ? 401
    : code === "forbidden" || code === "blocked" ? 403
    : code === "not_found" ? 404
    : code === "server_error" ? 500 : 400;
  return fail(code, m?.[2] ?? msg, status);
}

export async function readJson<T>(req: Request): Promise<T | null> {
  try {
    return (await req.json()) as T;
  } catch {
    return null;
  }
}

/** Обработчик с CORS preflight и перехватом неожиданных ошибок. */
export function handler(fn: (req: Request) => Promise<Response>) {
  return async (req: Request): Promise<Response> => {
    if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
    if (req.method !== "POST") return fail("method_not_allowed", "Только POST", 405);
    try {
      return await fn(req);
    } catch (e) {
      console.error(e);
      return fail("server_error", "Внутренняя ошибка сервера", 500);
    }
  };
}

/** Сравнение строк за постоянное время (подписи, секреты). */
export function safeEqual(a: string, b: string): boolean {
  if (a.length !== b.length) return false;
  let r = 0;
  for (let i = 0; i < a.length; i++) r |= a.charCodeAt(i) ^ b.charCodeAt(i);
  return r === 0;
}

export async function hmacSha256Hex(secret: string, data: string): Promise<string> {
  const key = await crypto.subtle.importKey(
    "raw", new TextEncoder().encode(secret), { name: "HMAC", hash: "SHA-256" }, false, ["sign"],
  );
  const sig = await crypto.subtle.sign("HMAC", key, new TextEncoder().encode(data));
  return [...new Uint8Array(sig)].map((b) => b.toString(16).padStart(2, "0")).join("");
}
