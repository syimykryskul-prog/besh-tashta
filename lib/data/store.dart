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
}
