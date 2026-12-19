import 'package:excel/excel.dart' as xl;

import '../l10n/app_localizations.dart';
import 'models.dart';
import 'store.dart';

/// Фильтр «все сборы».
const kAllFunds = '*';

DateTime dayOf(DateTime t) => DateTime(t.year, t.month, t.day);

String dmy(DateTime t) =>
    '${t.day.toString().padLeft(2, '0')}.'
    '${t.month.toString().padLeft(2, '0')}.${t.year}';

String hm(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// Итоги одного дня.
class DayTotal {
  DayTotal(this.day);
  final DateTime day;
  int income = 0;
  int expense = 0;
  int count = 0;
  int get balance => income - expense;
}

/// Отчёт за период [from]–[to] (дни включительно).
class ReportData {
  ReportData(this.from, this.to, this.incomes, this.expenses);
  final DateTime from;
  final DateTime to;
  final List<Income> incomes;
  final List<Expense> expenses;

  int get totalIn => incomes.fold(0, (s, i) => s + i.amount);
  int get totalOut => expenses.fold(0, (s, e) => s + e.amount);
  int get balance => totalIn - totalOut;
  int get count => incomes.length + expenses.length;

  /// По дням, новые сверху; только дни с операциями.
  List<DayTotal> get byDay {
    final m = <DateTime, DayTotal>{};
    for (final i in incomes) {
      final d = m.putIfAbsent(dayOf(i.time), () => DayTotal(dayOf(i.time)));
      d.income += i.amount;
      d.count++;
    }
    for (final e in expenses) {
      final d = m.putIfAbsent(dayOf(e.time), () => DayTotal(dayOf(e.time)));
      d.expense += e.amount;
      d.count++;
    }
    return m.values.toList()..sort((a, b) => b.day.compareTo(a.day));
  }

  /// По сборам: (приход, расход). Ключ null — общий фонд.
  Map<String?, (int, int)> get byFund {
    final m = <String?, (int, int)>{};
    for (final i in incomes) {
      final v = m[i.fundraiserId] ?? (0, 0);
      m[i.fundraiserId] = (v.$1 + i.amount, v.$2);
    }
    for (final e in expenses) {
      final v = m[e.fundraiserId] ?? (0, 0);
      m[e.fundraiserId] = (v.$1, v.$2 + e.amount);
    }
    return m;
  }
}

/// Собрать отчёт из журнала поступлений и расходов.
ReportData buildReport(DateTime from, DateTime to, {String fund = kAllFunds}) {
  final a = dayOf(from);
  final b = dayOf(to).add(const Duration(days: 1));
  bool inRange(DateTime t) => !t.isBefore(a) && t.isBefore(b);
  bool fundOk(String? id) =>
      fund == kAllFunds || id == (fund.isEmpty ? null : fund);
  return ReportData(
    a,
    dayOf(to),
    [
      for (final i in Store.incomes.value)
        if (inRange(i.time) && fundOk(i.fundraiserId)) i,
    ],
    [
      for (final e in Store.expenses.value)
        if (inRange(e.time) && fundOk(e.fundraiserId)) e,
    ],
  );
}

String fundName(AppLocalizations l, String? id) {
  if (id == null) return l.generalFund;
  for (final f in [...Store.fundraisers.value, ...Store.removed.value]) {
    if (f.id == id) return f.name;
  }
  return id;
}

String methodLabel(AppLocalizations l, IncomeMethod m) => switch (m) {
  IncomeMethod.elqr => l.mElqr,
  IncomeMethod.receipt => l.mReceipt,
  IncomeMethod.items => l.mItems,
  IncomeMethod.auction => l.mAuction,
  IncomeMethod.monthly => l.mMonthly,
  IncomeMethod.cash => l.mCash,
};

String expenseLabel(AppLocalizations l, ExpenseKind k) => switch (k) {
  ExpenseKind.payout => l.expPayout,
  ExpenseKind.purchase => l.expPurchase,
  ExpenseKind.transport => l.expTransport,
  ExpenseKind.rent => l.expRent,
  ExpenseKind.salary => l.expSalary,
  ExpenseKind.bankFee => l.expBankFee,
  ExpenseKind.other => l.expOther,
};

/// Имя файла: beshtashta_2026-12-01_2026-12-09.xlsx
String excelFileName(ReportData r) {
  String iso(DateTime t) =>
      '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';
  return r.from == r.to
      ? 'beshtashta_${iso(r.from)}'
      : 'beshtashta_${iso(r.from)}_${iso(r.to)}';
}

/// Excel-файл (.xlsx): листы «По дням», «Приход», «Расход», «По сборам».
List<int> buildExcel(AppLocalizations l, ReportData r) {
  final book = xl.Excel.createExcel();
  final bold = xl.CellStyle(bold: true);
  final head = xl.CellStyle(
    bold: true,
    backgroundColorHex: xl.ExcelColor.fromHexString('#DCEBF8'),
  );
  xl.CellValue t(String s) => xl.TextCellValue(s);
  xl.CellValue n(int v) => xl.IntCellValue(v);
  xl.CellValue d(DateTime v) =>
      xl.DateCellValue(year: v.year, month: v.month, day: v.day);

  void sheet(
    String name,
    List<String> header,
    List<List<xl.CellValue?>> rows,
    List<xl.CellValue?>? total,
    List<double> widths,
  ) {
    final s = book[name];
    s.appendRow([t(l.xPeriod(dmy(r.from), dmy(r.to)))]);
    s.cell(xl.CellIndex.indexByString('A1')).cellStyle = bold;
    s.appendRow([]);
    s.appendRow([for (final h in header) t(h)]);
    for (var c = 0; c < header.length; c++) {
      s
              .cell(xl.CellIndex.indexByColumnRow(columnIndex: c, rowIndex: 2))
              .cellStyle =
          head;
    }
    for (final row in rows) {
      s.appendRow(row);
    }
    if (total != null) {
      s.appendRow(total);
      for (var c = 0; c < total.length; c++) {
        s
                .cell(
                  xl.CellIndex.indexByColumnRow(
                    columnIndex: c,
                    rowIndex: s.maxRows - 1,
                  ),
                )
                .cellStyle =
            bold;
      }
    }
    for (var c = 0; c < widths.length; c++) {
      s.setColumnWidth(c, widths[c]);
    }
  }

  final days = r.byDay;
  sheet(
    l.xSheetDays,
    [l.xDate, l.incomeLabel, l.expenseLabel, l.balanceLabel, l.xCount],
    [
      for (final x in days)
        [d(x.day), n(x.income), n(x.expense), n(x.balance), n(x.count)],
    ],
    [t(l.xTotal), n(r.totalIn), n(r.totalOut), n(r.balance), n(r.count)],
    [14, 14, 14, 14, 12],
  );
  sheet(
    l.incomeLabel,
    [l.xDate, l.xTime, l.xFund, l.xWho, l.xMethod, l.xSum],
    [
      for (final i in r.incomes)
        [
          d(i.time),
          t(hm(i.time)),
          t(fundName(l, i.fundraiserId)),
          t(i.donor),
          t(methodLabel(l, i.method)),
          n(i.amount),
        ],
    ],
    [t(l.xTotal), null, null, null, null, n(r.totalIn)],
    [12, 8, 28, 26, 18, 14],
  );
  sheet(
    l.expenseLabel,
    [l.xDate, l.expenseKind, l.xFund, l.expenseNote, l.xAddedBy, l.xSum],
    [
      for (final e in r.expenses)
        [
          d(e.time),
          t(expenseLabel(l, e.kind)),
          t(e.fundraiserId == null ? '—' : fundName(l, e.fundraiserId)),
          t(e.note),
          t(e.addedBy),
          n(e.amount),
        ],
    ],
    [t(l.xTotal), null, null, null, null, n(r.totalOut)],
    [12, 22, 26, 34, 16, 14],
  );
  final funds = r.byFund;
  sheet(
    l.xSheetFunds,
    [l.xFund, l.incomeLabel, l.expenseLabel, l.balanceLabel],
    [
      for (final e in funds.entries)
        [
          t(fundName(l, e.key)),
          n(e.value.$1),
          n(e.value.$2),
          n(e.value.$1 - e.value.$2),
        ],
    ],
    [t(l.xTotal), n(r.totalIn), n(r.totalOut), n(r.balance)],
    [30, 14, 14, 14],
  );
  book.setDefaultSheet(l.xSheetDays);
  book.delete('Sheet1');
  return book.encode()!;
}
