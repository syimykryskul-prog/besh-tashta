import 'dart:async';

import 'package:flutter/foundation.dart' show Uint8List, debugPrint;
import 'package:supabase_flutter/supabase_flutter.dart' hide Session;

import '../models.dart';
import '../session.dart';
import '../store.dart';
import 'config.dart';
import 'errors.dart';
import 'files.dart';
import 'mappers.dart';

/// Платёж ELQR, созданный сервером.
class PaymentTicket {
  const PaymentTicket({
    required this.id,
    required this.amount,
    required this.qr,
    required this.payUrl,
    required this.expiresAt,
  });
  final String id;
  final int amount;

  /// Строка для QR-кода (сканируют приложением банка).
  final String? qr;

  /// Ссылка банка (открыть во внешнем браузере / приложении банка).
  final String? payUrl;
  final DateTime expiresAt;
}

/// Работа с Supabase: загрузка данных в [Store] и запросы.
///
/// Экраны сюда напрямую не ходят — только через [Repo]
/// (lib/data/repo.dart), который в демо-режиме работает без сервера.
class Remote {
  static SupabaseClient get db => Supabase.instance.client;

  static String? get uid => db.auth.currentUser?.id;

  /// Последний ответ `me()`.
  static Json? me;

  /// Заполнил ли пользователь профиль после первого входа.
  static bool get onboarded => me?['onboarded'] == true;

  static bool get isStaff => Session.serverRole != null;

  /// id пользователей по цифрам телефона (для модерации в кабинете).
  static final Map<String, String> userIds = {};

  /// Ошибки фоновой загрузки — экран показывает их снизу.
  static void Function(AppError e)? onError;

  static final _timers = <String, Timer>{};
  static final _channels = <RealtimeChannel>[];
  static Timer? _poll;
  static StreamSubscription<AuthState>? _authSub;

  static String publicUrl(String path) =>
      db.storage.from('public').getPublicUrl(path);

  // -------------------------------------------------------------------
  // Запуск
  // -------------------------------------------------------------------

  static Future<void> init() async {
    await Supabase.initialize(
      url: BackendConfig.url,
      publishableKey: BackendConfig.anonKey,
    );
    liveHelpingNow = {};
    Store.clearForServer();

    if (uid != null) {
      try {
        await loadMe();
        // Профиль заполнен — сразу в приложение, без экрана приветствия.
        if (onboarded) Session.started.value = true;
      } catch (e) {
        _report(e);
      }
    }
    unawaited(refreshAll());
    _subscribe();

    // Раз в 30 секунд: «сейчас помогают» и окончание торгов.
    _poll = Timer.periodic(const Duration(seconds: 30), (_) {
      _quiet(loadHelpingNow);
    });

    _authSub = db.auth.onAuthStateChange.listen((s) {
      if (s.event == AuthChangeEvent.signedOut) {
        me = null;
        Session.serverRole = null;
        Session.user.value = null;
        Store.clearPersonal();
        Store.clearStaff();
      }
    });
  }

  /// Для тестов и горячей перезагрузки.
  static Future<void> dispose() async {
    _poll?.cancel();
    await _authSub?.cancel();
    for (final c in _channels) {
      await db.removeChannel(c);
    }
    _channels.clear();
  }

  static Future<void> refreshAll() async {
    await Future.wait([_quiet(loadPublic), if (uid != null) _quiet(loadMine)]);
    if (isStaff) await _quiet(loadStaff);
  }

  static void _report(Object e) {
    final err = AppError.from(e);
    debugPrint('Remote: $err');
    onError?.call(err);
  }

  /// Выполнить загрузку; ошибку показать, но не ронять остальное.
  static Future<void> _quiet(Future<void> Function() f) async {
    try {
      await f();
    } catch (e) {
      _report(e);
    }
  }

  /// Несколько событий подряд — одна перезагрузка.
  static void _debounce(String key, Future<void> Function() f) {
    _timers[key]?.cancel();
    _timers[key] = Timer(const Duration(milliseconds: 500), () => _quiet(f));
  }

  /// Realtime: суммы сборов, ставки и уведомления без перезагрузки.
  static void _subscribe() {
    void on(String table, String key, Future<void> Function() f) {
      final c = db
          .channel('bt-$table')
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: table,
            callback: (_) => _debounce(key, f),
          )
          .subscribe();
      _channels.add(c);
    }

