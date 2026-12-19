import { useState } from "react";
import { Link } from "react-router-dom";
import { sb } from "../lib/supabase";
import { must, rpc, useAction, useData } from "../lib/api";
import { useAuth } from "../lib/auth";
import { d, dt, L, phone, som } from "../lib/format";
import type { Application, Donation, ItemOffer, PayoutDetails, QueueCounts, ServiceOffer, VolunteerClaim } from "../lib/types";
import { Attachments } from "../components/Attachments";
import { Button, Empty, Header, Loading, Pill, Tabs, toNum, useForm } from "../components/ui";

type Tab = "applications" | "payout" | "receipts" | "volunteers" | "items" | "services";
type Show = "pending" | "all";

export function Review() {
  const [tab, setTab] = useState<Tab>("applications");
  const [show, setShow] = useState<Show>("pending");
  const q = useData(["queue"], () => rpc<QueueCounts>("admin_queue_counts"));
  const c = q.data;
  return (
    <>
      <Header title="Проверка" sub="Перед публикацией фонд проверяет каждую заявку, чек и вещь"
        actions={<Tabs<Show> value={show} onChange={setShow} items={[{ value: "pending", label: "Ждут решения" }, { value: "all", label: "Все" }]} />} />
      <Tabs<Tab> value={tab} onChange={setTab} items={[
        { value: "applications", label: "Заявки", count: c?.applications },
        { value: "payout", label: "Реквизиты", count: c?.payout_details },
        { value: "receipts", label: "Чеки", count: c?.receipts },
        { value: "volunteers", label: "Волонтёры", count: c?.volunteers },
        { value: "items", label: "Вещи", count: c?.items },
        { value: "services", label: "Помощь делом", count: c?.services },
      ]} />
      {tab === "applications" && <Applications show={show} />}
      {tab === "payout" && <Payouts show={show} />}
      {tab === "receipts" && <Receipts show={show} />}
      {tab === "volunteers" && <Volunteers show={show} />}
      {tab === "items" && <Items show={show} />}
      {tab === "services" && <Services show={show} />}
    </>
  );
}

const reviewTone = (s: string) => (s === "approved" || s === "confirmed" || s === "accepted" || s === "delivered" ? "ok" : s === "rejected" ? "bad" : s === "need_info" ? "warn" : "info");

function Who({ p }: { p?: { name: string; phone: string | null } | null }) {
  return <>{p?.name || "Без имени"} · {phone(p?.phone)}</>;
}

/* ---------------- заявки нуждающихся ---------------- */
function Applications({ show }: { show: Show }) {
  const { canEdit } = useAuth();
  const form = useForm();
  const q = useData(["applications", show], async () => {
    let r = sb.from("applications").select("*, profiles!applications_user_id_fkey(name, phone)").order("created_at");
    if (show === "pending") r = r.in("status", ["pending"]);
    return must(await r.limit(200)) as Application[];
  });
  const review = useAction((a: { id: string; decision: string; note?: string; fund?: object }) =>
    rpc("review_application", { p_id: a.id, p_decision: a.decision, p_note: a.note ?? "", p_fund: a.fund ?? {} }), "Решение сохранено");

  if (q.isLoading) return <Loading />;
  if (!q.data?.length) return <Empty>Новых заявок нет</Empty>;
  return (
    <div className="list">
      {form.node}
      {q.data.map((a) => (
        <div className="it" key={a.id}>
          <div className="tx">
            <h3>{a.full_name}{a.age != null && `, ${a.age}`} <Pill tone={reviewTone(a.status)}>{L.review[a.status]}</Pill></h3>
            <p>{L.category[a.category]} · {a.city} · нужно {som(a.goal)}</p>
            <p className="story">{a.story}</p>
            <small className="mute">От: <Who p={a.profiles} /> · контакт {a.contact_phone || "—"} · {dt(a.created_at)}</small>
            {a.admin_note && <small className="note">Комментарий фонда: {a.admin_note}</small>}
            {a.fundraiser_id && <small><Link to={`/fundraisers/${a.fundraiser_id}`}>Открыть сбор →</Link></small>}
            <Attachments of={{ col: "application_id", id: a.id }} />
          </div>
          {a.status === "pending" && canEdit && (
            <div className="acts">
              <Button small tone="ok" onClick={() => form.open({
                title: `Одобрить и открыть сбор: ${a.full_name}`, submit: "Опубликовать сбор", tone: "ok", wide: true,
                initial: { title: `${a.full_name}${a.age != null ? `, ${a.age}` : ""}`, city: a.city, category: a.category, goal: a.goal, story: a.story },
                fields: [
                  { name: "title", label: "Название сбора", required: true, half: true },
                  { name: "title_ky", label: "Название (кырг.)", half: true },
                  { name: "city", label: "Город", required: true, half: true },
                  { name: "category", label: "Категория", type: "select", required: true, half: true,
                    options: Object.entries(L.category).map(([value, label]) => ({ value, label })) },
                  { name: "goal", label: "Цель, сом", type: "number", required: true, min: 1000 },
                  { name: "story", label: "История (рус.)", type: "textarea", required: true },
                  { name: "story_ky", label: "История (кырг.)", type: "textarea" },
                  { name: "urgent", label: "Срочный сбор", type: "checkbox" },
                ],
                onSubmit: (v) => review.mutateAsync({
                  id: a.id, decision: "approved",
                  fund: { ...v, goal: toNum(v.goal), title_ky: v.title_ky || null, story_ky: v.story_ky || null },
                }),
              })}>Одобрить</Button>
              <Button small onClick={() => form.open({
                title: "Что дослать?", submit: "Отправить", fields: [{ name: "note", label: "Что нужно прислать", type: "textarea", required: true }],
                onSubmit: (v) => review.mutateAsync({ id: a.id, decision: "need_info", note: String(v.note) }),
              })}>Дослать документы</Button>
              <Button small tone="bad" onClick={() => form.open({
                title: "Отклонить заявку", submit: "Отклонить", tone: "bad", fields: [{ name: "note", label: "Причина (увидит заявитель)", type: "textarea", required: true }],
                onSubmit: (v) => review.mutateAsync({ id: a.id, decision: "rejected", note: String(v.note) }),
              })}>Отклонить</Button>
            </div>
          )}
        </div>
      ))}
    </div>
  );
}

