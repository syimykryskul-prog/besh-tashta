import { Fragment, useMemo, useState } from "react";
import { Link } from "react-router-dom";
import { sb } from "../lib/supabase";
import { must, rpc, useAction, useData } from "../lib/api";
import { useAuth } from "../lib/auth";
import { exportReport } from "../lib/excel";
import { d, dt, fromLocalInput, L, som, todayISO, toLocalInput } from "../lib/format";
import { uploadFiles } from "../lib/storage";
import type { Fundraiser, ReportRow } from "../lib/types";
import { Attachments } from "../components/Attachments";
import { Button, Card, Empty, Header, Loading, Pill, Stat, Tabs, toNum, useForm } from "../components/ui";

type Period = "today" | "yesterday" | "7" | "30" | "day" | "range";

export function Finance() {
  const { canEdit } = useAuth();
  const form = useForm();
  const [period, setPeriod] = useState<Period>("7");
  const [day, setDay] = useState(todayISO());
  const [from, setFrom] = useState(todayISO(-30));
  const [to, setTo] = useState(todayISO());
  const [fund, setFund] = useState("*"); // * — все, "" — общий фонд, иначе id сбора
  const [open, setOpen] = useState<string | null>(null);
  const [view, setView] = useState<"days" | "funds" | "ops">("days");

  const [a, b] = useMemo<[string, string]>(() => {
    switch (period) {
      case "today": return [todayISO(), todayISO()];
      case "yesterday": return [todayISO(-1), todayISO(-1)];
      case "7": return [todayISO(-6), todayISO()];
      case "30": return [todayISO(-29), todayISO()];
      case "day": return [day, day];
      default: return [from, to];
    }
  }, [period, day, from, to]);

  const funds = useData(["fund-names"], async () => must(await sb.from("fundraisers").select("id, title, status").order("created_at", { ascending: false })) as Pick<Fundraiser, "id" | "title" | "status">[]);
  const rep = useData(["report", a, b, fund], () => rpc<ReportRow[]>("admin_report", {
    p_from: a, p_to: b, p_scope: fund === "*" ? "all" : fund === "" ? "general" : "fund", p_fundraiser: fund && fund !== "*" ? fund : null,
  }));

  const rows = rep.data ?? [];
  const totalIn = rows.filter((r) => r.op === "in").reduce((s, r) => s + r.amount, 0);
  const totalOut = rows.filter((r) => r.op === "out").reduce((s, r) => s + r.amount, 0);
  const byDay = useMemo(() => {
    const m = new Map<string, { inc: number; out: number; rows: ReportRow[] }>();
    for (const r of rows) {
      const x = m.get(r.day) ?? { inc: 0, out: 0, rows: [] };
      if (r.op === "in") x.inc += r.amount; else x.out += r.amount;
      x.rows.push(r); m.set(r.day, x);
    }
    return [...m].sort((p, q) => q[0].localeCompare(p[0]));
  }, [rows]);
  const byFund = useMemo(() => {
    const m = new Map<string, { id: string | null; inc: number; out: number }>();
    for (const r of rows) {
      const k = r.fundraiser_title ?? "Общий фонд";
      const x = m.get(k) ?? { id: r.fundraiser_id, inc: 0, out: 0 };
      if (r.op === "in") x.inc += r.amount; else x.out += r.amount;
      m.set(k, x);
    }
    return [...m].sort((p, q) => q[1].inc - p[1].inc);
  }, [rows]);

  const fundOptions = [{ value: "", label: "Общий фонд" }, ...(funds.data ?? []).map((f) => ({ value: f.id, label: f.title + (f.status === "removed" ? " (удалён)" : "") }))];

  const addExpense = useAction(async (v: Record<string, unknown>) => {
    const { data, error } = await sb.from("expenses").insert({
      kind: v.kind, amount: toNum(v.amount), note: String(v.note ?? ""), fundraiser_id: v.fundraiser_id || null,
      spent_at: fromLocalInput(String(v.spent_at)) ?? new Date().toISOString(),
    }).select("id").single();
    if (error) throw error;
    const files = (v.files as File[]) ?? [];
    if (files.length) await uploadFiles(files, "private", `staff/expenses/${data.id}`, { expense_id: data.id });
  }, "Расход добавлен");
  const addIncome = useAction((v: Record<string, unknown>) => rpc("admin_add_income", {
    p_amount: toNum(v.amount), p_fundraiser: v.fundraiser_id || null, p_method: v.method, p_user: null,
    p_label: String(v.label ?? ""), p_note: String(v.note ?? ""), p_anonymous: Boolean(v.anonymous),
  }), "Поступление засчитано");
  const delExpense = useAction(async (id: string) => must(await sb.from("expenses").delete().eq("id", id)), "Расход удалён");

  return (
    <>
      {form.node}
      <Header title="Отчёты и деньги" sub="Приход — засчитанные поступления, расход — выплаты и прочие траты фонда"
        actions={<>
          {canEdit && <Button onClick={() => form.open({
            title: "Поступление вручную", submit: "Засчитать", initial: { method: "cash" }, fields: [
              { name: "amount", label: "Сумма, сом", type: "number", required: true, min: 1, half: true },
              { name: "method", label: "Способ", type: "select", required: true, half: true, options: [{ value: "cash", label: "Наличные" }, { value: "receipt", label: "Перевод на счёт" }] },
              { name: "fundraiser_id", label: "Куда", type: "select", options: fundOptions.slice(1), hint: "Пусто — общий фонд" },
              { name: "label", label: "От кого" }, { name: "note", label: "Комментарий" }, { name: "anonymous", label: "Анонимно", type: "checkbox" },
            ], onSubmit: (v) => addIncome.mutateAsync(v),
          })}>+ Приход</Button>}
          {canEdit && <Button tone="primary" onClick={() => form.open({
            title: "Расход", submit: "Добавить", initial: { kind: "payout", spent_at: toLocalInput(new Date().toISOString()) }, wide: true, fields: [
              { name: "kind", label: "Вид", type: "select", required: true, half: true, options: Object.entries(L.expense).map(([value, label]) => ({ value, label })) },
              { name: "amount", label: "Сумма, сом", type: "number", required: true, min: 1, half: true },
              { name: "fundraiser_id", label: "Сбор", type: "select", options: fundOptions.slice(1), hint: "Пусто — общие расходы фонда", half: true },
              { name: "spent_at", label: "Дата и время", type: "datetime", required: true, half: true },
              { name: "note", label: "За что", type: "textarea", required: true },
              { name: "files", label: "Чеки", type: "files" },
            ], onSubmit: (v) => addExpense.mutateAsync(v),
          })}>+ Расход</Button>}
          <Button disabled={!rows.length} onClick={() => exportReport(rows, a, b)}>Excel</Button>
        </>} />

      <div className="toolbar">
        <Tabs<Period> value={period} onChange={setPeriod} items={[
          { value: "today", label: "Сегодня" }, { value: "yesterday", label: "Вчера" }, { value: "7", label: "7 дней" },
          { value: "30", label: "30 дней" }, { value: "day", label: "День" }, { value: "range", label: "Период" },
        ]} />
        {period === "day" && <input type="date" value={day} max={todayISO()} onChange={(e) => setDay(e.target.value)} aria-label="День" />}
        {period === "range" && <>
          <input type="date" value={from} onChange={(e) => setFrom(e.target.value)} aria-label="С" />
          <input type="date" value={to} max={todayISO()} onChange={(e) => setTo(e.target.value)} aria-label="По" />
        </>}
        <select value={fund} onChange={(e) => setFund(e.target.value)} aria-label="Сбор">
          <option value="*">Все сборы и фонд</option>
          {fundOptions.map((o) => <option key={o.value} value={o.value}>{o.label}</option>)}
        </select>
      </div>

      <div className="kpis">
        <Stat label="Приход" value={som(totalIn)} sub={`${d(a)} — ${d(b)}`} />
        <Stat label="Расход" value={som(totalOut)} />
        <Stat hero label="Остаток за период" value={som(totalIn - totalOut)} sub={`операций: ${rows.length}`} />
      </div>

      <Tabs value={view} onChange={setView} items={[{ value: "days", label: "По дням" }, { value: "funds", label: "По сборам" }, { value: "ops", label: "Все операции" }]} />
      {rep.isLoading ? <Loading /> : !rows.length ? <Empty>За этот период операций нет</Empty> : view === "days" ? (
        <div className="list">
          {byDay.map(([day, x]) => (
            <Card key={day} title={<button className="link" onClick={() => setOpen(open === day ? null : day)}>{d(day)} · {x.rows.length} опер.</button>}
              actions={<><span className="ok">+{som(x.inc)}</span><span className="bad">−{som(x.out)}</span><b>{som(x.inc - x.out)}</b></>}>
              {open === day && <Ops rows={x.rows} onDelete={canEdit ? (id) => delExpense.mutate(id) : undefined} />}
            </Card>
          ))}
        </div>
      ) : view === "funds" ? (
        <Card><table>
          <thead><tr><th>Сбор</th><th className="n">Приход</th><th className="n">Расход</th><th className="n">Остаток</th></tr></thead>
          <tbody>{byFund.map(([k, x]) => <tr key={k}><td>{x.id ? <Link to={`/fundraisers/${x.id}`}>{k}</Link> : k}</td>
            <td className="n">{som(x.inc)}</td><td className="n">{som(x.out)}</td><td className="n">{som(x.inc - x.out)}</td></tr>)}</tbody>
        </table></Card>
      ) : <Card><Ops rows={rows} onDelete={canEdit ? (id) => delExpense.mutate(id) : undefined} /></Card>}
    </>
  );
}