    on('fundraisers', 'fundraisers', () async {
      await loadFundraisers();
      await loadHelpingNow();
    });
    on('auction_lots', 'lots', loadLots);
    on('bids', 'lots', loadLots);
    on('notifications', 'notifications', () async {
      if (uid == null) return;
      await loadNotifications();
      await loadMe();
    });
    on('payments', 'helping', loadHelpingNow);
  }

  // -------------------------------------------------------------------
  // Загрузка: для всех
  // -------------------------------------------------------------------

  static Future<void> loadPublic() async {
    await Future.wait([
      _quiet(loadFundraisers),
      _quiet(loadNews),
      _quiet(loadLots),
      _quiet(loadPartners),
      _quiet(loadStats),
      _quiet(loadRatings),
      _quiet(loadHelpingNow),
    ]);
  }

  static Future<void> loadFundraisers() async {
    final rows = await db
        .from('fundraisers')
        .select(fundraiserSelect)
        .order('urgent', ascending: false)
        .order('created_at', ascending: false);
    final all = [for (final r in rows) (r, fundraiserFrom(r, publicUrl))];
    Store.fundraisers.value = [
      for (final (r, f) in all)
        if (r['status'] != 'removed') f,
    ];
    // Удалённые сборы видят только сотрудники (RLS).
    Store.removed.value = [
      for (final (r, f) in all)
        if (r['status'] == 'removed') f,
    ];
  }

  static Future<void> loadNews() async {
    final rows = await db
        .from('news')
        .select('title, title_ky, text, text_ky, published_at')
        .not('published_at', 'is', null)
        .lte('published_at', DateTime.now().toUtc().toIso8601String())
        .order('published_at', ascending: false)
        .limit(50);
    Store.news.value = [for (final r in rows) newsFrom(r)];
  }

  static Future<void> loadLots() async {
    final lots = await db
        .from('auction_lots')
        .select()
        .neq('status', 'cancelled')
        .order('ends_at', ascending: false)
        .limit(50);
    final ids = [for (final l in lots) l['id'] as String];
    final bids = ids.isEmpty
        ? const <Json>[]
        : await db.from('bids_feed').select().inFilter('lot_id', ids);
    Store.auctions.value = [
      for (final l in lots)
        lotFrom(l, [
          for (final b in bids)
            if (b['lot_id'] == l['id']) b,
        ]),
    ];
  }

  static Future<void> loadPartners() async {
    final p = await db
        .from('partners')
        .select()
        .eq('active', true)
        .order('position');
    final d = await db
        .from('drop_points')
        .select()
        .eq('active', true)
        .order('city');
    Store.partners.value = [for (final r in p) partnerFrom(r)];
    Store.dropPoints.value = [for (final r in d) dropPointFrom(r)];
  }

  static Future<void> loadStats() async {
    final r = (await db.rpc('public_stats') as Map).cast<String, dynamic>();
    Store.stats.value = PublicStats(
      (r['donors'] as num).toInt(),
      (r['volunteers'] as num).toInt(),
      (r['needy'] as num).toInt(),
    );
  }

  static Future<void> loadRatings() async {
    Future<List<RatingEntry>> get(String kind, String period) async {
      final rows = await db.rpc(
        'rating',
        params: {
          'p_kind': kind,
          'p_period': period,
          'p_segment': 'all',
          'p_limit': 100,
        },
      );
      return [for (final r in rows as List) ratingFrom((r as Map).cast())];
    }

    final r = await Future.wait([
      get('donors', 'month'),
      get('donors', 'all'),
      get('volunteers', 'month'),
      get('volunteers', 'all'),
    ]);
    Store.donorsMonth.value = r[0];
    Store.donorsAll.value = r[1];
    Store.volunteersMonth.value = r[2];
    Store.volunteersAll.value = r[3];
  }

  static Future<void> loadHelpingNow() async {
    final rows = await db.rpc('helping_now_all') as List;
    liveHelpingNow = {
      for (final r in rows) '${r['fundraiser_id']}': (r['n'] as num).toInt(),
    };
    // Перерисовать карточки.
    Store.fundraisers.value = List.of(Store.fundraisers.value);
  }

  static Future<void> loadComments(String fundraiserId) async {
    final rows = await db
        .from('comments_feed')
        .select()
        .eq('fundraiser_id', fundraiserId)
        .order('created_at', ascending: false)
        .limit(200);
    Store.comments.value = {
      ...Store.comments.value,
      fundraiserId: [for (final r in rows) commentFrom(r)],
    };
  }

  // -------------------------------------------------------------------
  // Загрузка: вошедший пользователь
  // -------------------------------------------------------------------

  static Future<void> loadMe() async {
    final r = await db.rpc('me');
    if (r == null) return;
    final m = (r as Map).cast<String, dynamic>();
    me = m;
    final p = profileFrom(m, publicUrl);
    final old = Session.user.value;
    Session.user.value = old != null && old.photo != null && p.avatarUrl == null
        ? p.copyWith(photo: old.photo)
        : p;
    Session.serverRole = roleOf(m['staff_role']);
    Store.donated.value = (m['total_donated'] as num).toInt();
    Store.spent.value = (m['nan_spent'] as num).toInt();
    Store.unread.value = (m['unread'] as num?)?.toInt() ?? 0;
    final last = (m['last_amount'] as num?)?.toInt();
    if (last != null && last > 0) Store.lastAmount.value = last;
    final s = m['subscription'] as Map?;
    if (s != null && s['active'] == true) {
      Store.subscription.value = (s['amount'] as num).toInt();
      Store.subscriptionDay.value = (s['day'] as num).toInt();
    } else {
      Store.subscription.value = null;
    }
    Store.moderation.value = {
      ...Store.moderation.value,
      phoneDigits(p.phone): Moderation(
        warnings: (m['warnings'] as num?)?.toInt() ?? 0,
        blocked: m['blocked'] == true,
      ),
    };
  }

  static Future<void> loadMine() async {
    await Future.wait([
      _quiet(loadNotifications),
      _quiet(_loadMyDonations),
      _quiet(_loadMyComplaints),
      _quiet(_loadMyApplication),
      if (!isStaff) _quiet(_loadMyOffers),
    ]);
  }

  static Future<void> loadNotifications() async {
    final rows = await db
        .from('notifications')
        .select('id, kind, title, title_ky, body, body_ky, data, created_at')
        .order('created_at', ascending: false)
        .limit(100);
    Store.notifications.value = [for (final r in rows) notificationFrom(r)];
  }

  static Future<void> _loadMyDonations() async {
    final rows = await db
        .from('donations')
        .select('amount, method, status, fundraisers(title)')
        .eq('user_id', uid!)
        .neq('status', 'rejected')
        .order('created_at', ascending: false)
        .limit(50);
    Store.myDonations.value = [for (final r in rows) donationFrom(r)];
  }

  static Future<void> _loadMyComplaints() async {
    final rows = await db
        .from('complaints')
        .select('fundraiser_id')
        .eq('user_id', uid!);
    Store.myComplaints
      ..clear()
      ..addAll([for (final r in rows) r['fundraiser_id'] as String]);
  }

  static Future<void> _loadMyApplication() async {
    final rows = await db
        .from('applications')
        .select(
          'id, full_name, status, admin_note, fundraiser_id, attachments(kind)',
        )
        .eq('user_id', uid!)
        .order('created_at', ascending: false)
        .limit(1);
    Session.application.value = rows.isEmpty
        ? null
        : applicationFrom(rows.first);
  }

  static Future<void> _loadMyOffers() async {
    final items = await db
        .from('item_offers')
        .select('*, profiles!item_offers_user_id_fkey(name), attachments(id)')
        .eq('user_id', uid!)
        .order('created_at', ascending: false);
    Store.itemOffers.value = [for (final r in items) itemOfferFrom(r, uid)];
  }

  // -------------------------------------------------------------------
  // Загрузка: сотрудники
  // -------------------------------------------------------------------

  static Future<void> loadStaff() async {
    await Future.wait([
      _quiet(loadDash),
      _quiet(loadQueue),
      _quiet(_loadAdmins),
      _quiet(loadUsers),
      _quiet(_loadOffers),
      _quiet(_loadComplaints),
      _quiet(loadReport),
    ]);
  }

  static Future<void> loadDash() async {
    final r = (await db.rpc('admin_dashboard') as Map).cast<String, dynamic>();
    Store.dash.value = dashFrom(r);
    Store.fundReports.value = [
      for (final f in (r['fundraisers'] as List? ?? const []))
        fundReportFrom((f as Map).cast()),
    ];
    Store.movedToFund.value = (r['moved_to_fund_total'] as num?)?.toInt() ?? 0;
  }

  /// Очередь проверки: заявки, реквизиты, чеки, участие волонтёров.
  static Future<void> loadQueue() async {
    String day(Object? v) {
      final t = DateTime.parse('$v').toLocal();
      return '${t.day.toString().padLeft(2, '0')}.${t.month.toString().padLeft(2, '0')} '
          '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    }

    int count(Json r, String kind) => [
      for (final a in (r['attachments'] as List? ?? const []))
        if ((a as Map)['kind'] == kind) a,
    ].length;

    final results = await Future.wait([
      db
          .from('applications')
          .select(
            'id, full_name, age, city, goal, status, story, created_at, attachments(kind)',
          )
          .inFilter('status', ['pending', 'need_info'])
          .order('created_at'),
      db
          .from('payout_details')
          .select(
            'id, bank, account, holder_name, created_at, fundraisers(title)',
          )
          .eq('status', 'pending')
          .order('created_at'),
      db
          .from('donations')
          .select(
            'id, amount, bank_name, donor_label, created_at, fundraisers(title), profiles!donations_user_id_fkey(name), attachments(kind)',
          )
          .eq('method', 'receipt')
          .eq('status', 'pending')
          .order('created_at'),
      db
          .from('volunteer_claims')
          .select(
            'id, project, happened_on, created_at, profiles!volunteer_claims_user_id_fkey(name), attachments(kind)',
          )
          .eq('status', 'pending')
          .order('created_at'),
    ]);
    final (apps, payouts, receipts, claims) = (
      results[0],
      results[1],
      results[2],
      results[3],
    );
    Store.reviewQueue.value = [
      for (final r in apps)
        ReviewItem(
          r['id'] as String,
          ReviewKind.request,
          '${r['full_name']}${r['age'] == null ? '' : ', ${r['age']}'}',
          '${r['city']} · ${r['goal']} сом'
              '${r['status'] == 'need_info' ? ' · ждём документы' : ''}',
          day(r['created_at']),
          photos: count(r, 'photo'),
          videos: count(r, 'video'),
          docs: count(r, 'doc'),
        ),
      for (final r in payouts)
        ReviewItem(
          r['id'] as String,
          ReviewKind.details,
          '${(r['fundraisers'] as Map?)?['title'] ?? '—'}',
          '${r['bank']} · ${r['holder_name']}',
          '${r['account']}',
        ),
      for (final r in receipts)
        ReviewItem(
          r['id'] as String,
          ReviewKind.receipt,
          '${(r['profiles'] as Map?)?['name'] ?? r['donor_label']}',
          '${r['amount']} сом · ${(r['fundraisers'] as Map?)?['title'] ?? 'Фонд'}',
          '${r['bank_name']} · ${day(r['created_at'])}',
          photos: count(r, 'photo') + count(r, 'doc'),
        ),
      for (final r in claims)
        ReviewItem(
          r['id'] as String,
          ReviewKind.volunteer,
          '${(r['profiles'] as Map?)?['name'] ?? '—'}',
          '${r['project']}',
          '${r['happened_on']}',
          photos: count(r, 'photo'),
        ),
    ];
  }

  static Future<void> _loadAdmins() async {
    final rows = await db
        .from('staff')
        .select('user_id, role, profiles!staff_user_id_fkey(name, phone)')
        .order('created_at');
    Store.admins.value = [
      for (final r in rows)
        AdminAccess(
          '${(r['profiles'] as Map?)?['name'] ?? ''}',
          formatPhone((r['profiles'] as Map?)?['phone'] as String?),
          roleOf(r['role']) ?? AdminRole.viewer,
          userId: r['user_id'] as String,
        ),
    ];
  }

  /// Пользователи для модерации: последние 500 (поиск — по телефону).
  static Future<void> loadUsers() async {
    final rows = await db
        .from('profiles')
        .select('id, name, phone, warnings, blocked')
        .order('created_at', ascending: false)
        .limit(500);
    userIds.clear();
    final mod = <String, Moderation>{};
    final list = <(String, String)>[];
    for (final r in rows) {
      final phone = formatPhone(r['phone'] as String?);
      if (phone.isEmpty) continue;
      userIds[phoneDigits(phone)] = r['id'] as String;
      list.add(('${r['name']}', phone));
      mod[phoneDigits(phone)] = Moderation(
        warnings: (r['warnings'] as num).toInt(),
        blocked: r['blocked'] == true,
      );
    }
    Store.users.value = list;
    Store.moderation.value = mod;
  }

  static Future<void> _loadOffers() async {
    final items = await db
        .from('item_offers')
        .select('*, profiles!item_offers_user_id_fkey(name), attachments(id)')
        .order('created_at', ascending: false)
        .limit(200);
    final services = await db
        .from('service_offers')
        .select('*, profiles!service_offers_user_id_fkey(name)')
        .eq('status', 'pending')
        .order('created_at', ascending: false);
    Store.itemOffers.value = [for (final r in items) itemOfferFrom(r, uid)];
    Store.serviceOffers.value = [for (final r in services) serviceOfferFrom(r)];
  }

  static Future<void> _loadComplaints() async {
    final rows = await db
        .from('complaints')
        .select('*, profiles!complaints_user_id_fkey(name)')
        .order('created_at', ascending: false)
        .limit(500);
    Store.complaints.value = [for (final r in rows) complaintFrom(r)];
  }

  /// Приход и расход за последний год — для отчётов по дням и Excel.
  static Future<void> loadReport() async {
    final now = DateTime.now();
    String d(DateTime t) =>
        '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';
    final rows = await db.rpc(
      'admin_report',
      params: {
        'p_from': d(now.subtract(const Duration(days: 365))),
        'p_to': d(now),
        'p_scope': 'all',
      },
    ) as List;
    final parsed = [for (final r in rows) reportRowFrom((r as Map).cast())];
    Store.incomes.value = parsed.whereType<Income>().toList();
    Store.expenses.value = parsed.whereType<Expense>().toList();
  }

  // -------------------------------------------------------------------
  // Вход
  // -------------------------------------------------------------------

  static Future<void> sendCode(String phone) =>
      db.auth.signInWithOtp(phone: phoneE164(phone), shouldCreateUser: true);

  static Future<void> verifyCode(String phone, String code) async {
    await db.auth.verifyOTP(
      type: OtpType.sms,
      phone: phoneE164(phone),
      token: code,
    );
    await loadMe();
    await refreshAll();
  }

  static Future<void> signOut() async {
    await db.auth.signOut();
    me = null;
    Session.serverRole = null;
  }

  /// Псевдонимы от ИИ (или шаблоны, если ИИ недоступен).
  static Future<List<String>> nicknames(Gender g) async {
    final r = await db.functions.invoke(
      'ai-nickname',
      body: {'gender': g.name},
    );
    return [for (final n in (r.data as Map)['nicknames'] as List) '$n'];
  }

  static Future<void> saveProfile(
    UserProfile u, {
    Uint8List? photo,
    bool onboarding = false,
    String? lang,
  }) async {
    final id = uid;
    if (id == null) throw const AppError('auth_required', '');
    String? avatar;
    if (photo != null) {
      avatar = 'avatars/$id/${DateTime.now().millisecondsSinceEpoch}.jpg';
      await db.storage
          .from('public')
          .uploadBinary(
            avatar,
            photo,
            fileOptions: const FileOptions(
              contentType: 'image/jpeg',
              upsert: true,
            ),
          );
    }
    await db
        .from('profiles')
        .update({
          'name': u.name,
          'city': u.city,
          'gender': u.gender.name,
          'about': u.about,
          'nickname': ?u.nickname,
          'inn': u.isCompany && u.inn.isNotEmpty
              ? u.inn.replaceAll(RegExp(r'\D'), '')
              : null,
          'contact_person': u.isCompany ? u.contactPerson : null,
          'is_donor': u.isDonor,
          'is_volunteer': u.isVolunteer,
          'is_needy': u.isNeedy,
          'show_name': u.showName,
          'lang': ?lang,
          'avatar_path': ?avatar,
          if (onboarding) 'onboarded': true,
        })
        .eq('id', id);
    await loadMe();
  }

  static Future<void> setLang(String lang) async {
    final id = uid;
    if (id == null) return;
    await db.from('profiles').update({'lang': lang}).eq('id', id);
  }

  // -------------------------------------------------------------------
  // Деньги
  // -------------------------------------------------------------------

  static Future<PaymentTicket> createPayment({
    required String purpose,
    int? amount,
    String? fundraiserId,
    String? lotId,
    bool anonymous = false,
  }) async {
    final r = await db.functions.invoke(
      'elqr-create',
      body: {
        'purpose': purpose,
        'amount': ?amount,
        'fundraiser_id': ?fundraiserId,
        'lot_id': ?lotId,
        'anonymous': anonymous,
      },
    );
    final d = (r.data as Map).cast<String, dynamic>();
    return PaymentTicket(
      id: d['payment_id'] as String,
      amount: (d['amount'] as num).toInt(),
      qr: d['qr'] as String?,
      payUrl: d['pay_url'] as String?,
      expiresAt: DateTime.parse(d['expires_at'] as String).toLocal(),
    );
  }

  /// created / paid / failed / expired / cancelled.
  static Future<String> paymentStatus(String id) async {
    final r = await db.from('payments').select('status').eq('id', id).single();
    return r['status'] as String;
  }

  /// Тестовая оплата без банка (сервер в режиме ELQR_MODE=mock).
  static Future<void> mockPay(String id) =>
      db.functions.invoke('elqr-mock-pay', body: {'payment_id': id});

  /// После оплаты: пересчитать суммы, рейтинг, лепёшки.
  static Future<void> afterPayment() async {
    await Future.wait([
      _quiet(loadMe),
      _quiet(loadFundraisers),
      _quiet(loadLots),
      _quiet(loadNotifications),
      _quiet(_loadMyDonations),
      _quiet(loadRatings),
    ]);
  }

  static Future<String?> thanks(
    int amount,
    String? fundraiserId,
    String lang,
  ) async {
    try {
      final r = await db.functions.invoke(
        'ai-thanks',
        body: {'amount': amount, 'fundraiser_id': ?fundraiserId, 'lang': lang},
      );
      return (r.data as Map)['text'] as String?;
    } catch (e) {
      debugPrint('ai-thanks: $e');
      return null;
    }
  }

  static Future<void> sendReceipt(
    String? fundraiserId,
    int amount,
    List<PickedFile> files,
  ) async {
    final row = await db
        .from('donations')
        .insert({
          'user_id': uid,
          'method': 'receipt',
          'amount': amount,
          'fundraiser_id': fundraiserId,
        })
        .select('id')
        .single();
    final id = row['id'] as String;
    await _upload(files, 'private', '$uid/receipts/$id', {'donation_id': id});
    await _loadMyDonations();
  }

  static Future<void> setSubscription(
    int amount,
    int day, {
    String? fundraiserId,
  }) async {
    await db.rpc(
      'set_subscription',
      params: {'p_amount': amount, 'p_day': day, 'p_fundraiser': fundraiserId},
    );
    await loadMe();
  }

  static Future<void> cancelSubscription() async {
    await db.rpc('cancel_subscription');
    await loadMe();
  }

  // -------------------------------------------------------------------
  // Пользователь: сборы, аукцион, партнёры
  // -------------------------------------------------------------------

  static Future<void> addComment(String fundraiserId, String text) async {
    await db.from('comments').insert({
      'fundraiser_id': fundraiserId,
      'user_id': uid,
      'text': text,
    });
    await loadComments(fundraiserId);
  }

  static Future<void> deleteComment(String fundraiserId, String id) async {
    await db.rpc('delete_comment', params: {'p_id': id});
    await loadComments(fundraiserId);
  }

  /// false — уже жаловался на этот сбор.
  static Future<bool> addComplaint(Complaint c) async {
    try {
      await db.from('complaints').insert({
        'fundraiser_id': c.fundraiserId,
        'user_id': uid,
        'reason': complaintReasonName(c.reason),
        'comment': c.comment,
      });
    } on PostgrestException catch (e) {
      if (e.code == '23505') return false;
      rethrow;
    }
    Store.myComplaints.add(c.fundraiserId);
    await loadFundraisers();
    if (isStaff) await _loadComplaints();
    return true;
  }

  static Future<BidResult> placeBid(String lotId, int amount) async {
    try {
      await db.rpc('place_bid', params: {'p_lot': lotId, 'p_amount': amount});
    } catch (e) {
      final err = AppError.from(e);
      switch (err.code) {
        case 'too_low':
          return BidResult.tooLow;
        case 'ended':
          return BidResult.ended;
        case 'blocked':
          return BidResult.blocked;
        case 'auth_required':
          return BidResult.signIn;
      }
      throw err;
    }
    await loadLots();
    return BidResult.ok;
  }

  /// Код для кассира или null, если не хватает лепёшек.
  static Future<String?> redeem(String partnerId) async {
    try {
      final r = await db.rpc('redeem', params: {'p_partner': partnerId});
      await loadMe();
      return (r as Map)['code'] as String;
    } catch (e) {
      if (AppError.from(e).code == 'not_enough_nan') return null;
      rethrow;
    }
  }

  static Future<void> offerItem(
    ItemOffer o,
    List<PickedFile> photos, {
    String address = '',
  }) async {
    final row = await db
        .from('item_offers')
        .insert({
          'user_id': uid,
          'kind': o.kind.name,
          'description': o.description,
          'condition': itemConditionName(o.condition),
          'delivery': itemDeliveryName(o.delivery),
          'address': address,
          'fundraiser_id': o.fundraiserId,
        })
        .select('id')
        .single();
    final id = row['id'] as String;
    await _upload(photos, 'private', '$uid/items/$id', {'item_offer_id': id});
    if (isStaff) {
      await _loadOffers();
    } else {
      await _loadMyOffers();
    }
  }

  static Future<void> offerService(Skill skill, String text, int hours) async {
    await db.from('service_offers').insert({
      'user_id': uid,
      'skill': skill.name,
      'text': text,
      'hours': hours,
    });
    if (isStaff) await _loadOffers();
  }

  static Future<void> submitApplication({
    required String fullName,
    int? age,
    required String city,
    required Category category,
    required String story,
    required int goal,
    required List<PickedFile> files,
  }) async {
    final row = await db
        .from('applications')
        .insert({
          'user_id': uid,
          'full_name': fullName,
          'age': age,
          'city': city,
          'category': category.name,
          'story': story,
          'goal': goal,
          'contact_phone': phoneDigits(Session.user.value?.phone ?? ''),
        })
        .select('id')
        .single();
    final id = row['id'] as String;
    await _upload(files, 'private', '$uid/applications/$id', {
      'application_id': id,
    });
    await _loadMyApplication();
  }

  /// Фонд попросил дослать документы: загрузить и вернуть на проверку.
  static Future<void> resendApplication(
    String id,
    List<PickedFile> files,
  ) async {
    await _upload(files, 'private', '$uid/applications/$id', {
      'application_id': id,
    });
    await db.from('applications').update({'status': 'pending'}).eq('id', id);
    await _loadMyApplication();
  }

  static Future<void> markNotificationsRead() async {
    if (uid == null) return;
    await db.rpc('mark_notifications_read');
    Store.unread.value = 0;
  }

  static Future<void> savePushToken(String token, String platform) async {
    if (uid == null) return;
    await db.from('push_tokens').upsert({
      'token': token,
      'user_id': uid,
      'platform': platform,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  /// Загрузить файлы и записать их в attachments.
  static Future<void> _upload(
    List<PickedFile> files,
    String bucket,
    String folder,
    Json parent,
  ) async {
    for (final (i, f) in files.indexed) {
      final path =
          '$folder/${DateTime.now().millisecondsSinceEpoch}_$i.${f.ext}';
      await db.storage
          .from(bucket)
          .uploadBinary(
            path,
            f.bytes,
            fileOptions: FileOptions(contentType: f.mime),
          );
      await db.from('attachments').insert({
        'kind': f.kind,
        'bucket': bucket,
        'path': path,
        'mime': f.mime,
        'size': f.bytes.length,
        ...parent,
      });
    }
  }

  /// Временные ссылки на вложения записи (для сотрудников).
  static Future<List<(String kind, String url)>> attachmentsOf(
    String column,
    String id,
  ) async {
    final rows = await db
        .from('attachments')
        .select('kind, bucket, path')
        .eq(column, id)
        .order('created_at');
    final out = <(String, String)>[];
    for (final r in rows) {
      final path = r['path'] as String;
      final url = r['bucket'] == 'public'
          ? publicUrl(path)
          : await db.storage.from('private').createSignedUrl(path, 3600);
      out.add((r['kind'] as String, url));
    }
    return out;
  }

  // -------------------------------------------------------------------
  // Сотрудники
  // -------------------------------------------------------------------

  static Future<void> rpc(String fn, Json params, {bool staff = true}) async {
    await db.rpc(fn, params: params);
    await loadFundraisers();
    if (staff && isStaff) await loadStaff();
  }

  static Future<void> addFundraiser(Fundraiser f) async {
    final row = await db
        .from('fundraisers')
        .insert({
          'title': f.name,
          'city': f.city,
          'category': f.category.name,
          'story': f.story,
          'goal': f.goal,
          'urgent': f.urgent,
        })
        .select('id')
        .single();
    final id = row['id'] as String;
    if (f.budget.isNotEmpty) {
      await db.from('budget_lines').insert([
        for (final (i, b) in f.budget.indexed)
          {
            'fundraiser_id': id,
            'title': b.title,
            'amount': b.amount,
            'position': i,
          },
      ]);
    }
    if (f.needs.isNotEmpty) {
      await db.from('fundraiser_needs').insert([
        for (final k in f.needs) {'fundraiser_id': id, 'kind': k.name},
      ]);
    }
    await loadFundraisers();
    await loadDash();
  }

  static Future<void> addNews(String title, String text) async {
    await db.from('news').insert({
      'title': title,
      'text': text,
      'published_at': DateTime.now().toUtc().toIso8601String(),
    });
    await loadNews();
  }

  static Future<void> addLot(AuctionLot lot) async {
    await db.from('auction_lots').insert({
      'title': lot.title,
      'title_ky': lot.titleKy,
      'owner_name': lot.owner,
      'owner_name_ky': lot.ownerKy,
      'story': lot.story,
      'story_ky': lot.storyKy,
      'start_price': lot.startPrice,
      'step': lot.step,
      'ends_at': lot.endsAt.toUtc().toIso8601String(),
      'fundraiser_id': lot.fundraiserId,
    });
    await loadLots();
  }

  static Future<void> addReport(
    String fundraiserId,
    String text,
    int amount,
    List<PickedFile> files,
  ) async {
    final r = await db.rpc(
      'add_fundraiser_report',
      params: {
        'p_fundraiser': fundraiserId,
        'p_text': text,
        'p_amount': amount,
      },
    );
    final id = (r as Map)['id'] as String;
    await _upload(files, 'public', 'reports/$fundraiserId/$id', {
      'report_id': id,
    });
    await loadFundraisers();
    if (amount > 0) await loadReport();
  }

  static Future<void> addExpense(Expense e, List<PickedFile> receipts) async {
    final row = await db
        .from('expenses')
        .insert({
          'kind': expenseKindName(e.kind),
          'amount': e.amount,
          'note': e.note,
          'fundraiser_id': e.fundraiserId,
          'spent_at': e.time.toUtc().toIso8601String(),
        })
        .select('id')
        .single();
    final id = row['id'] as String;
    await _upload(receipts, 'private', 'staff/expenses/$id', {
      'expense_id': id,
    });
    await Future.wait([loadReport(), loadFundraisers(), loadDash()]);
  }

  static String? userIdByPhone(String phone) => userIds[phoneDigits(phone)];

  static Future<(String id, String name)?> findUser(String phone) async {
    final rows = await db.rpc(
      'find_user_by_phone',
      params: {'p_phone': phoneDigits(phone)},
    ) as List;
    if (rows.isEmpty) return null;
    final r = (rows.first as Map).cast<String, dynamic>();
    return ('${r['id']}', '${r['name']}');
  }

  static Future<void> setStaff(String userId, AdminRole role) async {
    await db.rpc('set_staff', params: {'p_user': userId, 'p_role': role.name});
    await _loadAdmins();
  }

  static Future<void> removeStaff(String userId) async {
    await db.rpc('remove_staff', params: {'p_user': userId});
    await _loadAdmins();
  }
}
