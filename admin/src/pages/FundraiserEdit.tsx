import { useState } from "react";
import { Link, useParams } from "react-router-dom";
import { sb } from "../lib/supabase";
import { must, rpc, useAction, useData } from "../lib/api";
import { useAuth } from "../lib/auth";
import { dt, fundStatusLabel, L, num, phone, som } from "../lib/format";
import { publicUrl, uploadFiles } from "../lib/storage";
import type { BudgetLine, Complaint, Donation, Fundraiser, ItemKind, PayoutDetails } from "../lib/types";
import { Attachments } from "../components/Attachments";
import { Button, Card, Empty, ErrorBox, Header, Loading, Pill, Progress, Stat, Tabs, toNum, toStr, useForm } from "../components/ui";
import { fundFields, fundPayload } from "./Fundraisers";

type Tab = "info" | "reports" | "money" | "comments" | "complaints";

export function FundraiserEdit() {
  const { id = "" } = useParams();
  const { canEdit } = useAuth();
  const form = useForm();
  const [tab, setTab] = useState<Tab>("info");

  const q = useData(["fundraiser", id], async () => must(await sb.from("fundraisers").select("*").eq("id", id).single()) as Fundraiser);
  const beneficiary = useData(["benef", q.data?.beneficiary_id], async () =>
    must(await sb.from("profiles").select("id, name, phone").eq("id", q.data!.beneficiary_id!).single()) as { id: string; name: string; phone: string },
    Boolean(q.data?.beneficiary_id));

  const save = useAction(async (v: Record<string, unknown>) => {
    const p = fundPayload(v);
    const { goal, ...rest } = p;
    must(await sb.from("fundraisers").update(rest).eq("id", id));
    if (goal !== q.data!.goal) await rpc("set_fundraiser_goal", { p_id: id, p_goal: goal });
  }, "Сохранено");
  const close = useAction(() => rpc("close_fundraiser", { p_id: id }), "Сбор закрыт");
  const reopen = useAction(() => rpc("reopen_fundraiser", { p_id: id }), "Сбор снова открыт");
  const remove = useAction((note: string) => rpc("admin_remove_fundraiser", { p_id: id, p_note: note }), "Сбор удалён, деньги переданы в фонд");
  const cover = useAction(async (files: File[]) => {
    const [path] = await uploadFiles(files.slice(0, 1), "public", `fundraisers/${id}`, { fundraiser_id: id });
    must(await sb.from("fundraisers").update({ cover_path: path }).eq("id", id));
  }, "Обложка обновлена");

  if (q.isLoading) return <Loading />;
  if (q.error) return <ErrorBox error={q.error} />;
  const f = q.data!;
  const editable = canEdit && f.status !== "removed";

  return (
    <>
      {form.node}
      <p><Link to="/fundraisers">← Все сборы</Link></p>
      <Header title={f.title} sub={<>{f.city} · {L.category[f.category]} · открыт {dt(f.created_at)}{" "}
        <Pill tone={f.status === "removed" || f.under_review ? "bad" : f.status === "active" ? "info" : "ok"}>{fundStatusLabel(f)}</Pill></>}
        actions={editable && <>
          <Button onClick={() => form.open({ title: "Изменить сбор", fields: fundFields, wide: true, initial: { ...f }, onSubmit: (v) => save.mutateAsync(v) })}>Изменить</Button>
          {f.status === "active" && <Button onClick={() => confirm("Закрыть сбор? Новые пожертвования перестанут приниматься.") && close.mutate()}>Закрыть сбор</Button>}
          {f.status === "closed" && f.collected < f.goal && <Button onClick={() => reopen.mutate()}>Открыть снова</Button>}
          <Button tone="bad" onClick={() => form.open({
            title: "Удалить сбор", submit: "Удалить", tone: "bad",
            fields: [{ name: "note", label: "Причина", type: "textarea", required: true,
              hint: `Сбор пропадёт из приложения. Невыплаченный остаток ${som(Math.max(f.collected - f.paid_out, 0))} перейдёт в общий фонд.` }],
            onSubmit: (v) => remove.mutateAsync(String(v.note)),
          })}>Удалить</Button>
        </>} />

      {f.status === "removed" && <div className="banner bad">Удалён {dt(f.removed_at)} ({f.removed_reason === "complaints" ? "автоматически по жалобам" : "администратором"}). В общий фонд передано {som(f.moved_to_fund)}.</div>}
      {f.under_review && f.status !== "removed" && <div className="banner warn">Больше порога жалоб — сбор на проверке. Решение — во вкладке «Жалобы».</div>}

      <div className="kpis">
        <Stat hero label="Собрано" value={som(f.collected)} sub={<Progress value={f.collected} goal={f.goal} />} />
        <Stat label="Цель" value={som(f.goal)} sub={`осталось ${som(Math.max(f.goal - f.collected, 0))}`} />
        <Stat label="Выплачено" value={som(f.paid_out)} sub={`на руках ${som(Math.max(f.collected - f.paid_out, 0))}`} />
        <Stat label="Помощей" value={num(f.donors_count)} sub={`жалоб: ${f.complaints_count}`} />
      </div>

      <Tabs<Tab> value={tab} onChange={setTab} items={[
        { value: "info", label: "Описание и смета" }, { value: "reports", label: "Отчёты" },
        { value: "money", label: "Поступления и реквизиты" }, { value: "comments", label: "Комментарии" },
        { value: "complaints", label: "Жалобы", count: f.complaints_count },
      ]} />

      {tab === "info" && (
        <div className="two">
          <Card title="История">
            {f.cover_path && <img className="cover" src={publicUrl(f.cover_path)!} alt="" />}
            <p className="story">{f.story}</p>
            {f.story_ky && <><h4>Кыргызча</h4><p className="story">{f.story_ky}</p></>}
            {beneficiary.data && <p className="mute">Нуждающийся: {beneficiary.data.name} · {phone(beneficiary.data.phone)}</p>}
            {f.application_id && <p className="mute">Создан из заявки. Документы — в «Проверка → Заявки».</p>}
            {editable && <label className="btn sm">Загрузить обложку<input hidden type="file" accept="image/*" onChange={(e) => e.target.files?.length && cover.mutate([...e.target.files])} /></label>}
            <h4>Фото и видео сбора</h4>
            <Attachments of={{ col: "fundraiser_id", id }} />
            {editable && <UploadButton label="Добавить фото/видео" onFiles={(files) => uploadFiles(files, "public", `fundraisers/${id}`, { fundraiser_id: id })} />}
          </Card>
          <div className="col">
            <Budget fundId={id} editable={editable} />
            <Needs fundId={id} editable={editable} />
          </div>
        </div>
      )}
      {tab === "reports" && <Reports f={f} editable={editable} />}
      {tab === "money" && <Money f={f} editable={editable} />}
      {tab === "comments" && <Comments fundId={id} editable={canEdit} />}
      {tab === "complaints" && <ComplaintsOf f={f} />}
    </>
  );
}

