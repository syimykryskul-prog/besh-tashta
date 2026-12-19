import 'dart:typed_data';

import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/models.dart';
import '../data/repo.dart';
import '../data/reports.dart';
import '../data/session.dart';
import '../data/store.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/v2.dart';

enum _Quick { today, yesterday, week, month, custom }

/// Кабинет админа → Отчёты по дням: фильтр по датам и сбору, выгрузка в Excel.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  /// Для тестов: подменить сохранение файла.
  static Future<void> Function(String name, Uint8List bytes)? saver;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  late DateTime _from;
  late DateTime _to;
  _Quick _quick = _Quick.week;
  String _fund = kAllFunds;
  DateTime? _open;

  @override
  void initState() {
    super.initState();
    _setQuick(_Quick.week);
  }

  void _setQuick(_Quick q) {
    final today = dayOf(DateTime.now());
    _quick = q;
    switch (q) {
      case _Quick.today:
        _from = _to = today;
      case _Quick.yesterday:
        _from = _to = today.subtract(const Duration(days: 1));
      case _Quick.week:
        _from = today.subtract(const Duration(days: 6));
        _to = today;
      case _Quick.month:
        _from = today.subtract(const Duration(days: 29));
        _to = today;
      case _Quick.custom:
        break;
    }
  }

  Future<void> _pickDay() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _to,
      firstDate: DateTime(2025),
      lastDate: DateTime.now(),
    );
    if (d != null) {
      setState(() {
        _quick = _Quick.custom;
        _from = _to = dayOf(d);
      });
    }
  }

  Future<void> _pickRange() async {
    final r = await showDateRangePicker(
      context: context,
      initialDateRange: DateTimeRange(start: _from, end: _to),
      firstDate: DateTime(2025),
      lastDate: DateTime.now(),
    );
    if (r != null) {
      setState(() {
        _quick = _Quick.custom;
        _from = dayOf(r.start);
        _to = dayOf(r.end);
      });
    }
  }

  Future<void> _export(AppLocalizations l, ReportData r) async {
    final messenger = ScaffoldMessenger.of(context);
    final bytes = Uint8List.fromList(buildExcel(l, r));
    final name = excelFileName(r);
    final saver = ReportsScreen.saver;
    if (saver != null) {
      await saver(name, bytes);
    } else {
      await FileSaver.instance.saveFile(
        name: name,
        bytes: bytes,
        fileExtension: 'xlsx',
        mimeType: MimeType.microsoftExcel,
      );
    }
    messenger.showSnackBar(SnackBar(content: Text(l.excelSaved('$name.xlsx'))));
  }

  bool get _canEdit {
    final r = Session.adminRole;
    return r != null && r != AdminRole.viewer;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: Listenable.merge([Store.incomes, Store.expenses]),
      builder: (context, _) {
        final r = buildReport(_from, _to, fund: _fund);
        final days = r.byDay;
        Widget chip(_Quick q, String label) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ChoiceChip(
            key: Key('q_${q.name}'),
            label: Text(label),
            selected: _quick == q,
            showCheckmark: false,
            onSelected: (_) => setState(() => _setQuick(q)),
          ),
        );
        return Scaffold(
          appBar: AppBar(title: Text(l.reportsByDay)),
          floatingActionButton: _canEdit
              ? FloatingActionButton.extended(
                  key: const Key('addExpense'),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
                  ),
                  icon: const Icon(Icons.remove_circle_outline),
                  label: Text(l.addExpense),
                )
              : null,
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    chip(_Quick.today, l.periodToday),
                    chip(_Quick.yesterday, l.periodYesterday),
                    chip(_Quick.week, l.period7),
                    chip(_Quick.month, l.period30),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('pickDay'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 44),
                      ),
                      onPressed: _pickDay,
                      icon: const Icon(Icons.today, size: 18),
                      label: FittedBox(child: Text(l.pickDay)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('pickRange'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 44),
                      ),
                      onPressed: _pickRange,
                      icon: const Icon(Icons.date_range, size: 18),
                      label: FittedBox(child: Text(l.pickRange)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                key: const Key('fundFilter'),
                initialValue: _fund,
                isExpanded: true,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.filter_list),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                items: [
                  DropdownMenuItem(
                    value: kAllFunds,
                    child: Text(l.allFundraisers),
                  ),
                  DropdownMenuItem(value: '', child: Text(l.generalFund)),
                  for (final f in Store.fundraisers.value)
                    DropdownMenuItem(value: f.id, child: Text(f.name)),
                ],
                onChanged: (v) => setState(() => _fund = v ?? kAllFunds),
              ),
              const SizedBox(height: 14),
              SoftCard(
                gradient: heroGradient,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _from == _to ? dmy(_from) : '${dmy(_from)} — ${dmy(_to)}',
                      key: const Key('periodLabel'),
                      style: const TextStyle(
                        color: Color(0xE6FFFFFF),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _total(l.incomeLabel, '+${fmt(r.totalIn)}'),
                        _total(l.expenseLabel, '−${fmt(r.totalOut)}'),
                        _total(l.balanceLabel, fmt(r.balance)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l.operationsCount(r.count),
                      style: const TextStyle(color: Color(0xD9FFFFFF)),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        key: const Key('exportExcel'),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: V2.deep,
                        ),
                        onPressed: r.count == 0 ? null : () => _export(l, r),
                        icon: const Icon(Icons.grid_on),
                        label: Text(l.exportExcel),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (days.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(child: Text(l.noOperations)),
                ),
              for (final d in days) ...[
                _dayCard(context, l, d, r),
                const SizedBox(height: 10),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _total(String label, String value) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          child: Text(value, style: numberStyle(18, color: Colors.white)),
        ),
        Text(
          label,
          style: const TextStyle(color: Color(0xD9FFFFFF), fontSize: 12),
        ),
      ],
    ),
  );

  Widget _dayCard(
    BuildContext context,
    AppLocalizations l,
    DayTotal d,
    ReportData r,
  ) {
    final open = _open == d.day;
    final ins = r.incomes.where((i) => dayOf(i.time) == d.day).toList();
    final outs = r.expenses.where((e) => dayOf(e.time) == d.day).toList();
    return SoftCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          ListTile(
            key: Key('day_${dmy(d.day)}'),
            onTap: () => setState(() => _open = open ? null : d.day),
            title: Text(
              dmy(d.day),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            subtitle: Text(l.operationsCount(d.count)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '+${fmt(d.income)}',
                      style: TextStyle(
                        color: AppColors.success,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (d.expense > 0)
                      Text(
                        '−${fmt(d.expense)}',
                        style: TextStyle(
                          color: AppColors.urgent,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                  ],
                ),
                Icon(open ? Icons.expand_less : Icons.expand_more),
              ],
            ),
          ),
          if (open) ...[
            Divider(height: 1, color: AppColors.line),
            for (final i in ins)
              ListTile(
                dense: true,
                leading: Icon(Icons.south_west, color: AppColors.success),
                title: Text(i.donor),
                subtitle: Text(
                  '${hm(i.time)} · ${methodLabel(l, i.method)} · '
                  '${fundName(l, i.fundraiserId)}',
                ),
                trailing: Text(
                  '+${fmt(i.amount)}',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            for (final e in outs)
              ListTile(
                dense: true,
                leading: Icon(Icons.north_east, color: AppColors.urgent),
                title: Text(e.note),
                subtitle: Text(
                  '${expenseLabel(l, e.kind)}'
                  '${e.fundraiserId == null ? '' : ' · ${fundName(l, e.fundraiserId)}'}'
                  '${e.receipts > 0 ? ' · ${l.receiptsN(e.receipts)}' : ''}',
                ),
                trailing: Text(
                  '−${fmt(e.amount)}',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// Администратор добавляет расход: выплату по сбору или прочий расход.
class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  ExpenseKind _kind = ExpenseKind.other;
  DateTime _date = dayOf(DateTime.now());
  String? _fund;
  int _receipts = 0;
  final List<PickedFile> _files = [];
  bool _busy = false;
  int get _receiptCount => Repo.remote ? _files.length : _receipts;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  bool get _valid =>
      (int.tryParse(_amount.text) ?? 0) > 0 && _note.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    InputDecoration deco(String label) => InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l.addExpense)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          DropdownButtonFormField<ExpenseKind>(
            key: const Key('expenseKind'),
            initialValue: _kind,
            isExpanded: true,
            decoration: deco(l.expenseKind),
            items: [
              for (final k in ExpenseKind.values)
                DropdownMenuItem(value: k, child: Text(expenseLabel(l, k))),
            ],
            onChanged: (v) => setState(() => _kind = v ?? ExpenseKind.other),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('expenseAmount'),
            controller: _amount,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (_) => setState(() {}),
            decoration: deco(l.expenseAmount),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('expenseNote'),
            controller: _note,
            onChanged: (_) => setState(() {}),
            decoration: deco(l.expenseNote),
          ),
          const SizedBox(height: 12),
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: DateTime(2025),
                lastDate: DateTime.now(),
              );
              if (d != null) setState(() => _date = dayOf(d));
            },
            child: InputDecorator(
              decoration: deco(l.expenseDate),
              child: Row(
                children: [
                  Expanded(child: Text(dmy(_date))),
                  const Icon(Icons.calendar_today, size: 18),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String?>(
            initialValue: _fund,
            isExpanded: true,
            decoration: deco(l.expenseFund),
            items: [
              const DropdownMenuItem(value: null, child: Text('—')),
              for (final f in Store.fundraisers.value)
                DropdownMenuItem(value: f.id, child: Text(f.name)),
            ],
            onChanged: (v) => setState(() => _fund = v),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              if (!Repo.remote) return setState(() => _receipts++);
              final f = await FilePick.photo();
              if (f != null && mounted) setState(() => _files.add(f));
            },
            icon: const Icon(Icons.receipt_long),
            label: Text(
              _receiptCount == 0
                  ? l.attachReceipt
                  : l.receiptsN(_receiptCount),
            ),
          ),
          const SizedBox(height: 18),
          FilledButton(
            key: const Key('saveExpense'),
            onPressed: !_valid || _busy
                ? null
                : () async {
                    final now = DateTime.now();
                    final messenger = ScaffoldMessenger.of(context);
                    setState(() => _busy = true);
                    final ok = await Repo.guard(() => Repo.addExpense(
                      Expense(
                        _date.add(
                          Duration(hours: now.hour, minutes: now.minute),
                        ),
                        _kind,
                        int.parse(_amount.text),
                        _note.text.trim(),
                        fundraiserId: _fund,
                        addedBy: Session.user.value?.name ?? '—',
                        receipts: _receiptCount,
                      ),
                      _files,
                    ).then((_) => true));
                    if (!context.mounted) return;
                    setState(() => _busy = false);
                    if (ok != true) return;
                    messenger
                        .showSnackBar(SnackBar(content: Text(l.expenseAdded)));
                    Navigator.pop(context);
                  },
            child: Text(l.addExpense),
          ),
        ],
      ),
    );
  }
}
