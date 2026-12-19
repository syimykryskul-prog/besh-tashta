import { useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import { sb } from "../lib/supabase";
import { must, useAction, useData } from "../lib/api";
import { useAuth } from "../lib/auth";
import { fundStatusLabel, L, num, som } from "../lib/format";
import { publicUrl } from "../lib/storage";
import type { Fundraiser } from "../lib/types";
import { Button, Empty, Header, Loading, Pill, Progress, Tabs, toNum, toStr, useForm, type Field } from "../components/ui";

type Filter = "active" | "closed" | "review" | "removed" | "all";
type Sort = "new" | "urgent" | "almost";

export const fundFields: Field[] = [
  { name: "title", label: "Название (рус.)", required: true, half: true, placeholder: "Айбек, 7 лет" },
  { name: "title_ky", label: "Название (кырг.)", half: true },
  { name: "city", label: "Город", required: true, half: true },
  { name: "category", label: "Категория", type: "select", required: true, half: true,
    options: Object.entries(L.category).map(([value, label]) => ({ value, label })) },
  { name: "goal", label: "Цель, сом", type: "number", required: true, min: 1000, half: true },
  { name: "urgent", label: "Срочный", type: "checkbox", half: true },
  { name: "story", label: "История (рус.)", type: "textarea", required: true },
  { name: "story_ky", label: "История (кырг.)", type: "textarea" },
  { name: "lat", label: "Широта (для карты)", type: "number", half: true },
  { name: "lng", label: "Долгота", type: "number", half: true },
];

export const fundPayload = (v: Record<string, unknown>) => ({
  title: String(v.title).trim(), title_ky: toStr(v.title_ky), city: String(v.city).trim(), category: v.category,
  goal: toNum(v.goal), urgent: Boolean(v.urgent), story: String(v.story ?? "").trim(), story_ky: toStr(v.story_ky),
  lat: toNum(v.lat), lng: toNum(v.lng),
});

export function Fundraisers() {
  const { canEdit } = useAuth();
  const nav = useNavigate();
  const form = useForm();
  const [filter, setFilter] = useState<Filter>("active");
  const [sort, setSort] = useState<Sort>("new");
  const [q, setQ] = useState("");

  const list = useData(["fundraisers", filter, sort], async () => {
    let r = sb.from("fundraisers").select("*");
    if (filter === "active") r = r.eq("status", "active");
    if (filter === "closed") r = r.eq("status", "closed");
    if (filter === "removed") r = r.eq("status", "removed");
    if (filter === "review") r = r.eq("under_review", true).neq("status", "removed");
    r = sort === "urgent" ? r.order("urgent", { ascending: false }).order("created_at", { ascending: false })
      : sort === "almost" ? r.order("progress", { ascending: false })
      : r.order("created_at", { ascending: false });
    return must(await r.limit(300)) as Fundraiser[];
  });

  const create = useAction(async (v: Record<string, unknown>) => {
    const { data, error } = await sb.from("fundraisers").insert(fundPayload(v)).select("id").single();
    if (error) throw error;
    nav(`/fundraisers/${data.id}`);
  }, "Сбор опубликован — всем ушло уведомление");

  const rows = (list.data ?? []).filter((f) => !q || `${f.title} ${f.city}`.toLowerCase().includes(q.toLowerCase()));

  return (
    <>
      {form.node}
      <Header title="Сборы" sub="Открытие, правка, отчёты и закрытие сборов"
        actions={canEdit && <Button tone="primary" onClick={() => form.open({
          title: "Новый сбор", submit: "Опубликовать", fields: fundFields, wide: true, onSubmit: (v) => create.mutateAsync(v),
        })}>+ Открыть сбор</Button>} />
      <div className="toolbar">
        <Tabs<Filter> value={filter} onChange={setFilter} items={[
          { value: "active", label: "Активные" }, { value: "closed", label: "Закрытые" },
          { value: "review", label: "На проверке" }, { value: "removed", label: "Удалённые" }, { value: "all", label: "Все" },
        ]} />
        <select value={sort} onChange={(e) => setSort(e.target.value as Sort)} aria-label="Сортировка">
          <option value="new">Новые</option><option value="urgent">Срочные</option><option value="almost">Почти собраны</option>
        </select>
        <input type="search" placeholder="Поиск по названию или городу" value={q} onChange={(e) => setQ(e.target.value)} />
      </div>
      {list.isLoading ? <Loading /> : !rows.length ? <Empty>Сборов нет</Empty> : (
        <div className="grid2">
          {rows.map((f) => (
            <Link to={`/fundraisers/${f.id}`} className="card fund" key={f.id}>
              {f.cover_path && <img src={publicUrl(f.cover_path)!} alt="" />}
              <div className="row between">
                <div><h3>{f.title}</h3><small className="mute">{f.city} · {L.category[f.category]} · {f.donors_count} помощей</small></div>
                <div className="row">
                  {f.urgent && <Pill tone="warn">Срочно</Pill>}
                  <Pill tone={f.status === "removed" || f.under_review ? "bad" : f.status === "active" ? "info" : "ok"}>{fundStatusLabel(f)}</Pill>
                </div>
              </div>
              <Progress value={f.collected} goal={f.goal} />
              <div className="row between"><b>{som(f.collected)}</b><span className="mute">из {num(f.goal)} · выплачено {num(f.paid_out)}</span></div>
              {f.complaints_count > 0 && <small className={f.under_review ? "bad" : "mute"}>Жалоб: {f.complaints_count}</small>}
            </Link>
          ))}
        </div>
      )}
    </>
  );
}
