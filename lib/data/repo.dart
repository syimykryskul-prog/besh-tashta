import 'package:flutter/foundation.dart' show Uint8List;
import 'package:flutter/material.dart';

import 'ai_names.dart';
import 'backend/config.dart';
import 'backend/errors.dart';
import 'backend/files.dart';
import 'backend/push.dart';
import 'backend/remote.dart';
import 'models.dart';
import 'session.dart';
import 'store.dart';

export 'backend/errors.dart' show AppError;
export 'backend/files.dart' show PickedFile, FilePick;
export 'backend/remote.dart' show PaymentTicket;

/// Действия экранов.
///
/// Демо-режим (без SUPABASE_URL): всё меняется в памяти через [Store],
/// как в прототипе. С сервером: запрос в Supabase, затем [Store]
/// перечитывается с сервера — деньги, статусы и счётчики считает база.
class Repo {
  static bool get remote => BackendConfig.enabled;

  /// Для сообщений об ошибках из любого места (подключён в MaterialApp).
  static final messenger = GlobalKey<ScaffoldMessengerState>();

  /// Язык для текстов ошибок.
  static String lang = 'ru';

  static Future<void> init() async {
    if (!remote) {
      // При запуске: если сегодня день ежемесячной помощи — напомнить.
      Store.remindIfDue(DateTime.now());
      return;
    }
    Remote.onError = (e) => showError(e);
    await Remote.init();
    await Push.init();
  }

  static void showError(Object e) {
    messenger.currentState?.showSnackBar(
      SnackBar(content: Text(AppError.from(e).text(lang))),
    );
  }

  /// Выполнить действие; при ошибке показать её и вернуть null.
  static Future<T?> guard<T>(Future<T> Function() f) async {
    try {
      return await f();
    } catch (e) {
      showError(e);
      return null;
    }
  }

  static Future<void> refresh() async {
    if (remote) await Remote.refreshAll();
  }

  static Future<void> setLang(String l) async {
    lang = l;
    if (!remote) return;
    await guard(() => Remote.setLang(l));
    await Push.setLang(l);
  }

  // -------------------------------------------------------------------
  // Вход и профиль
  // -------------------------------------------------------------------

  /// Длина кода из SMS.
  static int get codeLength => remote ? BackendConfig.otpLength : 4;

  static Future<void> sendCode(String phone) async {
    if (remote) await Remote.sendCode(phone);
  }

  /// Проверить код. Возвращает true, если профиль ещё не заполнен
  /// (новый пользователь — показать анкету).
  static Future<bool> verifyCode(String phone, String code) async {
    if (!remote) return true;
    await Remote.verifyCode(phone, code);
    await Push.register();
    return !Remote.onboarded;
  }

  /// Псевдоним для нового пользователя: ИИ на сервере, иначе шаблон.
  static Future<String> nickname(Gender g, String lang) async {
    if (remote) {
      try {
        final list = await Remote.nicknames(g);
        if (list.isNotEmpty) return list.first;
      } catch (_) {
        // Без сети — придумаем на телефоне.
      }
    }
    return AiNames.generate(lang);
  }

  static Future<void> saveProfile(
    UserProfile u, {
    Uint8List? photo,
    bool onboarding = false,
  }) async {
    if (!remote) {
      Session.user.value = u;
      return;
    }
    await Remote.saveProfile(
      u,
      photo: photo,
      onboarding: onboarding,
      lang: lang,
    );
    if (onboarding) await Remote.refreshAll();
  }

  static Future<void> signOut() async {
    if (remote) {
      await Push.unregister();
      await guard(Remote.signOut);
    }
    Session.reset();
  }

  // -------------------------------------------------------------------
  // Деньги
  // -------------------------------------------------------------------

  /// Создать QR ELQR. purpose: donation | monthly | auction.
  static Future<PaymentTicket> startPayment({
    required String purpose,
    int? amount,
    String? fundraiserId,
    String? lotId,
    bool anonymous = false,
  }) => Remote.createPayment(
    purpose: purpose,
    amount: amount,
    fundraiserId: fundraiserId,
    lotId: lotId,
    anonymous: anonymous,
  );

  static Future<String> paymentStatus(String id) => Remote.paymentStatus(id);
  static Future<void> mockPay(String id) => Remote.mockPay(id);
  static Future<void> afterPayment() => Remote.afterPayment();

  /// Благодарность от ИИ на языке пользователя (null — взять шаблон).
  static Future<String?> thanks(
    int amount,
    String? fundraiserId,
    String lang,
  ) => remote ? Remote.thanks(amount, fundraiserId, lang) : Future.value(null);

  /// Перевод с чеком: фонд проверит и засчитает.
  static Future<void> sendReceipt(
    String? fundraiserId,
    int amount,
    List<PickedFile> files,
  ) async {
    if (remote) await Remote.sendReceipt(fundraiserId, amount, files);
  }

  static Future<void> subscribe(
    int amount,
    int day, {
    String? fundraiserId,
  }) async {
    if (!remote) return Store.subscribe(amount, day);
    await Remote.setSubscription(amount, day, fundraiserId: fundraiserId);
  }

