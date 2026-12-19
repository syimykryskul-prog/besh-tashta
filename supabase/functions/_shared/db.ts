// Клиенты Supabase: от имени пользователя (RLS работает) и сервисный.
import { createClient, type SupabaseClient } from "npm:@supabase/supabase-js@2";

const URL = Deno.env.get("SUPABASE_URL")!;
const ANON = Deno.env.get("SUPABASE_ANON_KEY")!;
const SERVICE = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;

/** Клиент от имени вызвавшего пользователя: те же права, что у приложения. */
export function userClient(req: Request): SupabaseClient {
  return createClient(URL, ANON, {
    global: { headers: { Authorization: req.headers.get("Authorization") ?? "" } },
    auth: { persistSession: false },
  });
}

/** Сервисный клиент: обходит RLS. Только для доверенных действий сервера. */
export function adminClient(): SupabaseClient {
  return createClient(URL, SERVICE, { auth: { persistSession: false } });
}

/** id вошедшего пользователя или null. */
export async function currentUserId(req: Request): Promise<string | null> {
  const { data } = await userClient(req).auth.getUser();
  return data.user?.id ?? null;
}
