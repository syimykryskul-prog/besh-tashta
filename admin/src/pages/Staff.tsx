import { useState } from "react";
import { sb } from "../lib/supabase";
import { must, rpc, useAction, useData } from "../lib/api";
import { useAuth } from "../lib/auth";
import { dt, L, phone } from "../lib/format";
import type { StaffRole } from "../lib/types";
import { Button, Card, Empty, Header, Loading } from "../components/ui";

type Row = { user_id: string; role: StaffRole; created_at: string; profiles: { name: string; phone: string | null } | null };
type Found = { id: string; phone: string; name: string; city: string; blocked: boolean; staff_role: StaffRole | null };

/** Сотрудники (только владелец): выдать доступ по номеру, сменить права, снять доступ. */
export function Staff() {
  const { me, isOwner } = useAuth();
  const [num, setNum] = useState("");
  const [found, setFound] = useState<Found[] | null>(null);
  const q = useData(["staff"], async () => must(await sb.from("staff").select("user_id, role, created_at, profiles!staff_user_id_fkey(name, phone)").order("created_at")) as unknown as Row[]);
  const search = useAction(async () => setFound(await rpc<Found[]>("find_user_by_phone", { p_phone: num })));
  const set = useAction((a: { id: string; role: StaffRole }) => rpc("set_staff", { p_user: a.id, p_role: a.role }), "Доступ обновлён");
  const remove = useAction((id: string) => rpc("remove_staff", { p_user: id }), "Доступ снят");

  if (!isOwner) return <Empty>Раздел только для владельца</Empty>;
  return (
    <>
      <Header title="Сотрудники" sub="Владелец — всё; «изменение» — работа с заявками, сборами и деньгами; «только просмотр» — бухгалтер, наблюдатель." />
      <Card title="Выдать доступ">
        <form className="row" onSubmit={(e) => { e.preventDefault(); search.mutate(); }}>
          <input placeholder="+996 700 000 001" value={num} onChange={(e) => setNum(e.target.value)} aria-label="Номер телефона" />
          <Button tone="primary" disabled={num.replace(/\D/g, "").length < 9}>Найти</Button>
        </form>
        {found && (found.length === 0 ? <p className="mute">Пользователь с таким номером ещё не входил в приложение. Пусть сначала войдёт по SMS.</p> : found.map((u) => (
          <div className="row between" key={u.id}>
            <span><b>{u.name || "Без имени"}</b> · {phone(u.phone)} · {u.city} {u.staff_role && `· уже: ${L.role[u.staff_role]}`}{u.blocked && " · заблокирован"}</span>
            <div className="row">{(["editor", "viewer", "owner"] as StaffRole[]).map((r) => (
              <Button key={r} small disabled={u.blocked || u.staff_role === r} onClick={() => set.mutate({ id: u.id, role: r })}>{L.role[r]}</Button>
            ))}</div>
          </div>
        )))}
      </Card>
      <Card title="Доступ сейчас">
        {q.isLoading ? <Loading /> : (
          <table><tbody>{q.data?.map((s) => (
            <tr key={s.user_id}>
              <td><b>{s.profiles?.name}</b> <small className="mute">{phone(s.profiles?.phone)}</small></td>
              <td><select value={s.role} disabled={s.user_id === me?.id} onChange={(e) => set.mutate({ id: s.user_id, role: e.target.value as StaffRole })} aria-label="Права">
                {(["owner", "editor", "viewer"] as StaffRole[]).map((r) => <option key={r} value={r}>{L.role[r]}</option>)}
              </select></td>
              <td className="mute">с {dt(s.created_at)}</td>
              <td className="n">{s.user_id !== me?.id && <Button small tone="bad" onClick={() => confirm(`Снять доступ у ${s.profiles?.name}?`) && remove.mutate(s.user_id)}>Снять доступ</Button>}</td>
            </tr>
          ))}</tbody></table>
        )}
      </Card>
    </>
  );
}
