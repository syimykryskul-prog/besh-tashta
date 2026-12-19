import { useState } from "react";
import { useSearchParams } from "react-router-dom";
import { sb } from "../lib/supabase";
import { must, rpc, useAction, useData } from "../lib/api";
import { useAuth } from "../lib/auth";
import { dt, L, num, phone, som } from "../lib/format";
import type { Donation, MemberStatus, Profile } from "../lib/types";
import { Button, Card, Empty, Header, Loading, Modal, Pill, Stat, Tabs, useForm } from "../components/ui";

type Filter = "all" | "warned" | "blocked" | "company" | "needy" | "volunteer";

export function Users() {
  const [params, setParams] = useSearchParams();
  const [filter, setFilter] = useState<Filter>("all");
  const [q, setQ] = useState("");
  const [page, setPage] = useState(0);
  const PAGE = 50;

  const list = useData(["users", filter, q, page], async () => {
    let r = sb.from("profiles").select("*, staff!staff_user_id_fkey(role)", { count: "exact" });
    if (filter === "warned") r = r.gt("warnings", 0).eq("blocked", false);
    if (filter === "blocked") r = r.eq("blocked", true);
    if (filter === "company") r = r.eq("gender", "company");
    if (filter === "needy") r = r.eq("is_needy", true);
    if (filter === "volunteer") r = r.eq("is_volunteer", true);
    const s = q.trim();
    if (s) {
      const digits = s.replace(/\D/g, "");
      const safe = s.replace(/[,()*%]/g, " ");
      r = digits.length >= 3 ? r.or(`phone.ilike.*${digits}*,name.ilike.*${safe}*`) : r.or(`name.ilike.*${safe}*,nickname.ilike.*${safe}*,inn.ilike.*${safe}*`);
    }
    const res = await r.order("created_at", { ascending: false }).range(page * PAGE, page * PAGE + PAGE - 1);
    if (res.error) throw res.error;
    return { rows: res.data as Profile[], count: res.count ?? 0 };
  });

  const openId = params.get("id");
  return (
    <>
      <Header title="Пользователи" sub="Поиск по имени, номеру или ИНН; предупреждения и блокировка" />
      <div className="toolbar">
        <Tabs<Filter> value={filter} onChange={(f) => { setFilter(f); setPage(0); }} items={[
          { value: "all", label: "Все" }, { value: "warned", label: "С предупреждениями" }, { value: "blocked", label: "Заблокированы" },
          { value: "company", label: "Компании" }, { value: "needy", label: "Нуждающиеся" }, { value: "volunteer", label: "Волонтёры" },
        ]} />
        <input type="search" placeholder="Имя, +996…, ИНН" value={q} onChange={(e) => { setQ(e.target.value); setPage(0); }} />
      </div>
      {list.isLoading ? <Loading /> : !list.data?.rows.length ? <Empty>Никого не нашли</Empty> : (
        <Card>
          <div className="scroll"><table>
            <thead><tr><th>Имя</th><th>Телефон</th><th>Город</th><th className="n">Помог</th><th>Статус</th><th>Модерация</th><th /></tr></thead>
            <tbody>{list.data.rows.map((p) => (
              <tr key={p.id}>
                <td><b>{p.name || "—"}</b>{p.nickname && <small className="mute"> · {p.nickname}</small>}
                  {p.staff && <> <Pill tone="info">{L.role[p.staff.role]}</Pill></>}
                  {p.gender === "company" && <> <Pill tone="mute">компания</Pill></>}</td>
                <td>{phone(p.phone)}</td><td>{p.city}</td>
                <td className="n">{som(p.total_donated)}</td>
                <td><StatusBadge total={p.total_donated} /></td>
                <td>{p.blocked ? <Pill tone="bad">заблокирован</Pill> : p.warnings ? <Pill tone="warn">{p.warnings} предупр.</Pill> : <span className="mute">—</span>}</td>
                <td className="n"><Button small onClick={() => setParams({ id: p.id })}>Открыть</Button></td>
              </tr>
            ))}</tbody>
          </table></div>
          <div className="row between">
            <small className="mute">Всего: {num(list.data.count)}</small>
            <div className="row">
              <Button small disabled={page === 0} onClick={() => setPage(page - 1)}>←</Button>
              <Button small disabled={(page + 1) * PAGE >= list.data.count} onClick={() => setPage(page + 1)}>→</Button>
            </div>
          </div>
        </Card>
      )}
      {openId && <UserCard id={openId} onClose={() => setParams({})} />}
    </>
  );
}