export function UploadButton({ label, onFiles }: { label: string; onFiles: (f: File[]) => Promise<unknown> }) {
  const act = useAction(onFiles, "Файлы загружены");
  return (
    <label className="btn sm">{act.isPending ? "Загрузка…" : label}
      <input hidden type="file" multiple accept="image/*,video/*,application/pdf"
        onChange={(e) => { if (e.target.files?.length) act.mutate([...e.target.files]); e.target.value = ""; }} />
    </label>
  );
}

function Budget({ fundId, editable }: { fundId: string; editable: boolean }) {
  const form = useForm();
  const q = useData(["budget", fundId], async () => must(await sb.from("budget_lines").select("*").eq("fundraiser_id", fundId).order("position")) as BudgetLine[]);
  const add = useAction(async (v: Record<string, unknown>) => must(await sb.from("budget_lines").insert({
    fundraiser_id: fundId, title: String(v.title), title_ky: toStr(v.title_ky), amount: toNum(v.amount), position: (q.data?.length ?? 0) + 1,
  })), "Строка добавлена");
  const del = useAction(async (id: string) => must(await sb.from("budget_lines").delete().eq("id", id)), "Удалено");
  const total = (q.data ?? []).reduce((s, b) => s + b.amount, 0);
  return (
    <Card title="Смета" actions={editable && <Button small onClick={() => form.open({
      title: "Строка сметы", fields: [
        { name: "title", label: "На что", required: true }, { name: "title_ky", label: "На что (кырг.)" },
        { name: "amount", label: "Сумма, сом", type: "number", required: true, min: 1 },
      ], onSubmit: (v) => add.mutateAsync(v),
    })}>+ Строка</Button>}>
      {form.node}
      {!q.data?.length ? <Empty>Смета не заполнена</Empty> : (
        <table><tbody>
          {q.data.map((b) => <tr key={b.id}><td>{b.title}</td><td className="n">{som(b.amount)}</td>
            <td className="n">{editable && <button className="link bad" onClick={() => del.mutate(b.id)}>удалить</button>}</td></tr>)}
          <tr className="total"><td>Итого</td><td className="n">{som(total)}</td><td /></tr>
        </tbody></table>
      )}
    </Card>
  );
}