  static Future<void> cancelSubscription() async {
    if (!remote) {
      Store.subscription.value = null;
      return;
    }
    await Remote.cancelSubscription();
  }

  // -------------------------------------------------------------------
  // Сборы, комментарии, жалобы
  // -------------------------------------------------------------------

  static Future<void> loadComments(String fundraiserId) async {
    if (remote) await guard(() => Remote.loadComments(fundraiserId));
  }

  static Future<void> addComment(
    String fundraiserId,
    String author,
    String text,
  ) async {
    if (!remote) return Store.addComment(fundraiserId, author, text);
    await Remote.addComment(fundraiserId, text);
  }

  static Future<void> deleteComment(String fundraiserId, FundComment c) async {
    if (!remote || c.id == null) return Store.deleteComment(fundraiserId, c);
    await Remote.deleteComment(fundraiserId, c.id!);
  }

  /// false — пользователь уже жаловался на этот сбор.
  static Future<bool> addComplaint(Complaint c) async {
    if (!remote) return Store.addComplaint(c);
    if (Store.myComplaints.contains(c.fundraiserId)) return false;
    return Remote.addComplaint(c);
  }

  static Future<void> offerItem(ItemOffer o, List<PickedFile> photos) async {
    if (!remote) return Store.offerItem(o);
    await Remote.offerItem(o, photos);
  }

  static Future<void> offerService(ServiceOffer s) async {
    if (!remote) return Store.offerService(s);
    await Remote.offerService(s.skill, s.text, s.hours);
  }

  static Future<void> submitApplication({
    required String fullName,
    int? age,
    required String city,
    required Category category,
    required String story,
    required int goal,
    required List<PickedFile> files,
    required SubmittedApplication local,
  }) async {
    if (!remote) {
      Session.application.value = local;
      return;
    }
    await Remote.submitApplication(
      fullName: fullName,
      age: age,
      city: city,
      category: category,
      story: story,
      goal: goal,
      files: files,
    );
  }

  static Future<void> resendApplication(String id, List<PickedFile> files) =>
      Remote.resendApplication(id, files);

  static Future<void> markNotificationsRead() async {
    if (!remote) {
      Store.unread.value = 0;
      return;
    }
    await guard(Remote.markNotificationsRead);
  }

  // -------------------------------------------------------------------
  // Аукцион и партнёры
  // -------------------------------------------------------------------

  static Future<BidResult> placeBid(String lotId, int amount) async {
    final me = Session.user.value;
    if (!remote) {
      return Store.placeBid(
        lotId,
        amount,
        me?.name,
        blocked: Store.isBlocked(me?.phone),
      );
    }
    if (me == null) return BidResult.signIn;
    return Remote.placeBid(lotId, amount);
  }

  /// Код для кассира или null, если не хватает лепёшек.
  static Future<String?> redeem(Partner p) async {
    if (!remote) {
      if (!Store.redeem(p)) return null;
      return 'BT-${1000 + DateTime.now().microsecond % 9000}';
    }
    return Remote.redeem(p.id);
  }

  // -------------------------------------------------------------------
  // Кабинет администратора
  // -------------------------------------------------------------------

  static Future<void> closeFundraiser(String id) async {
    if (!remote) return Store.closeFundraiser(id);
    await Remote.rpc('close_fundraiser', {'p_id': id});
  }

  static Future<void> addFundraiser(Fundraiser f) async {
    if (!remote) return Store.addFundraiser(f);
    await Remote.addFundraiser(f);
  }

  static Future<void> addNews(NewsItem n) async {
    if (!remote) return Store.addNews(n);
    await Remote.addNews(n.title, n.text);
  }

  static Future<void> addAuction(AuctionLot lot) async {
    if (!remote) return Store.addAuction(lot);
    await Remote.addLot(lot);
  }

  static Future<void> finishAuction(String lotId) async {
    if (!remote) return Store.finishAuction(lotId);
    await Remote.rpc('finish_lot', {'p_id': lotId});
  }

  /// Демо: оплата лота засчитывается сразу (с сервером — через ELQR).
  static void payAuctionDemo(String lotId) => Store.payAuction(lotId);

  static Future<void> acceptItem(String id, int value) async {
    if (!remote) return Store.acceptItem(id, value);
    await Remote.rpc('accept_item', {'p_id': id, 'p_value': value});
  }

  static Future<void> deliverItem(String id) async {
    if (!remote) return Store.deliverItem(id);
    await Remote.rpc('deliver_item', {'p_id': id});
  }

  static Future<void> rejectItem(String id) async {
    if (!remote) return Store.rejectItem(id);
    await Remote.rpc('reject_item', {'p_id': id, 'p_note': ''});
  }

  static Future<void> reviewService(String id, bool approve) async {
    if (!remote) {
      Store.serviceOffers.value = [
        for (final s in Store.serviceOffers.value)
          if (s.id != id) s,
      ];
      return;
    }
    await Remote.rpc('review_service_offer', {
      'p_id': id,
      'p_decision': approve ? 'approved' : 'rejected',
    });
  }

