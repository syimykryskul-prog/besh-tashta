import { NavLink, Outlet } from "react-router-dom";
import { useAuth } from "../lib/auth";
import { useData, rpc } from "../lib/api";
import { L, phone } from "../lib/format";
import type { QueueCounts } from "../lib/types";

const NAV: { to: string; label: string; owner?: boolean; badge?: (q: QueueCounts) => number }[] = [
  { to: "/", label: "Дашборд" },
  { to: "/review", label: "Проверка", badge: (q) => q.applications + q.payout_details + q.receipts + q.volunteers + q.items + q.services },
  { to: "/fundraisers", label: "Сборы" },
  { to: "/finance", label: "Отчёты и деньги" },
  { to: "/users", label: "Пользователи" },
  { to: "/complaints", label: "Жалобы", badge: (q) => q.complaints },
  { to: "/auction", label: "Аукцион", badge: (q) => q.unpaid_lots },
  { to: "/news", label: "Новости и рассылки" },
  { to: "/partners", label: "Партнёры и пункты" },
  { to: "/staff", label: "Сотрудники", owner: true },
  { to: "/settings", label: "Настройки" },
  { to: "/audit", label: "Журнал действий" },
];

export function Layout() {
  const { me, isOwner, signOut } = useAuth();
  const q = useData(["queue"], () => rpc<QueueCounts>("admin_queue_counts"));
  return (
    <div className="app">
      <aside>
        <a className="logo" href="/"><img src="/logo_white.png" alt="" /><span>Беш Ташта</span></a>
        <nav>
          {NAV.filter((n) => !n.owner || isOwner).map((n) => {
            const c = q.data && n.badge ? n.badge(q.data) : 0;
            return (
              <NavLink key={n.to} to={n.to} end={n.to === "/"} className="nb">
                <span>{n.label}</span>{c > 0 && <span className="cnt">{c}</span>}
              </NavLink>
            );
          })}
        </nav>
        <div className="me">
          <b>{me?.name || "Сотрудник"}</b>
          <small>{phone(me?.phone)} · {me?.staff_role ? L.role[me.staff_role] : ""}</small>
          <button className="link" onClick={signOut}>Выйти</button>
        </div>
      </aside>
      <main>
        {me?.staff_role === "viewer" && <div className="banner info">Доступ «только просмотр»: менять данные нельзя.</div>}
        <Outlet />
      </main>
    </div>
  );
}