/** Статус по порогам из настроек (строго «больше», как на сервере). */
function StatusBadge({ total }: { total: number }) {
  const q = useData(["settings"], async () => must(await sb.from("settings").select("key, value")) as { key: string; value: unknown }[]);
  const t = q.data?.find((x) => x.key === "donor_thresholds")?.value as Record<string, number> | undefined;
  if (!t) return null;
  const s: MemberStatus = total > t.manas ? "manas" : total > t.semetei ? "semetei" : total > t.seitek ? "seitek" : "krasavchik";
  return <span>{L.status[s]}</span>;
}

function UserCard({ id, onClose }: { id: string; onClose: () => void }) {
  const { canEdit, isOwner, me } = useAuth();
  const form = useForm();
  const [tab, setTab] = useState<"donations" | "moderation" | "activity">("donations");
  const p = useData(["user", id], async () => must(await sb.from("profiles").select("*, staff!staff_user_id_fkey(role)").eq("id", id).single()) as Profile);
  const don = useData(["user-don", id], async () => must(await sb.from("donations").select("*, fundraisers(title)").eq("user_id", id).order("created_at", { ascending: false }).limit(100)) as Donation[]);
  const mod = useData(["user-mod", id], async () => must(await sb.from("moderation_events").select("*").eq("user_id", id).order("created_at", { ascending: false })) as
    { id: string; action: string; reason: string; warnings_after: number; created_at: string }[]);
  const act = useData(["user-act", id], async () => {
    const [c, cm, a] = await Promise.all([
      sb.from("comments").select("id, text, created_at, deleted_at, fundraisers(title)").eq("user_id", id).order("created_at", { ascending: false }).limit(30),
      sb.from("complaints").select("id, reason, created_at, fundraisers(title)").eq("user_id", id).order("created_at", { ascending: false }).limit(30),
      sb.from("applications").select("id, full_name, status, created_at").eq("user_id", id),
    ]);
    return { comments: (c.data ?? []) as unknown as { id: string; text: string; created_at: string; deleted_at: string | null; fundraisers: { title: string } | null }[],
      complaints: (cm.data ?? []) as unknown as { id: string; reason: string; created_at: string; fundraisers: { title: string } | null }[],
      applications: (a.data ?? []) as { id: string; full_name: string; status: string; created_at: string }[] };
  });

  const warn = useAction((reason: string) => rpc<{ warnings: number; blocked: boolean }>("warn_user", { p_user: id, p_reason: reason }), "Готово");
  const block = useAction((reason: string) => rpc("block_user", { p_user: id, p_reason: reason }), "Пользователь заблокирован");
  const unblock = useAction(() => rpc("unblock_user", { p_user: id, p_reason: "" }), "Разблокирован");

  if (!p.data) return <Modal title="Пользователь" onClose={onClose}><Loading /></Modal>;
  const u = p.data;
  const canModerate = canEdit && u.id !== me?.id && u.staff?.role !== "owner" && (!u.staff || isOwner);

  return (
    <Modal title={u.name || phone(u.phone)} onClose={onClose} wide>
      {form.node}
      <p className="mute">{phone(u.phone)} · {u.city || "город не указан"} · {L.gender[u.gender]} · с {dt(u.created_at)}
        {u.inn && ` · ИНН ${u.inn}`}{u.contact_person && ` · контакт: ${u.contact_person}`}</p>
      {u.about && <p>{u.about}</p>}
      {u.blocked && <div className="banner bad">Заблокирован {dt(u.blocked_at)}. {u.blocked_reason}</div>}
      <div className="kpis">
        <Stat label="Помог всего" value={som(u.total_donated)} />
        <Stat label="Лепёшки" value={`${num(Math.floor(u.total_donated / 100) - u.nan_spent)}`} sub={`потрачено ${u.nan_spent}`} />
        <Stat label="Проекты волонтёра" value={u.volunteer_projects} />
        <Stat label="Предупреждения" value={`${u.warnings} из 2`} />
      </div>
      {canModerate && (
        <div className="row">
          {!u.blocked && <Button tone="ghost" onClick={() => form.open({
            title: `Предупреждение: ${u.name}`, submit: "Предупредить",
            fields: [{ name: "reason", label: "Причина (увидит пользователь)", type: "textarea", required: true,
              hint: u.warnings >= 2 ? "Предупреждений уже 2 — это нарушение заблокирует аккаунт." : `Будет ${u.warnings + 1} из 2. После двух — блокировка.` }],
            onSubmit: (v) => warn.mutateAsync(String(v.reason)),
          })}>Предупредить</Button>}
          {!u.blocked && <Button tone="bad" onClick={() => form.open({
            title: `Заблокировать ${u.name}?`, submit: "Заблокировать", tone: "bad",
            fields: [{ name: "reason", label: "Причина", type: "textarea", required: true, hint: "Сразу, без предупреждений. Пользователь сможет только смотреть." }],
            onSubmit: (v) => block.mutateAsync(String(v.reason)),
          })}>Заблокировать сразу</Button>}
          {u.blocked && <Button tone="ok" onClick={() => unblock.mutate()}>Разблокировать (сбросить предупреждения)</Button>}
        </div>
      )}
      <Tabs value={tab} onChange={setTab} items={[{ value: "donations", label: "Помощь" }, { value: "moderation", label: "Модерация" }, { value: "activity", label: "Активность" }]} />
      {tab === "donations" && (!don.data?.length ? <Empty>Пожертвований нет</Empty> : (
        <table><tbody>{don.data.map((x) => (
          <tr key={x.id}><td>{dt(x.confirmed_at ?? x.created_at)}</td><td>{x.fundraisers?.title ?? "Общий фонд"}</td><td>{L.method[x.method]}{x.anonymous && " · анонимно"}</td>
            <td className="n">{som(x.amount)}</td><td><Pill tone={x.status === "confirmed" ? "ok" : x.status === "pending" ? "info" : "bad"}>{x.status}</Pill></td></tr>
        ))}</tbody></table>
      ))}
      {tab === "moderation" && (!mod.data?.length ? <Empty>Нарушений не было</Empty> : (
        <table><tbody>{mod.data.map((m) => (
          <tr key={m.id}><td>{dt(m.created_at)}</td>
            <td><Pill tone={m.action === "unblock" ? "ok" : m.action === "block" ? "bad" : "warn"}>{m.action === "warn" ? `предупреждение ${m.warnings_after}` : m.action === "block" ? "блокировка" : "разблокировка"}</Pill></td>
            <td>{m.reason}</td></tr>
        ))}</tbody></table>
      ))}
      {tab === "activity" && act.data && (
        <div className="col">
          <h4>Комментарии</h4>
          {act.data.comments.length ? act.data.comments.map((c) => <p key={c.id} className={c.deleted_at ? "dim" : ""}>«{c.text}» <small className="mute">— {c.fundraisers?.title}, {dt(c.created_at)}{c.deleted_at && ", удалён"}</small></p>) : <small className="mute">Нет</small>}
          <h4>Жалобы</h4>
          {act.data.complaints.length ? act.data.complaints.map((c) => <p key={c.id}>{L.complaint[c.reason]} <small className="mute">— {c.fundraisers?.title}, {dt(c.created_at)}</small></p>) : <small className="mute">Нет</small>}
          <h4>Заявки</h4>
          {act.data.applications.length ? act.data.applications.map((a) => <p key={a.id}>{a.full_name} <small className="mute">— {L.review[a.status as "pending"]}, {dt(a.created_at)}</small></p>) : <small className="mute">Нет</small>}
        </div>
      )}
    </Modal>
  );
}
