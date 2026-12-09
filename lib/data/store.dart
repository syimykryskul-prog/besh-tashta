import 'package:flutter/foundation.dart';

import 'mock_data.dart';
import 'models.dart';

/// Изменяемые данные прототипа (позже — таблицы Supabase).
class Store {
  static final ValueNotifier<List<Fundraiser>> fundraisers = ValueNotifier(
    List.of(MockData.fundraisers),
  );

  static final ValueNotifier<List<NewsItem>> news = ValueNotifier(
    List.of(MockData.news),
  );

  static final ValueNotifier<List<AppNotification>> notifications =
      ValueNotifier(List.of(MockData.notifications));

  static final ValueNotifier<int> unread = ValueNotifier(2);

  /// Засчитанные пожертвования текущего пользователя, сом.
  static final ValueNotifier<int> donated = ValueNotifier(3500);

  /// Потрачено Беш Ташта у партнёров.
  static final ValueNotifier<int> spent = ValueNotifier(0);

  static final ValueNotifier<List<AdminAccess>> admins = ValueNotifier(
    List.of(MockData.admins),
  );

  /// Вещи, которые предложили благотворители.
  static final ValueNotifier<List<ItemOffer>> itemOffers = ValueNotifier(
    List.of(MockData.itemOffers),
  );

  /// Предложения помощи делом.
  static final ValueNotifier<List<ServiceOffer>> serviceOffers = ValueNotifier(
    List.of(MockData.serviceOffers),
  );

  /// Ежемесячная подписка текущего пользователя, сом (null — нет).
  static final ValueNotifier<int?> subscription = ValueNotifier(null);

  /// Баланс: 100 сом = 1 Беш Ташта, минус потраченные.
  static int get beshTashta => beshTashtaFor(donated.value) - spent.value;

  static void reset() {
    fundraisers.value = List.of(MockData.fundraisers);
    news.value = List.of(MockData.news);
    notifications.value = List.of(MockData.notifications);
    unread.value = 2;
    donated.value = 3500;
    spent.value = 0;
    admins.value = List.of(MockData.admins);
    itemOffers.value = List.of(MockData.itemOffers);
    serviceOffers.value = List.of(MockData.serviceOffers);
    subscription.value = null;
  }

  static void notify(AppNotification n) {
    notifications.value = [n, ...notifications.value];
    unread.value = unread.value + 1;
  }

  /// Пожертвование через ELQR: сумма засчитывается сразу.
  /// Если собрана вся сумма — сбор автоматически становится закрытым.
  static void donate(String fundraiserId, int amount, String thanksText) {
    fundraisers.value = [
      for (final f in fundraisers.value)
        if (f.id == fundraiserId)
          f.copyWith(collected: f.collected + amount, donors: f.donors + 1)
        else
          f,
    ];
    donated.value = donated.value + amount;
    notify(
      AppNotification(
        NotificationKind.thanks,
        'Рахмат!',
        thanksText,
        DateTime.now(),
      ),
    );
  }

  static void closeFundraiser(String id) {
    fundraisers.value = [
      for (final f in fundraisers.value)
        if (f.id == id) f.copyWith(closedByAdmin: true) else f,
    ];
  }

  static void addFundraiser(Fundraiser f) {
    fundraisers.value = [f, ...fundraisers.value];
    notify(
      AppNotification(
        NotificationKind.fundraiser,
        'Новый сбор: ${f.name}',
        f.story,
        DateTime.now(),
      ),
    );
  }

  static void addNews(NewsItem n) {
    news.value = [n, ...news.value];
    notify(
      AppNotification(NotificationKind.news, n.title, n.text, DateTime.now()),
    );
  }

  static bool redeem(Partner p) {
    if (beshTashta < p.cost) return false;
    spent.value = spent.value + p.cost;
    return true;
  }

  static void offerItem(ItemOffer o) {
    itemOffers.value = [o, ...itemOffers.value];
  }

  static void _updateItem(String id, ItemOffer Function(ItemOffer) f) {
    itemOffers.value = [
      for (final o in itemOffers.value)
        if (o.id == id) f(o) else o,
    ];
  }

  /// Админ принял вещь и оценил её. Оценка идёт в рейтинг и в лепёшки.
  static void acceptItem(String id, int value) {
    final o = itemOffers.value.firstWhere((o) => o.id == id);
    _updateItem(
      id,
      (o) => o.copyWith(state: OfferState.accepted, value: value),
    );
    if (o.mine) {
      donated.value = donated.value + value;
      notify(
        AppNotification(
          NotificationKind.thanks,
          'Рахмат! Вещь принята',
          'Фонд принял: ${o.description}. Оценка $value сом засчитана в рейтинг, '
              '+${beshTashtaFor(value)} ${lepeshkaWord(beshTashtaFor(value))}.',
          DateTime.now(),
        ),
      );
    }
  }

  static void deliverItem(String id) =>
      _updateItem(id, (o) => o.copyWith(state: OfferState.delivered));

  static void rejectItem(String id) =>
      _updateItem(id, (o) => o.copyWith(state: OfferState.rejected));

  static void offerService(ServiceOffer s) {
    serviceOffers.value = [s, ...serviceOffers.value];
  }

  static void addReport(String fundraiserId, ReportEntry e) {
    fundraisers.value = [
      for (final f in fundraisers.value)
        if (f.id == fundraiserId) f.copyWith(report: [...f.report, e]) else f,
    ];
  }
}
