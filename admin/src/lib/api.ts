import { useMutation, useQuery, useQueryClient, type QueryKey } from "@tanstack/react-query";
import { sb } from "./supabase";
import { useToast } from "../components/ui";

/** Ошибка сервера «code: текст» → понятный текст. */
export function errorText(e: unknown): string {
  const msg = (e as { message?: string })?.message ?? String(e);
  const m = msg.match(/^[a-z_]+:\s*(.*)$/s);
  if (m) return m[1];
  if (msg.includes("row-level security") || msg.includes("permission denied")) return "Недостаточно прав";
  if (msg.includes("duplicate key")) return "Такая запись уже есть";
  return msg;
}

/** Бросить ошибку Supabase как исключение. */
export function must<T>(r: { data: T; error: unknown }): T {
  if (r.error) throw r.error;
  return r.data;
}

export async function rpc<T = unknown>(fn: string, args?: Record<string, unknown>): Promise<T> {
  return must(await sb.rpc(fn, args)) as T;
}

/** Запрос с ключом кэша. */
export function useData<T>(key: QueryKey, fn: () => Promise<T>, enabled = true) {
  return useQuery({ queryKey: key, queryFn: fn, enabled });
}

/** Действие: выполнить, показать «готово» или ошибку, обновить данные. */
export function useAction<A = void, R = unknown>(fn: (a: A) => Promise<R>, okText?: string) {
  const qc = useQueryClient();
  const toast = useToast();
  return useMutation({
    mutationFn: fn,
    onSuccess: () => {
      if (okText) toast(okText);
      qc.invalidateQueries();
    },
    onError: (e) => toast(errorText(e), "bad"),
  });
}
