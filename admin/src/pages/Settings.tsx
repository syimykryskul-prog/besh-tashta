import { sb } from "../lib/supabase";
import { must, rpc, useAction, useData } from "../lib/api";
import { useAuth } from "../lib/auth";
import { dt } from "../lib/format";
import type { Setting } from "../lib/types";
import { Button, Card, Header, Loading, useForm } from "../components/ui";

/** Пороги и правила. Менять может только владелец; каждое изменение — в журнале. */
export function Settings() {
  const { isOwner } = useAuth();
  const form = useForm();
  const q = useData(["settings-full"], async () => must(await sb.from("settings").select("*").order("key")) as Setting[]);
  const save = useAction((a: { key: string; value: unknown }) => rpc("update_setting", { p_key: a.key, p_value: a.value }), "Настройка сохранена");
  if (q.isLoading) return <Loading />;
  return (
    <>
      {form.node}
      <Header title="Настройки" sub={isOwner ? "Правила фонда. Изменения сразу действуют в приложении." : "Менять может только владелец."} />
      <Card>
        <table><tbody>{q.data?.map((s) => {
          const isObj = typeof s.value === "object" && s.value !== null;
          return (
            <tr key={s.key}>
              <td><b>{s.description}</b><br /><small className="mute">{s.key} · изменено {dt(s.updated_at)}</small></td>
              <td className="n"><code>{isObj ? Object.entries(s.value as Record<string, number>).map(([k, v]) => `${k}: ${v}`).join(", ") : String(s.value)}</code></td>
              <td className="n">{isOwner && <Button small onClick={() => form.open({
                title: s.description,
                fields: isObj
                  ? Object.keys(s.value as object).map((k) => ({ name: k, label: k, type: "number" as const, required: true, min: 0 }))
                  : [{ name: "v", label: "Значение", type: typeof s.value === "number" ? "number" : "text", required: true }],
                initial: isObj ? (s.value as Record<string, unknown>) : { v: s.value },
                onSubmit: (v) => save.mutateAsync({
                  key: s.key,
                  value: isObj ? Object.fromEntries(Object.entries(v).map(([k, x]) => [k, Number(x)])) : typeof s.value === "number" ? Number(v.v) : String(v.v),
                }),
              })}>Изменить</Button>}</td>
            </tr>
          );
        })}</tbody></table>
      </Card>
    </>
  );
}
