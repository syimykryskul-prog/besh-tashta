import { Fragment, useState } from "react";
import { sb } from "../lib/supabase";
import { must, useData } from "../lib/api";
import { dt } from "../lib/format";
import type { AuditRow } from "../lib/types";
import { Card, Empty, Header, Loading } from "../components/ui";

const ENTITY: Record<string, string> = {
  fundraisers: "Сбор", expenses: "Расход", donations: "Поступление", staff: "Сотрудники", settings: "Настройки",
  applications: "Заявка", auction_lots: "Лот", news: "Новость", partners: "Партнёр", drop_points: "Пункт приёма",
  budget_lines: "Смета", fundraiser_needs: "Нужные вещи", fundraiser_reports: "Отчёт", payout_details: "Реквизиты",
  item_offers: "Вещь", service_offers: "Помощь делом", volunteer_claims: "Волонтёр", notifications: "Рассылка",
};

/** Кто, что и когда изменил в кабинете. */
export function Audit() {
  const [entity, setEntity] = useState("");
  const [open, setOpen] = useState<number | null>(null);
  const names = useData(["staff-names"], async () => {
    const rows = must(await sb.from("profiles").select("id, name").in("id",
      (must(await sb.from("audit_log").select("actor").not("actor", "is", null).limit(1000)) as { actor: string }[]).map((r) => r.actor))) as { id: string; name: string }[];
    return Object.fromEntries(rows.map((r) => [r.id, r.name]));
  });
  const q = useData(["audit", entity], async () => {
    let r = sb.from("audit_log").select("*").order("created_at", { ascending: false }).limit(300);
    if (entity) r = r.eq("entity", entity);
    return must(await r) as AuditRow[];
  });
  return (
    <>
      <Header title="Журнал действий" sub="Все изменения сотрудников: что было и что стало" actions={
        <select value={entity} onChange={(e) => setEntity(e.target.value)} aria-label="Раздел">
          <option value="">Все разделы</option>
          {Object.entries(ENTITY).map(([k, v]) => <option key={k} value={k}>{v}</option>)}
        </select>} />
      {q.isLoading ? <Loading /> : !q.data?.length ? <Empty>Записей нет</Empty> : (
        <Card><div className="scroll"><table>
          <thead><tr><th>Когда</th><th>Кто</th><th>Раздел</th><th>Действие</th><th /></tr></thead>
          <tbody>{q.data.map((r) => (
            <Fragment key={r.id}>
              <tr><td>{dt(r.created_at)}</td><td>{(r.actor && names.data?.[r.actor]) || "—"}</td>
                <td>{ENTITY[r.entity] ?? r.entity}</td><td>{r.action}</td>
                <td className="n"><button className="link" onClick={() => setOpen(open === r.id ? null : r.id)}>подробно</button></td></tr>
              {open === r.id && <tr><td colSpan={5}><pre>{JSON.stringify(r.diff, null, 2)}</pre></td></tr>}
            </Fragment>
          ))}</tbody>
        </table></div></Card>
      )}
    </>
  );
}