/* ---------------- реквизиты для выплаты ---------------- */
function Payouts({ show }: { show: Show }) {
  const { canEdit } = useAuth();
  const form = useForm();
  const q = useData(["payout", show], async () => {
    let r = sb.from("payout_details").select("*, fundraisers(title)").order("created_at");
    if (show === "pending") r = r.eq("status", "pending");
    return must(await r.limit(200)) as PayoutDetails[];
  });
  const review = useAction((a: { id: string; decision: string; note?: string }) =>
    rpc("review_payout_details", { p_id: a.id, p_decision: a.decision, p_note: a.note ?? "" }), "Сохранено");
  if (q.isLoading) return <Loading />;
  if (!q.data?.length) return <Empty>Реквизитов на проверке нет</Empty>;
  return (
    <div className="list">
      {form.node}
      {q.data.map((p) => (
        <div className="it" key={p.id}>
          <div className="tx">
            <h3><Link to={`/fundraisers/${p.fundraiser_id}`}>{p.fundraisers?.title}</Link> <Pill tone={reviewTone(p.status)}>{L.review[p.status]}</Pill></h3>
            <p>{p.bank} · счёт <code>{p.account}</code> · владелец: <b>{p.holder_name}</b></p>
            <small className="mute">{p.note} · {dt(p.created_at)}</small>
            {p.admin_note && <small className="note">{p.admin_note}</small>}
          </div>
          {p.status === "pending" && canEdit && (
            <div className="acts">
              <Button small tone="ok" onClick={() => review.mutate({ id: p.id, decision: "approved" })}>Подтвердить</Button>
              <Button small tone="bad" onClick={() => form.open({
                title: "Не принимать реквизиты", submit: "Отклонить", tone: "bad", fields: [{ name: "note", label: "Причина", type: "textarea", required: true }],
                onSubmit: (v) => review.mutateAsync({ id: p.id, decision: "rejected", note: String(v.note) }),
              })}>Отклонить</Button>
            </div>
          )}
        </div>
      ))}
    </div>
  );
}

