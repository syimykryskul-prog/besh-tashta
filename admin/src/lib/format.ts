import type { Category, ExpenseKind, IncomeMethod, ItemKind, LotStatus, MemberStatus, ReviewStatus, StaffRole } from "./types";

const nf = new Intl.NumberFormat("ru-RU");
export const som = (n: number | null | undefined) => `${nf.format(n ?? 0).replace(/\u00a0/g, " ")} сом`;
export const num = (n: number | null | undefined) => nf.format(n ?? 0).replace(/\u00a0/g, " ");

const TZ = "Asia/Bishkek";
export const dt = (s: string | null | undefined) =>
  s ? new Date(s).toLocaleString("ru-RU", { timeZone: TZ, day: "2-digit", month: "2-digit", year: "numeric", hour: "2-digit", minute: "2-digit" }) : "—";
export const d = (s: string | null | undefined) =>
  s ? new Date(s.length === 10 ? s + "T00:00:00+06:00" : s).toLocaleDateString("ru-RU", { timeZone: TZ }) : "—";

/** Сегодня по Бишкеку, YYYY-MM-DD. */
export function todayISO(offsetDays = 0): string {
  const t = new Date(Date.now() + offsetDays * 86400000);
  return t.toLocaleDateString("sv-SE", { timeZone: TZ });
}

/** Значение для <input type="datetime-local"> по Бишкеку и обратно. */
export const toLocalInput = (s: string | null | undefined) =>
  s ? new Date(s).toLocaleString("sv-SE", { timeZone: TZ }).slice(0, 16).replace(" ", "T") : "";
export const fromLocalInput = (v: string) => (v ? new Date(v + ":00+06:00").toISOString() : null);

export const phone = (p: string | null | undefined) => {
  if (!p) return "—";
  const m = p.match(/^996(\d{3})(\d{3})(\d{3})$/);
  return m ? `+996 ${m[1]} ${m[2]} ${m[3]}` : `+${p}`;
};

export const L = {
  role: { owner: "Владелец", editor: "Изменение", viewer: "Только просмотр" } as Record<StaffRole, string>,
  category: { treatment: "Лечение", housing: "Жильё", food: "Продукты", study: "Учёба" } as Record<Category, string>,
  status: { krasavchik: "Красавчик / Красавица", seitek: "Сейтек", semetei: "Семетей", manas: "Манас" } as Record<MemberStatus, string>,
  review: { pending: "На проверке", approved: "Одобрено", rejected: "Отклонено", need_info: "Ждём документы" } as Record<ReviewStatus, string>,
  method: { elqr: "ELQR", receipt: "Чек", items: "Вещи", auction: "Аукцион", monthly: "Ежемесячно", cash: "Наличные" } as Record<IncomeMethod, string>,
  expense: { payout: "Выплата по сбору", purchase: "Покупка", transport: "Транспорт", rent: "Аренда", salary: "Зарплата", bank_fee: "Комиссия банка", other: "Прочее" } as Record<ExpenseKind, string>,
  item: { clothes: "Одежда", shoes: "Обувь", food: "Продукты", medicine: "Лекарства", school: "Для школы", furniture: "Мебель", tech: "Техника", other: "Другое" } as Record<ItemKind, string>,
  lot: { active: "Идут торги", ended: "Ждёт оплаты", paid: "Оплачен", unpaid: "Не оплачен", cancelled: "Отменён" } as Record<LotStatus, string>,
  skill: { doctor: "Врач", lawyer: "Юрист", tutor: "Репетитор", driver: "Водитель", other: "Другое" } as Record<string, string>,
  complaint: { fraud: "Мошенничество", false_info: "Ложная информация", already_helped: "Уже помогли", other: "Другое" } as Record<string, string>,
  gender: { male: "Мужчина", female: "Женщина", company: "Компания" } as Record<string, string>,
};

export const fundStatusLabel = (f: { status: string; close_reason?: string | null; removed_reason?: string | null; under_review?: boolean }) =>
  f.status === "removed" ? (f.removed_reason === "complaints" ? "Удалён по жалобам" : "Удалён")
  : f.status === "closed" ? (f.close_reason === "goal_reached" ? "Собран" : "Закрыт админом")
  : f.under_review ? "На проверке" : "Активен";