function Needs({ fundId, editable }: { fundId: string; editable: boolean }) {
  const q = useData(["needs", fundId], async () => (must(await sb.from("fundraiser_needs").select("kind").eq("fundraiser_id", fundId)) as { kind: ItemKind }[]).map((x) => x.kind));
  const toggle = useAction(async (k: ItemKind) => {
    if (q.data?.includes(k)) must(await sb.from("fundraiser_needs").delete().eq("fundraiser_id", fundId).eq("kind", k));
    else must(await sb.from("fundraiser_needs").insert({ fundraiser_id: fundId, kind: k }));
  });
  return (
    <Card title="Нужны вещи">
      <div className="chips">
        {(Object.keys(L.item) as ItemKind[]).map((k) => (
          <button key={k} className="chip" aria-pressed={q.data?.includes(k)} disabled={!editable} onClick={() => toggle.mutate(k)}>{L.item[k]}</button>
        ))}
      </div>
    </Card>
  );
}

function Reports({ f, editable }: { f: Fundraiser; editable: boolean }) {
  const form = useForm();
  const q = useData(["reports", f.id], async () => must(await sb.from("fundraiser_reports").select("*").eq("fundraiser_id", f.id).order("created_at", { ascending: false })) as
    { id: string; text: string; text_ky: string | null; amount: number; expense_id: string | null; created_at: string }[]);
  const add = useAction(async (v: Record<string, unknown>) => {
    const r = await rpc<{ id: string }>("add_fundraiser_report", {
      p_fundraiser: f.id, p_text: String(v.text), p_amount: toNum(v.amount) ?? 0, p_text_ky: toStr(v.text_ky),
      p_expense_kind: v.kind ? v.kind : null,
    });
    const files = (v.files as File[]) ?? [];
    if (files.length) await uploadFiles(files, "public", `reports/${f.id}`, { report_id: r.id });
  }, "Отчёт опубликован — помогавшим ушло уведомление");
  return (
    <Card title="Отчёт фонда (виден всем в карточке сбора)" actions={editable && <Button tone="primary" small onClick={() => form.open({
      title: "Добавить в отчёт", submit: "Опубликовать", wide: true,
      initial: { kind: "payout" },
      fields: [
        { name: "text", label: "На что потрачено", type: "textarea", required: true },
        { name: "text_ky", label: "Кыргызча", type: "textarea" },
        { name: "amount", label: "Сумма, сом", type: "number", min: 0, half: true },
        { name: "kind", label: "Записать расходом как", type: "select", half: true,
          options: Object.entries(L.expense).map(([value, label]) => ({ value, label })), hint: "Пусто — без расхода (например, фото без суммы)" },
        { name: "files", label: "Фото, чеки, видео", type: "files" },
      ], onSubmit: (v) => add.mutateAsync(v),
    })}>+ Добавить отчёт</Button>}>
      {form.node}
      {!q.data?.length ? <Empty>Отчётов пока нет</Empty> : (
        <div className="list">
          {q.data.map((r) => (
            <div className="it" key={r.id}>
              <div className="tx">
                <h3>{r.text}</h3>
                <small className="mute">{dt(r.created_at)}{r.amount > 0 && ` · ${som(r.amount)}`}{r.expense_id && " · записано в расходы"}</small>
                <Attachments of={{ col: "report_id", id: r.id }} />
              </div>
              {editable && <div className="acts"><UploadButton label="+ файлы" onFiles={(files) => uploadFiles(files, "public", `reports/${f.id}`, { report_id: r.id })} /></div>}
            </div>
          ))}
        </div>
      )}
    </Card>
  );
}

