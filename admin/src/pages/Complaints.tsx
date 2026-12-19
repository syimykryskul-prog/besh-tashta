import { Link } from "react-router-dom";
import { sb } from "../lib/supabase";
import { must, rpc, useAction, useData } from "../lib/api";
import { useAuth } from "../lib/auth";
import { dt, som } from "../lib/format";
import type { Fundraiser } from "../lib/types";
import { Button, Card, Empty, Header, Loading, Pill, useForm } from "../components/ui";
import { ComplaintsOf } from "./FundraiserEdit";

/** Сборы с жалобами: больше порога — проверка, больше второго — удалён автоматически. */
export function Complaints() {
  const { canEdit } = useAuth();
  const form = useForm();
  const s = useData(["settings"], async () => must(await sb.from("settings").select("key, value")) as { key: string; value: unknown }[]);
  const review = Number(s.data?.find((x) => x.key === "complaints_review_threshold")?.value ?? 100);
  const remove = Number(s.data?.find((x) => x.key === "complaints_remove_threshold")?.value ?? 1000);
  const q = useData(["complaint-funds"], async () => must(await sb.from("fundraisers").select("*").gt("complaints_count", 0)
    .order("under_review", { ascending: false }).order("complaints_count", { ascending: false }).limit(100)) as Fundraiser[]);
  const clear = useAction((id: string) => rpc("clear_complaints", { p_id: id, p_note: "" }), "Проверено: всё в порядке, жалобы сброшены");
  const del = useAction((a: { id: string; note: string }) => rpc("admin_remove_fundraiser", { p_id: a.id, p_note: a.note }), "Сбор удалён, деньги в общем фонде");

  return (
    <>
      {form.node}
      <Header title="Жалобы" sub={`Одна жалоба от человека на сбор. Больше ${review} — сбор на проверке, больше ${remove} — удаляется сам, деньги идут в фонд.`} />
      {q.isLoading ? <Loading /> : !q.data?.length ? <Empty>Жалоб нет</Empty> : q.data.map((f) => (
        <Card key={f.id} className={f.under_review ? "alert" : ""}
          title={<><Link to={`/fundraisers/${f.id}`}>{f.title}</Link> <Pill tone={f.status === "removed" ? "mute" : f.under_review ? "bad" : "warn"}>
            {f.status === "removed" ? `удалён ${dt(f.removed_at)}` : `${f.complaints_count} жалоб`}</Pill></>}
          actions={canEdit && f.status !== "removed" && <>
            <Button small tone="ok" onClick={() => clear.mutate(f.id)}>Всё в порядке</Button>
            <Button small tone="bad" onClick={() => form.open({
              title: `Удалить «${f.title}»`, submit: "Удалить", tone: "bad",
              fields: [{ name: "note", label: "Причина", type: "textarea", required: true, hint: `В общий фонд перейдёт ${som(Math.max(f.collected - f.paid_out, 0))}.` }],
              onSubmit: (v) => del.mutateAsync({ id: f.id, note: String(v.note) }),
            })}>Удалить сбор</Button>
          </>}>
          <ComplaintsOf f={f} />
        </Card>
      ))}
    </>
  );
}