  static Future<void> addReport(
    String fundraiserId,
    ReportEntry e,
    List<PickedFile> files,
  ) async {
    if (!remote) return Store.addReport(fundraiserId, e);
    await Remote.addReport(fundraiserId, e.text, e.amount, files);
  }

  static Future<void> clearComplaints(String fundraiserId) async {
    if (!remote) return Store.clearComplaints(fundraiserId);
    await Remote.rpc('clear_complaints', {'p_id': fundraiserId});
  }

  static Future<void> removeFundraiser(String id) async {
    if (!remote) return Store.removeFundraiser(id);
    await Remote.rpc('admin_remove_fundraiser', {
      'p_id': id,
      'p_note': 'Удалён администратором после проверки жалоб',
    });
  }

  static Future<void> addExpense(
    Expense e, [
    List<PickedFile> receipts = const [],
  ]) async {
    if (!remote) return Store.addExpense(e);
    await Remote.addExpense(e, receipts);
  }

  /// id пользователя на сервере по номеру (null в демо-режиме).
  static String? userIdFor(String phone) =>
      remote ? Remote.userIdByPhone(phone) : null;

  static String _userId(String phone) {
    final id = Remote.userIdByPhone(phone);
    if (id == null) throw const AppError('not_found', 'Пользователь не найден');
    return id;
  }

  /// Предупреждение. Возвращает число предупреждений после него.
  static Future<int> warnUser(
    String phone, {
    String reason = '',
    bool isMe = false,
  }) async {
    if (!remote) return Store.warnUser(phone, reason: reason, isMe: isMe);
    await Remote.rpc('warn_user', {
      'p_user': _userId(phone),
      'p_reason': reason,
    });
    return Store.moderationOf(phone).warnings;
  }

  static Future<void> blockUser(String phone, {String reason = ''}) async {
    if (!remote) return Store.blockUser(phone);
    await Remote.rpc('block_user', {
      'p_user': _userId(phone),
      'p_reason': reason,
    });
  }

  static Future<void> unblockUser(String phone) async {
    if (!remote) return Store.unblockUser(phone);
    await Remote.rpc('unblock_user', {'p_user': _userId(phone)});
  }

  /// Найти пользователя по номеру (для назначения сотрудником).
  /// Демо: из тестового списка.
  static Future<(String? id, String name)?> findUser(String phone) async {
    final d = phone.replaceAll(RegExp(r'\D'), '');
    if (!remote) {
      for (final u in Store.users.value) {
        if (u.$2.replaceAll(RegExp(r'\D'), '').endsWith(d)) return (null, u.$1);
      }
      return null;
    }
    return Remote.findUser(phone);
  }

  /// Назначить сотрудника или поменять права.
  static Future<void> setStaff(AdminAccess a) async {
    if (!remote) {
      final d = a.phone.replaceAll(RegExp(r'\D'), '');
      final exists = Store.admins.value.any(
        (x) => x.phone.replaceAll(RegExp(r'\D'), '') == d,
      );
      Store.admins.value = exists
          ? [
              for (final x in Store.admins.value)
                if (x.phone.replaceAll(RegExp(r'\D'), '') == d) a else x,
            ]
          : [...Store.admins.value, a];
      return;
    }
    await Remote.setStaff(a.userId!, a.role);
  }

  static Future<void> removeStaff(AdminAccess a) async {
    if (!remote) {
      Store.admins.value = [
        for (final x in Store.admins.value)
          if (x.phone != a.phone) x,
      ];
      return;
    }
    await Remote.removeStaff(a.userId!);
  }

  /// Решение по очереди проверки. decision: approved | rejected | need_info.
  static Future<void> review(
    ReviewItem it,
    String decision, {
    String note = '',
  }) async {
    if (!remote) return;
    switch (it.kind) {
      case ReviewKind.request:
        await Remote.rpc('review_application', {
          'p_id': it.id,
          'p_decision': decision,
          'p_note': note,
        });
      case ReviewKind.details:
        await Remote.rpc('review_payout_details', {
          'p_id': it.id,
          'p_decision': decision,
          'p_note': note,
        });
      case ReviewKind.receipt:
        await Remote.rpc('review_receipt', {
          'p_id': it.id,
          'p_decision': decision == 'approved' ? 'confirmed' : 'rejected',
          'p_note': note,
        });
      case ReviewKind.volunteer:
        await Remote.rpc('review_volunteer_claim', {
          'p_id': it.id,
          'p_decision': decision,
          'p_note': note,
        });
    }
  }

  /// Вложения записи из очереди: (вид, ссылка). Демо — пусто.
  static Future<List<(String, String)>> attachments(ReviewItem it) async {
    if (!remote) return const [];
    final column = switch (it.kind) {
      ReviewKind.request => 'application_id',
      ReviewKind.receipt => 'donation_id',
      ReviewKind.volunteer => 'volunteer_claim_id',
      ReviewKind.details => null,
    };
    if (column == null) return const [];
    return Remote.attachmentsOf(column, it.id);
  }
}