function Money({ f, editable }: { f: Fundraiser; editable: boolean }) {
  const { isOwner } = useAuth();
  const form = useForm();
  const don = useData(["fund-donations", f.id], async () => must(await sb.from("donations").select("*").eq("fundraiser_id", f.id)
    .order("created_at", { ascending: false }).limit(300)) as Donation[]);
  const det = useData(["fund-payout", f.id], async () => must(await sb.from("payout_details").select("*").eq("fundraiser_id", f.id).order("created_at", { ascending: false })) as PayoutDetails[]);
  const addIncome = useAction((v: Record<string, unknown>) => rpc("admin_add_income", {
    p_amount: toNum(v.amount), p_fundraiser: f.id, p_method: v.method, p_user: null, p_label: String(v.label ?? ""), p_note: String(v.note ?? ""), p_anonymous: Boolean(v.anonymous),
  }), "Поступление засчитано");
  const addDetails = useAction(async (v: Record<string, unknown>) => must(await sb.from("payout_details").insert({
    fundraiser_id: f.id, bank: v.bank, account: v.account, holder_name: v.holder_name, note: v.note ?? "",
  })), "Реквизиты отправлены на проверку");
  const cancel = useAction((a: { id: string; note: string }) => rpc("cancel_donation", { p_id: a.id, p_note: a.note }), "Поступление отменено");

  return (
    <div className="two">
      {form.node}
      <Card title="Поступления" actions={editable && <Button small onClick={() => form.open({
        title: "Поступление вручную", submit: "Засчитать", initial: { method: "cash" }, fields: [
          { name: "amount", label: "Сумма, сом", type: "number", required: true, min: 1, half: true },
          { name: "method", label: "Способ", type: "select", required: true, half: true, options: [{ value: "cash", label: "Наличные" }, { value: "receipt", label: "Перевод (чек у фонда)" }] },
          { name: "label", label: "От кого" }, { name: "note", label: "Комментарий" }, { name: "anonymous", label: "Анонимно", type: "checkbox" },
        ], onSubmit: (v) => addIncome.mutateAsync(v),
      })}>+ Поступление</Button>}>
        {!don.data?.length ? <Empty>Поступлений нет</Empty> : (
          <div className="scroll"><table>
            <thead><tr><th>Когда</th><th>От кого</th><th>Способ</th><th className="n">Сумма</th><th>Статус</th><th /></tr></thead>
            <tbody>{don.data.map((x) => (
              <tr key={x.id} className={x.status === "rejected" ? "dim" : ""}>
                <td>{dt(x.confirmed_at ?? x.created_at)}</td><td>{x.donor_label}</td><td>{L.method[x.method]}</td>
                <td className="n">{som(x.amount)}</td>
                <td><Pill tone={x.status === "confirmed" ? "ok" : x.status === "pending" ? "info" : "bad"}>{x.status === "confirmed" ? "засчитано" : x.status === "pending" ? "проверка" : "отменено"}</Pill></td>
                <td>{isOwner && x.status === "confirmed" && <button className="link bad" onClick={() => form.open({
                  title: "Отменить поступление", submit: "Отменить", tone: "bad",
                  fields: [{ name: "note", label: "Причина (ошибка, возврат…)", required: true, type: "textarea", hint: "Сумма будет вычтена из сбора и из рейтинга благотворителя" }],
                  onSubmit: (v) => cancel.mutateAsync({ id: x.id, note: String(v.note) }),
                })}>отменить</button>}</td>
              </tr>
            ))}</tbody>
          </table></div>
        )}
      </Card>
      <Card title="Реквизиты для выплаты" actions={editable && <Button small onClick={() => form.open({
        title: "Реквизиты", fields: [
          { name: "bank", label: "Банк", required: true }, { name: "account", label: "Счёт / карта", required: true },
          { name: "holder_name", label: "Владелец счёта (ФИО)", required: true }, { name: "note", label: "Комментарий" },
        ], onSubmit: (v) => addDetails.mutateAsync(v),
      })}>+ Реквизиты</Button>}>
        {!det.data?.length ? <Empty>Реквизитов нет</Empty> : det.data.map((p) => (
          <p key={p.id}><Pill tone={p.status === "approved" ? "ok" : p.status === "rejected" ? "mute" : "info"}>{L.review[p.status]}</Pill>{" "}
            {p.bank} · <code>{p.account}</code> · {p.holder_name} <small className="mute">{p.admin_note}</small></p>
        ))}
        <small className="mute">Новые реквизиты подтверждаются во вкладке «Проверка → Реквизиты». Выплаты записываются отчётом или расходом «выплата по сбору».</small>
      </Card>
    </div>
  );
}

