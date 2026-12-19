import writeXlsxFile from "write-excel-file";
import type { ReportRow } from "./types";
import { L } from "./format";

const methodName = (r: ReportRow) =>
  r.op === "in" ? (L.method as Record<string, string>)[r.method] ?? r.method : (L.expense as Record<string, string>)[r.method] ?? r.method;

/** Отчёт за период: лист операций, лист по дням, лист по сборам. */
export async function exportReport(rows: ReportRow[], from: string, to: string) {
  const H = (v: string) => ({ value: v, fontWeight: "bold" as const });
  const ops = [
    [H("Дата"), H("Время"), H("Тип"), H("Кто / за что"), H("Способ / вид"), H("Сбор"), H("Приход"), H("Расход"), H("Добавил")],
    ...rows.map((r) => {
      const t = new Date(r.at);
      return [
        { value: r.day }, { value: t.toLocaleTimeString("ru-RU", { timeZone: "Asia/Bishkek", hour: "2-digit", minute: "2-digit" }) },
        { value: r.op === "in" ? "Приход" : "Расход" }, { value: r.title }, { value: methodName(r) },
        { value: r.fundraiser_title ?? "Общий фонд" },
        { type: Number, value: r.op === "in" ? r.amount : 0 }, { type: Number, value: r.op === "out" ? r.amount : 0 },
        { value: r.by_name ?? "" },
      ];
    }),
  ];

  const days = new Map<string, [number, number, number]>();
  const funds = new Map<string, [number, number]>();
  for (const r of rows) {
    const dd = days.get(r.day) ?? [0, 0, 0];
    if (r.op === "in") dd[0] += r.amount; else dd[1] += r.amount;
    dd[2]++; days.set(r.day, dd);
    const k = r.fundraiser_title ?? "Общий фонд";
    const ff = funds.get(k) ?? [0, 0];
    if (r.op === "in") ff[0] += r.amount; else ff[1] += r.amount;
    funds.set(k, ff);
  }
  const byDay = [
    [H("День"), H("Приход"), H("Расход"), H("Остаток"), H("Операций")],
    ...[...days].sort((a, b) => b[0].localeCompare(a[0])).map(([day, [i, o, c]]) => [
      { value: day }, { type: Number, value: i }, { type: Number, value: o }, { type: Number, value: i - o }, { type: Number, value: c },
    ]),
  ];
  const byFund = [
    [H("Сбор"), H("Приход"), H("Расход"), H("Остаток")],
    ...[...funds].map(([k, [i, o]]) => [{ value: k }, { type: Number, value: i }, { type: Number, value: o }, { type: Number, value: i - o }]),
  ];

  await writeXlsxFile([ops, byDay, byFund] as never, {
    sheets: ["Операции", "По дням", "По сборам"],
    fileName: `beshtashta_${from}_${to}.xlsx`,
  });
}
