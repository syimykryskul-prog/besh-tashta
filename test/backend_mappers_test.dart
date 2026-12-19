// Ответы сервера (в форме, как их отдаёт PostgREST / RPC) → модели.
import 'package:besh_tashta/data/backend/errors.dart';
import 'package:besh_tashta/data/backend/mappers.dart';
import 'package:besh_tashta/data/models.dart';
import 'package:flutter_test/flutter_test.dart';

String url(String p) => 'https://cdn/$p';

void main() {
  test('Сбор: смета по порядку, вещи, отчёт с фото и видео, обложка', () {
    final f = fundraiserFrom({
      'id': 'f1',
      'title': 'Айбек, 7 лет',
      'title_ky': 'Айбек, 7 жаш',
      'city': 'Ош',
      'category': 'treatment',
      'story': 'История',
      'goal': 350000,
      'collected': 350000,
      'donors_count': 120,
      'complaints_count': 3,
      'urgent': true,
      'status': 'closed',
      'close_reason': 'goal_reached',
      'cover_path': 'fundraisers/f1/c.jpg',
      'created_at': DateTime.now()
          .subtract(const Duration(days: 3))
          .toUtc()
          .toIso8601String(),
      'budget_lines': [
        {'title': 'Б', 'amount': 2, 'position': 1},
        {'title': 'А', 'amount': 1, 'position': 0},
      ],
      'fundraiser_needs': [
        {'kind': 'medicine'},
        {'kind': 'tech'},
      ],
      'fundraiser_reports': [
        {
          'text': 'Купили лекарства',
          'amount': 5000,
          'created_at': '2026-12-01T10:00:00Z',
          'attachments': [
            {'kind': 'photo'},
            {'kind': 'doc'},
            {'kind': 'video'},
          ],
        },
      ],
    }, url);
    expect(f.isClosed, isTrue);
    expect(f.nameFor('ky'), 'Айбек, 7 жаш');
    expect(f.budget.map((b) => b.title), ['А', 'Б']);
    expect(f.needs, [ItemKind.medicine, ItemKind.tech]);
    expect(f.report.single.photos, 2);
    expect(f.report.single.videos, 1);
    expect(f.coverUrl, 'https://cdn/fundraisers/f1/c.jpg');
    expect(f.postedDaysAgo, 3);
  });

  test('Лот: ставки по возрастанию, моя ставка, окончание', () {
    final lot = lotFrom(
      {
        'id': 'l1',
        'title': 'Перчатки',
        'owner_name': 'Чемпион',
        'story': '',
        'start_price': 20000,
        'step': 1000,
        'ends_at': '2026-12-01T10:00:00Z',
        'status': 'ended',
        'closed_early': false,
      },
      [
        {
          'bidder': 'Б',
          'amount': 22000,
          'created_at': '2026-11-30T10:00:00Z',
          'mine': true,
        },
        {
          'bidder': 'А',
          'amount': 21000,
          'created_at': '2026-11-29T10:00:00Z',
          'mine': false,
        },
      ],
    );
    expect(lot.current, 22000);
    expect(lot.minNext, 23000);
    expect(lot.leader!.mine, isTrue);
    expect(lot.isEnded(DateTime(2026, 11, 1)), isTrue);
  });

  test('Профиль из me(): телефон, роль, статусы', () {
    final p = profileFrom({
      'id': 'u1',
      'phone': '996700000001',
      'name': 'Сыймык',
      'nickname': 'Ак Шумкар',
      'gender': 'company',
      'show_name': false,
      'avatar_path': 'avatars/u1/a.jpg',
    }, url);
    expect(p.phone, '+996 700 000 001');
    expect(p.isCompany, isTrue);
    expect(p.showName, isFalse);
    expect(p.avatarUrl, 'https://cdn/avatars/u1/a.jpg');
    expect(roleOf('editor'), AdminRole.editor);
    expect(roleOf(null), isNull);
    expect(phoneE164('+996 700 000 001'), '+996700000001');
  });

  test('Отчёт: приход и расход, наличные, сводка', () {
    final inc = reportRowFrom({
      'op': 'in',
      'at': '2026-12-18T05:00:00Z',
      'title': 'Аноним',
      'method': 'cash',
      'amount': 3000,
    });
    final exp = reportRowFrom({
      'op': 'out',
      'at': '2026-12-18T05:00:00Z',
      'method': 'bank_fee',
      'amount': 150,
      'note': 'Комиссия',
      'by_name': 'Эльмира',
    });
    expect((inc as Income).method, IncomeMethod.cash);
    expect((exp as Expense).kind, ExpenseKind.bankFee);
    expect(exp.addedBy, 'Эльмира');

    final d = dashFrom({
      'collected_month': 120,
      'collected_prev_month': 100,
      'collected_total': 1000,
      'monthly': [
        {'month': '2026-11', 'income': 100},
        {'month': '2026-12', 'income': 120},
      ],
    });
    expect(d.changePct, 20);
    expect(d.monthLabels, ['11', '12']);
  });

  test('Ошибки сервера: код и понятный текст', () {
    final e = AppError.from(const AppError('too_low', 'минимум 46 000'));
    expect(e.code, 'too_low');
    expect(e.text('ru'), 'минимум 46 000');
    expect(const AppError('blocked', '').text('ky'), contains('бөгөттөлгөн'));
    expect(AppError.from(Exception('SocketException: x')).code, 'network');
  });
}