function Comments({ fundId, editable }: { fundId: string; editable: boolean }) {
  const q = useData(["comments", fundId], async () => must(await sb.from("comments")
    .select("id, text, created_at, deleted_at, user_id, profiles!comments_user_id_fkey(name, phone)").eq("fundraiser_id", fundId)
    .order("created_at", { ascending: false }).limit(300)) as unknown as
    { id: string; text: string; created_at: string; deleted_at: string | null; user_id: string; profiles: { name: string; phone: string } | null }[]);
  const del = useAction((id: string) => rpc("delete_comment", { p_id: id }), "Комментарий удалён");
  if (!q.data?.length) return <Empty>Комментариев нет</Empty>;
  return (
    <div className="list">{q.data.map((c) => (
      <div className={`it ${c.deleted_at ? "dim" : ""}`} key={c.id}>
        <div className="tx"><p>{c.text}</p><small className="mute">
          <Link to={`/users?id=${c.user_id}`}>{c.profiles?.name || "Без имени"}</Link> · {phone(c.profiles?.phone)} · {dt(c.created_at)}{c.deleted_at && " · удалён"}</small></div>
        {editable && !c.deleted_at && <div className="acts"><Button small tone="bad" onClick={() => del.mutate(c.id)}>Удалить</Button></div>}
      </div>
    ))}</div>
  );
}

export function ComplaintsOf({ f }: { f: Fundraiser }) {
  const q = useData(["complaints", f.id], async () => must(await sb.from("complaints").select("*, profiles!complaints_user_id_fkey(name)")
    .eq("fundraiser_id", f.id).order("created_at", { ascending: false }).limit(500)) as Complaint[]);
  if (!q.data?.length) return <Empty>Жалоб нет</Empty>;
  return (
    <div className="list">{q.data.map((c) => (
      <div className={`it ${c.resolved ? "dim" : ""}`} key={c.id}>
        <div className="tx"><h3>{L.complaint[c.reason]} {c.resolved && <Pill tone="mute">рассмотрена</Pill>}</h3>
          {c.comment && <p>{c.comment}</p>}
          <small className="mute"><Link to={`/users?id=${c.user_id}`}>{c.profiles?.name || "Без имени"}</Link> · {dt(c.created_at)}</small></div>
      </div>
    ))}</div>
  );
}