/* ---------------- чеки переводов ---------------- */
function Receipts({ show }: { show: Show }) {
  const { canEdit } = useAuth();
  const form = useForm();
  const q = useData(["receipts", show], async () => {
    let r = sb.from("donations").select("*, fundraisers(title)").eq("method", "receipt").order("created_at");
    if (show === "pending") r = r.eq("status", "pending");
    return must(await r.limit(200)) as Donation[];
  });
  const review = useAction((a: { id: string; decision: string; note?: string; amount?: number | null }) =>
    rpc("review_receipt", { p_id: a.id, p_decision: a.decision, p_note: a.note ?? "", p_amount: a.amount ?? null }), "Сохранено");
  if (q.isLoading) return <Loading />;
  if (!q.data?.length) return <Empty>Чеков на проверке нет</Empty>;
  return (
    <div className="list">
      {form.node}
      {q.data.map((x) => (
        <div className="it" key={x.id}>
          <div className="tx">
            <h3>{x.donor_label} → {x.fundraisers?.title ?? "общий фонд"} <Pill tone={reviewTone(x.status)}>{x.status === "pending" ? "На проверке" : x.status === "confirmed" ? "Засчитан" : "Отклонён"}</Pill></h3>
            <p><b>{som(x.amount)}</b> · {x.bank_name || "банк не указан"} · перевод {d(x.paid_on)}</p>
            <small className="mute">{x.note} · загружен {dt(x.created_at)}</small>
            {x.admin_note && <small className="note">{x.admin_note}</small>}
            <Attachments of={{ col: "donation_id", id: x.id }} />
          </div>
          {x.status === "pending" && canEdit && (
            <div className="acts">
              <Button small tone="ok" onClick={() => review.mutate({ id: x.id, decision: "confirmed" })}>Засчитать</Button>
              <Button small onClick={() => form.open({
                title: "Засчитать с другой суммой", submit: "Засчитать", tone: "ok", initial: { amount: x.amount },
                fields: [{ name: "amount", label: "Сумма по чеку, сом", type: "number", required: true, min: 1 }, { name: "note", label: "Комментарий" }],
                onSubmit: (v) => review.mutateAsync({ id: x.id, decision: "confirmed", amount: toNum(v.amount), note: String(v.note ?? "") }),
              })}>Другая сумма</Button>
              <Button small tone="bad" onClick={() => form.open({
                title: "Отклонить чек", submit: "Отклонить", tone: "bad", fields: [{ name: "note", label: "Причина (увидит человек)", type: "textarea", required: true }],
                onSubmit: (v) => review.mutateAsync({ id: x.id, decision: "rejected", note: String(v.note) }),
              })}>Отклонить</Button>
            </div>
          )}
        </div>
      ))}
    </div>
  );
}

/* ---------------- участие волонтёров ---------------- */
function Volunteers({ show }: { show: Show }) {
  const { canEdit } = useAuth();
  const q = useData(["claims", show], async () => {
    let r = sb.from("volunteer_claims").select("*, profiles!volunteer_claims_user_id_fkey(name, phone, volunteer_projects)").order("created_at");
    if (show === "pending") r = r.eq("status", "pending");
    return must(await r.limit(200)) as VolunteerClaim[];
  });
  const review = useAction((a: { id: string; decision: string }) =>
    rpc("review_volunteer_claim", { p_id: a.id, p_decision: a.decision, p_note: "" }), "Сохранено");
  if (q.isLoading) return <Loading />;
  if (!q.data?.length) return <Empty>Нечего подтверждать</Empty>;
  return (
    <div className="list">
      {q.data.map((c) => (
        <div className="it" key={c.id}>
          <div className="tx">
            <h3>{c.profiles?.name} <Pill tone={reviewTone(c.status)}>{L.review[c.status]}</Pill></h3>
            <p>«{c.project}» · {d(c.happened_on)} · сейчас проектов: {c.profiles?.volunteer_projects ?? 0}</p>
            <small className="mute">{c.note}</small>
            <Attachments of={{ col: "volunteer_claim_id", id: c.id }} compact />
          </div>
          {c.status === "pending" && canEdit && (
            <div className="acts">
              <Button small tone="ok" onClick={() => review.mutate({ id: c.id, decision: "approved" })}>Подтвердить (+1 проект)</Button>
              <Button small tone="bad" onClick={() => review.mutate({ id: c.id, decision: "rejected" })}>Отклонить</Button>
            </div>
          )}
        </div>
      ))}
    </div>
  );
}

