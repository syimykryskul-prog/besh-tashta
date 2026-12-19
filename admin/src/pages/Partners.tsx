import { useState } from "react";
import { sb } from "../lib/supabase";
import { must, useAction, useData } from "../lib/api";
import { useAuth } from "../lib/auth";
import { dt } from "../lib/format";
import { publicUrl } from "../lib/storage";
import type { DropPoint, Partner } from "../lib/types";
import { Button, Card, Empty, Header, Pill, Tabs, toNum, toStr, useForm, type Field } from "../components/ui";

const pFields: Field[] = [
  { name: "name", label: "Название", required: true, half: true }, { name: "kind", label: "Вид (кафе, аптека…)", required: true, half: true },
  { name: "offer", label: "Что получает участник", required: true, half: true, placeholder: "Скидка 10% на заказ" }, { name: "offer_ky", label: "То же (кырг.)", half: true },
  { name: "cost", label: "Цена в лепёшках", type: "number", required: true, min: 1, half: true }, { name: "position", label: "Порядок", type: "number", half: true },
  { name: "address", label: "Адрес" }, { name: "active", label: "Показывать в приложении", type: "checkbox" },
  { name: "files", label: "Логотип", type: "files", accept: "image/*" },
];
const dFields: Field[] = [
  { name: "name", label: "Название", required: true, half: true }, { name: "city", label: "Город", required: true, half: true },
  { name: "address", label: "Адрес", required: true }, { name: "hours", label: "Часы работы", placeholder: "Пн–Сб 10:00–18:00" },
  { name: "lat", label: "Широта", type: "number", half: true }, { name: "lng", label: "Долгота", type: "number", half: true },
  { name: "active", label: "Работает", type: "checkbox" },
];

