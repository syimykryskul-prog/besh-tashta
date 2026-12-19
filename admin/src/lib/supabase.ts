import { createClient } from "@supabase/supabase-js";

const url = import.meta.env.VITE_SUPABASE_URL as string;
const key = import.meta.env.VITE_SUPABASE_ANON_KEY as string;
if (!url || !key) console.error("Задайте VITE_SUPABASE_URL и VITE_SUPABASE_ANON_KEY в admin/.env");

export const sb = createClient(url, key, { auth: { persistSession: true, autoRefreshToken: true } });
