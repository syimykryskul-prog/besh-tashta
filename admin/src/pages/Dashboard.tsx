import { Link } from "react-router-dom";
import { useAuth } from "../lib/auth";
import { rpc, useData } from "../lib/api";
import { fundStatusLabel, num, som } from "../lib/format";
import type { QueueCounts } from "../lib/types";
import { Card, ErrorBox, Header, Loading, Pill, Progress, Stat } from "../components/ui";

type Dash = {
  collected_month: number; collected_prev_month: number; online_share_month: number | null; expenses_month: number;
  collected_total: number; expenses_total: number; moved_to_fund_total: number;
  active_fundraisers: number; closed_fundraisers: number; users_total: number; new_users_month: number;
  donors_month: number; active_subscriptions: number; queue: QueueCounts;
  monthly: { month: string; income: number; expense: number }[];
  fundraisers: { id: string; title: string; status: string; goal: number; collected: number; paid_out: number; donors_count: number; complaints_count: number; under_review: boolean; urgent: boolean }[];
};

const MONTHS = ["янв", "фев", "мар", "апр", "май", "июн", "июл", "авг", "сен", "окт", "ноя", "дек"];

export function Dashboard() {
  const { me } = useAuth();
  const q = useData(["dash"], () => rpc<Dash>("admin_dashboard"));
  if (q.isLoading) return <Loading />;
  if (q.error) return <ErrorBox error={q.error} />;
  const x = q.data!;
  const diff = x.collected_prev_month ? Math.round((x.collected_month / x.collected_prev_month - 1) * 100) : null;
  const waiting = x.queue.applications + x.queue.payout_details + x.queue.receipts + x.queue.volunteers + x.queue.items + x.queue.services;
  const max = Math.max(1, ...x.monthly.map((m) => Math.max(m.income, m.expense)));

  return (
    <>
      <Header title={`Салам, ${(me?.name || "").split(" ")[0] || "коллега"}`} sub="Что происходит в фонде сейчас" />
      <div className="kpis">
        <Stat hero label="Собрано в этом месяце" value={som(x.collected_month)}
          sub={diff == null ? "—" : `${diff >= 0 ? "+" : ""}${diff}% к прошлому месяцу`} />
        <Stat label="Активные сборы" value={x.active_fundraisers} sub={`закрыто: ${x.closed_fundraisers}`} />
        <Stat label="Онлайн (ELQR)" value={x.online_share_month == null ? "—" : `${x.online_share_month}%`} sub="остальное — чеки, вещи, наличные" />
        <Stat label="Новых участников" value={num(x.new_users_month)} sub={`всего ${num(x.users_total)}`} />
        <Stat label="Ждут проверки" value={waiting} sub={<Link to="/review">Проверить →</Link>} />
        <Stat label="Сборы на проверке по жалобам" value={x.queue.complaints} sub={<Link to="/complaints">Открыть →</Link>} />
        <Stat label="Расходы в этом месяце" value={som(x.expenses_month)} sub={`благотворителей: ${x.donors_month}`} />
        <Stat label="Передано в фонд (удалённые сборы)" value={som(x.moved_to_fund_total)} sub={`подписок: ${x.active_subscriptions}`} />
      </div>
      <div className="two">
        <Card title="Приход и расход по месяцам">
          <div className="chart" role="img" aria-label="Приход и расход за 6 месяцев">
            {x.monthly.map((m) => (
              <div key={m.month}>
                <strong>{Math.round(m.income / 1000)}k</strong>
                <div className="bars">
                  <i style={{ height: `${(m.income / max) * 100}%` }} title={`Приход ${som(m.income)}`} />
                  <i className="out" style={{ height: `${(m.expense / max) * 100}%` }} title={`Расход ${som(m.expense)}`} />
                </div>
                <em>{MONTHS[Number(m.month.slice(5)) - 1]}</em>
              </div>
            ))}
          </div>
          <div className="legend"><span><i /> приход</span><span><i className="out" /> расход</span></div>
        </Card>
        <Card title="Сборы" actions={<Link to="/fundraisers">Все →</Link>}>
          <div className="scroll"><table>
            <thead><tr><th>Сбор</th><th className="n">Собрано</th><th className="n">Выплачено</th><th>Статус</th></tr></thead>
            <tbody>
              {x.fundraisers.map((f) => (
                <tr key={f.id}>
                  <td><Link to={`/fundraisers/${f.id}`}>{f.title}</Link><Progress value={f.collected} goal={f.goal} /></td>
                  <td className="n">{som(f.collected)}<small className="mute"> из {num(f.goal)}</small></td>
                  <td className="n">{som(f.paid_out)}</td>
                  <td><Pill tone={f.under_review ? "bad" : f.status === "active" ? "info" : "ok"}>{fundStatusLabel(f)}</Pill></td>
                </tr>
              ))}
            </tbody>
          </table></div>
        </Card>
      </div>
    </>
  );
}
