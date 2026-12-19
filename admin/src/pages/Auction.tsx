import { useState } from "react";
import { sb } from "../lib/supabase";
import { must, rpc, useAction, useData } from "../lib/api";
import { useAuth } from "../lib/auth";
import { dt, fromLocalInput, L, phone, som, toLocalInput } from "../lib/format";
import { publicUrl, uploadFiles } from "../lib/storage";
import type { Fundraiser, Lot } from "../lib/types";
import { Button, Card, Empty, Header, Loading, Pill, Tabs, toNum, toStr, useForm, type Field } from "../components/ui";

/** Аукцион добра: лоты выставляет только фонд, ставят все вошедшие, победитель платит через ELQR. */
export function Auction() {
  const { canEdit } = useAuth();
  const form = useForm();
  const [tab, setTab] = useState<"active" | "done">("active");
  const funds = useData(["fund-active"], async () => must(await sb.from("fundraisers").select("id, title").eq("status", "active")) as Pick<Fundraiser, "id" | "title">[]);
  const q = useData(["lots", tab], async () => {
    const r = sb.from("auction_lots").select("*").order("ends_at", { ascending: tab === "active" });
    return must(await (tab === "active" ? r.eq("status", "active") : r.neq("status", "active")).limit(100)) as Lot[];
  });

  const fields: Field[] = [
    { name: "title", label: "Лот (рус.)", required: true, half: true }, { name: "title_ky", label: "Лот (кырг.)", half: true },
    { name: "owner_name", label: "Чья вещь", required: true, half: true }, { name: "owner_name_ky", label: "Чья вещь (кырг.)", half: true },
    { name: "story", label: "История вещи", type: "textarea" }, { name: "story_ky", label: "История (кырг.)", type: "textarea" },
    { name: "start_price", label: "Стартовая цена, сом", type: "number", required: true, min: 1, half: true },
    { name: "step", label: "Шаг ставки, сом", type: "number", required: true, min: 1, half: true },
    { name: "starts_at", label: "Начало", type: "datetime", half: true }, { name: "ends_at", label: "Окончание", type: "datetime", required: true, half: true },
    { name: "fundraiser_id", label: "Деньги пойдут в сбор", type: "select", options: (funds.data ?? []).map((f) => ({ value: f.id, label: f.title })), hint: "Пусто — в общий фонд" },
    { name: "files", label: "Фото лота (первое — обложка)", type: "files", accept: "image/*" },
  ];
  const payload = (v: Record<string, unknown>) => ({
    title: String(v.title), title_ky: toStr(v.title_ky), owner_name: String(v.owner_name), owner_name_ky: toStr(v.owner_name_ky),
    story: String(v.story ?? ""), story_ky: toStr(v.story_ky), start_price: toNum(v.start_price), step: toNum(v.step),
    starts_at: fromLocalInput(String(v.starts_at)) ?? new Date().toISOString(), ends_at: fromLocalInput(String(v.ends_at)),
    fundraiser_id: v.fundraiser_id || null,
  });
  async function photos(id: string, v: Record<string, unknown>) {
    const files = (v.files as File[]) ?? [];
    if (!files.length) return;
    const paths = await uploadFiles(files, "public", `lots/${id}`, { lot_id: id });
    must(await sb.from("auction_lots").update({ cover_path: paths[0] }).eq("id", id));
  }
  const create = useAction(async (v: Record<string, unknown>) => {
    const { data, error } = await sb.from("auction_lots").insert(payload(v)).select("id").single();
    if (error) throw error;
    await photos(data.id, v);
  }, "Лот выставлен");
  const edit = useAction(async (a: { id: string; v: Record<string, unknown> }) => {
    must(await sb.from("auction_lots").update(payload(a.v)).eq("id", a.id));
    await photos(a.id, a.v);
  }, "Сохранено");
  const finish = useAction((id: string) => rpc("finish_lot", { p_id: id }), "Торги завершены, победителю ушло уведомление");
  const cancel = useAction((a: { id: string; note: string }) => rpc("cancel_lot", { p_id: a.id, p_note: a.note }), "Лот отменён");

  return (
    <>
      {form.node}
      <Header title="Аукцион добра" sub="Все деньги от продажи идут на благотворительность"
        actions={canEdit && <Button tone="primary" onClick={() => form.open({ title: "Новый лот", fields, wide: true, submit: "Выставить", onSubmit: (v) => create.mutateAsync(v) })}>+ Лот</Button>} />
      <Tabs value={tab} onChange={setTab} items={[{ value: "active", label: "Идут торги" }, { value: "done", label: "Завершённые" }]} />
      {q.isLoading ? <Loading /> : !q.data?.length ? <Empty>Лотов нет</Empty> : (
        <div className="grid2">{q.data.map((l) => (
          <Card key={l.id} title={l.title} actions={<Pill tone={l.status === "paid" ? "ok" : l.status === "active" ? "info" : l.status === "ended" ? "warn" : "bad"}>{L.lot[l.status]}</Pill>}>
            {l.cover_path && <img className="cover" src={publicUrl(l.cover_path)!} alt="" />}
            <p className="mute">{l.owner_name}</p>
            <p>Сейчас: <b>{som(l.current_price ?? l.start_price)}</b> · ставок {l.bids_count} · шаг {som(l.step)}</p>
            <p className="mute">{l.status === "active" ? `до ${dt(l.ends_at)}` : `завершён ${dt(l.ended_at ?? l.ends_at)}`}
              {l.pay_deadline && l.status === "ended" && ` · оплатить до ${dt(l.pay_deadline)}`}{l.paid_at && ` · оплачен ${dt(l.paid_at)}`}</p>
            <Bids lot={l.id} />
            {canEdit && (
              <div className="row">
                {l.status === "active" && <Button small onClick={() => form.open({ title: "Изменить лот", fields, wide: true,
                  initial: { ...l, starts_at: toLocalInput(l.starts_at), ends_at: toLocalInput(l.ends_at), fundraiser_id: l.fundraiser_id ?? "" },
                  onSubmit: (v) => edit.mutateAsync({ id: l.id, v }) })}>Изменить</Button>}
                {l.status === "active" && <Button small onClick={() => confirm("Завершить торги сейчас? Победит текущий лидер.") && finish.mutate(l.id)}>Завершить сейчас</Button>}
                {l.status !== "paid" && l.status !== "cancelled" && <Button small tone="bad" onClick={() => form.open({
                  title: "Отменить лот", submit: "Отменить", tone: "bad", fields: [{ name: "note", label: "Причина (увидит лидер)", required: true }],
                  onSubmit: (v) => cancel.mutateAsync({ id: l.id, note: String(v.note) }),
                })}>Отменить</Button>}
              </div>
            )}
          </Card>
        ))}</div>
      )}
    </>
  );
}

function Bids({ lot }: { lot: string }) {
  const q = useData(["bids", lot], async () => must(await sb.from("bids").select("id, amount, created_at, profiles!bids_user_id_fkey(name, phone)")
    .eq("lot_id", lot).order("amount", { ascending: false }).limit(5)) as unknown as { id: string; amount: number; created_at: string; profiles: { name: string; phone: string } | null }[]);
  if (!q.data?.length) return <small className="mute">Ставок пока нет</small>;
  return <table className="mini"><tbody>{q.data.map((b, i) => (
    <tr key={b.id}><td>{i === 0 ? "🏆" : ""} {b.profiles?.name} <small className="mute">{phone(b.profiles?.phone)}</small></td><td className="n">{som(b.amount)}</td><td className="mute">{dt(b.created_at)}</td></tr>
  ))}</tbody></table>;
}