function Ops({ rows, onDelete }: { rows: ReportRow[]; onDelete?: (id: string) => void }) {
  const [att, setAtt] = useState<string | null>(null);
  return (
    <div className="scroll"><table>
      <thead><tr><th>Время</th><th>Тип</th><th>Кто / за что</th><th>Способ</th><th>Сбор</th><th className="n">Сумма</th><th /></tr></thead>
      <tbody>{rows.map((r) => (
        <Fragment key={r.id}>
          <tr>
            <td>{dt(r.at)}</td>
            <td><Pill tone={r.op === "in" ? "ok" : "bad"}>{r.op === "in" ? "приход" : "расход"}</Pill></td>
            <td>{r.title}{r.by_name && <small className="mute"> · {r.by_name}</small>}</td>
            <td>{r.op === "in" ? (L.method as Record<string, string>)[r.method] : (L.expense as Record<string, string>)[r.method]}</td>
            <td>{r.fundraiser_title ?? "Общий фонд"}</td>
            <td className={`n ${r.op === "in" ? "ok" : "bad"}`}>{r.op === "in" ? "+" : "−"}{som(r.amount)}</td>
            <td className="n">{r.op === "out" && <>
              <button className="link" onClick={() => setAtt(att === r.id ? null : r.id)}>чеки</button>
              {onDelete && <> · <button className="link bad" onClick={() => confirm("Удалить расход?") && onDelete(r.id)}>удалить</button></>}
            </>}</td>
          </tr>
          {att === r.id && <tr><td colSpan={7}><Attachments of={{ col: "expense_id", id: r.id }} /></td></tr>}
        </Fragment>
      ))}</tbody>
    </table></div>
  );
}