export function Partners() {
  const { canEdit } = useAuth();
  const form = useForm();
  const [tab, setTab] = useState<"partners" | "drops" | "codes">("partners");
  const partners = useData(["partners"], async () => must(await sb.from("partners").select("*").order("position")) as Partner[]);
  const drops = useData(["drops"], async () => must(await sb.from("drop_points").select("*").order("city")) as DropPoint[]);

  const savePartner = useAction(async (a: { id?: string; v: Record<string, unknown> }) => {
    const row = { name: a.v.name, kind: a.v.kind, offer: a.v.offer, offer_ky: toStr(a.v.offer_ky), cost: toNum(a.v.cost), position: toNum(a.v.position) ?? 0, address: String(a.v.address ?? ""), active: Boolean(a.v.active) };
    const r = a.id ? await sb.from("partners").update(row).eq("id", a.id).select("id").single() : await sb.from("partners").insert(row).select("id").single();
    if (r.error) throw r.error;
    const files = (a.v.files as File[]) ?? [];
    if (files.length) {
      const path = `partners/${r.data.id}/${crypto.randomUUID()}.${files[0].name.split(".").pop()}`;
      const up = await sb.storage.from("public").upload(path, files[0], { contentType: files[0].type });
      if (up.error) throw up.error;
      must(await sb.from("partners").update({ logo_path: path }).eq("id", r.data.id));
    }
  }, "Сохранено");
  const saveDrop = useAction(async (a: { id?: string; v: Record<string, unknown> }) => {
    const row = { name: a.v.name, city: a.v.city, address: a.v.address, hours: String(a.v.hours ?? ""), lat: toNum(a.v.lat), lng: toNum(a.v.lng), active: Boolean(a.v.active) };
    must(a.id ? await sb.from("drop_points").update(row).eq("id", a.id) : await sb.from("drop_points").insert(row));
  }, "Сохранено");

  return (
    <>
      {form.node}
      <Header title="Партнёры и пункты приёма" sub="Обмен лепёшек на скидки и адреса, куда привозить вещи"
        actions={canEdit && tab !== "codes" && <Button tone="primary" onClick={() => tab === "partners"
          ? form.open({ title: "Партнёр", fields: pFields, wide: true, initial: { active: true }, onSubmit: (v) => savePartner.mutateAsync({ v }) })
          : form.open({ title: "Пункт приёма", fields: dFields, initial: { active: true }, onSubmit: (v) => saveDrop.mutateAsync({ v }) })}>+ Добавить</Button>} />
      <Tabs value={tab} onChange={setTab} items={[{ value: "partners", label: "Партнёры" }, { value: "drops", label: "Пункты приёма" }, { value: "codes", label: "Проверить код" }]} />
      {tab === "partners" && (!partners.data?.length ? <Empty>Партнёров нет</Empty> : (
        <Card><table><thead><tr><th /><th>Партнёр</th><th>Предложение</th><th className="n">Лепёшек</th><th>Статус</th><th /></tr></thead>
          <tbody>{partners.data.map((p) => (
            <tr key={p.id}><td>{p.logo_path && <img className="logo-s" src={publicUrl(p.logo_path)!} alt="" />}</td>
              <td><b>{p.name}</b><small className="mute"> · {p.kind}</small></td><td>{p.offer}</td><td className="n">{p.cost}</td>
              <td>{p.active ? <Pill tone="ok">показан</Pill> : <Pill tone="mute">скрыт</Pill>}</td>
              <td className="n">{canEdit && <Button small onClick={() => form.open({ title: p.name, fields: pFields, wide: true, initial: { ...p }, onSubmit: (v) => savePartner.mutateAsync({ id: p.id, v }) })}>Изменить</Button>}</td></tr>
          ))}</tbody></table></Card>
      ))}
      {tab === "drops" && (!drops.data?.length ? <Empty>Пунктов нет</Empty> : (
        <Card><table><thead><tr><th>Пункт</th><th>Адрес</th><th>Часы</th><th>Статус</th><th /></tr></thead>
          <tbody>{drops.data.map((x) => (
            <tr key={x.id}><td><b>{x.name}</b><small className="mute"> · {x.city}</small></td><td>{x.address}</td><td>{x.hours}</td>
              <td>{x.active ? <Pill tone="ok">работает</Pill> : <Pill tone="mute">закрыт</Pill>}</td>
              <td className="n">{canEdit && <Button small onClick={() => form.open({ title: x.name, fields: dFields, initial: { ...x }, onSubmit: (v) => saveDrop.mutateAsync({ id: x.id, v }) })}>Изменить</Button>}</td></tr>
          ))}</tbody></table></Card>
      ))}
      {tab === "codes" && <CodeCheck />}
    </>
  );
}

/** Кассир партнёра продиктовал код — проверить и погасить. */
function CodeCheck() {
  const { canEdit } = useAuth();
  const [code, setCode] = useState("");
  const q = useData(["code", code], async () => {
    const r = await sb.from("redemptions").select("*, partners(name, offer), profiles!redemptions_user_id_fkey(name)").eq("code", code.toUpperCase()).maybeSingle();
    if (r.error) throw r.error;
    return r.data as null | { id: string; cost: number; used_at: string | null; created_at: string; partners: { name: string; offer: string }; profiles: { name: string } };
  }, code.length >= 8);
  const use = useAction(async (id: string) => must(await sb.from("redemptions").update({ used_at: new Date().toISOString() }).eq("id", id)), "Код погашен");
  return (
    <Card title="Код скидки">
      <input placeholder="Например, 4F2A9C1B" value={code} maxLength={8} onChange={(e) => setCode(e.target.value.trim())} aria-label="Код" />
      {code.length >= 8 && (q.data === null ? <p className="bad">Код не найден</p> : q.data && (
        <div>
          <p><b>{q.data.partners.offer}</b> — {q.data.partners.name}</p>
          <p className="mute">{q.data.profiles?.name} · {q.data.cost} лепёшек · выдан {dt(q.data.created_at)}</p>
          {q.data.used_at ? <Pill tone="mute">Уже использован {dt(q.data.used_at)}</Pill>
            : canEdit && <Button tone="ok" onClick={() => use.mutate(q.data!.id)}>Погасить</Button>}
        </div>
      ))}
    </Card>
  );
}