/* ---------------- вещи ---------------- */
function Items({ show }: { show: Show }) {
  const { canEdit } = useAuth();
  const form = useForm();
  const q = useData(["items", show], async () => {
    let r = sb.from("item_offers").select("*, profiles!item_offers_user_id_fkey(name, phone), fundraisers(title)").order("created_at");
    if (show === "pending") r = r.in("state", ["pending", "accepted"]);
    return must(await r.limit(200)) as ItemOffer[];
  });
  const accept = useAction((a: { id: string; value: number; note: string }) => rpc("accept_item", { p_id: a.id, p_value: a.value, p_note: a.note }), "Вещь принята");
  const deliver = useAction((id: string) => rpc("deliver_item", { p_id: id }), "Отмечено: получено");
  const reject = useAction((a: { id: string; note: string }) => rpc("reject_item", { p_id: a.id, p_note: a.note }), "Отклонено");
  if (q.isLoading) return <Loading />;
  if (!q.data?.length) return <Empty>Новых вещей нет</Empty>;
  const state = { pending: "Ждёт оценки", accepted: "Принята, ждём", delivered: "Получена", rejected: "Отклонена" };
  return (
    <div className="list">
      {form.node}
      {q.data.map((o) => (
        <div className="it" key={o.id}>
          <div className="tx">
            <h3>{L.item[o.kind]}: {o.description} <Pill tone={reviewTone(o.state)}>{state[o.state]}</Pill></h3>
            <p>{o.condition === "new" ? "Новая" : "Б/у"} · {o.delivery === "pickup" ? `самовывоз: ${o.address || "адрес не указан"}` : "привезёт в пункт"} · для: {o.fundraisers?.title ?? "кому нужнее"}</p>
            <small className="mute"><Who p={o.profiles} /> · {dt(o.created_at)}{o.value > 0 && ` · оценка ${som(o.value)}`}</small>
            <Attachments of={{ col: "item_offer_id", id: o.id }} compact />
          </div>
          {canEdit && (
            <div className="acts">
              {o.state === "pending" && <Button small tone="ok" onClick={() => form.open({
                title: "Принять и оценить", submit: "Принять", tone: "ok",
                fields: [
                  { name: "value", label: "Оценка, сом", type: "number", required: true, min: 0, hint: "Сумма идёт в рейтинг и в лепёшки (100 сом = 1 лепёшка)" },
                  { name: "note", label: "Комментарий" },
                ],
                onSubmit: (v) => accept.mutateAsync({ id: o.id, value: Number(v.value), note: String(v.note ?? "") }),
              })}>Принять</Button>}
              {o.state === "accepted" && <Button small tone="ok" onClick={() => deliver.mutate(o.id)}>Получено</Button>}
              {(o.state === "pending" || o.state === "accepted") && <Button small tone="bad" onClick={() => form.open({
                title: "Отклонить вещь", submit: "Отклонить", tone: "bad",
                fields: [{ name: "note", label: "Причина", type: "textarea", required: true, hint: o.state === "accepted" ? "Оценка будет списана из рейтинга" : undefined }],
                onSubmit: (v) => reject.mutateAsync({ id: o.id, note: String(v.note) }),
              })}>Отклонить</Button>}
            </div>
          )}
        </div>
      ))}
    </div>
  );
}

/* ---------------- помощь делом ---------------- */
function Services({ show }: { show: Show }) {
  const { canEdit } = useAuth();
  const q = useData(["services", show], async () => {
    let r = sb.from("service_offers").select("*, profiles!service_offers_user_id_fkey(name, phone)").order("created_at");
    if (show === "pending") r = r.eq("status", "pending");
    return must(await r.limit(200)) as ServiceOffer[];
  });
  const review = useAction((a: { id: string; decision: string }) => rpc("review_service_offer", { p_id: a.id, p_decision: a.decision, p_note: "" }), "Сохранено");
  if (q.isLoading) return <Loading />;
  if (!q.data?.length) return <Empty>Новых предложений нет</Empty>;
  return (
    <div className="list">
      {q.data.map((s) => (
        <div className="it" key={s.id}>
          <div className="tx">
            <h3>{L.skill[s.skill]} · {s.hours} ч в месяц <Pill tone={reviewTone(s.status)}>{L.review[s.status]}</Pill></h3>
            <p>{s.text}</p>
            <small className="mute"><Who p={s.profiles} /> · {dt(s.created_at)}</small>
          </div>
          {s.status === "pending" && canEdit && (
            <div className="acts">
              <Button small tone="ok" onClick={() => review.mutate({ id: s.id, decision: "approved" })}>Принять</Button>
              <Button small tone="bad" onClick={() => review.mutate({ id: s.id, decision: "rejected" })}>Отклонить</Button>
            </div>
          )}
        </div>
      ))}
    </div>
  );
}
