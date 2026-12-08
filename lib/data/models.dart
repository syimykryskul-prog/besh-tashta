// Модели прототипа. Позже их будут заполнять данные из Supabase.

/// Статус участника: Красавчик/Красавица → Сейтек → Семетей → Манас.
enum Status { krasavchik, seitek, semetei, manas }

/// Кто участник: мужчина, женщина или компания.
/// Первый статус: мужчинам «Красавчик», женщинам «Красавица».
enum Gender { male, female, company }

/// Сколько «Беш Ташта» даёт сумма: 100 сом = 1 Беш Ташта.
int beshTashtaFor(int som) => som ~/ 100;

/// Статус благотворителя по общей сумме пожертвований (сом).
Status donorStatus(int totalSom) {
  if (totalSom > 1000000) return Status.manas;
  if (totalSom > 200000) return Status.semetei;
  if (totalSom > 50000) return Status.seitek;
  return Status.krasavchik;
}

/// Статус волонтёра по числу проектов.
Status volunteerStatus(int projects) {
  if (projects > 200) return Status.manas;
  if (projects > 50) return Status.semetei;
  if (projects > 10) return Status.seitek;
  return Status.krasavchik;
}

enum Category { treatment, housing, food, study }

class Fundraiser {
  const Fundraiser({
    required this.id,
    required this.name,
    required this.city,
    required this.category,
    required this.collected,
    required this.goal,
    required this.donors,
    required this.story,
    this.urgent = false,
    this.closedByAdmin = false,
  });

  final String id;
  final String name;
  final String city;
  final Category category;
  final int collected;
  final int goal;
  final int donors;
  final String story;
  final bool urgent;

  /// Администратор закрыл сбор вручную.
  final bool closedByAdmin;

  /// Закрыт: вся сумма собрана или закрыт администратором.
  /// Такие сборы автоматически попадают во вкладку «Закрытые».
  bool get isClosed => closedByAdmin || collected >= goal;

  double get progress => goal == 0 ? 0 : (collected / goal).clamp(0, 1);

  Fundraiser copyWith({int? collected, int? donors, bool? closedByAdmin}) =>
      Fundraiser(
        id: id,
        name: name,
        city: city,
        category: category,
        collected: collected ?? this.collected,
        goal: goal,
        donors: donors ?? this.donors,
        story: story,
        urgent: urgent,
        closedByAdmin: closedByAdmin ?? this.closedByAdmin,
      );
}

class RatingEntry {
  const RatingEntry(this.name, this.value, this.gender);
  final String name;

  /// Сумма в сомах (благотворители) или число проектов (волонтёры).
  final int value;
  final Gender gender;
}

enum NotificationKind { thanks, fundraiser, news, application }

class AppNotification {
  const AppNotification(this.kind, this.title, this.text, this.time);
  final NotificationKind kind;
  final String title;
  final String text;
  final DateTime time;
}

class Partner {
  const Partner(this.id, this.name, this.kind, this.offer, this.cost);
  final String id;
  final String name;

  /// Вид деятельности: кафе, аптека и т.п.
  final String kind;

  /// Что получает участник, например «Скидка 10%».
  final String offer;

  /// Сколько Беш Ташта стоит скидка.
  final int cost;
}

enum AdminRole { owner, editor, viewer }

class AdminAccess {
  const AdminAccess(this.name, this.phone, this.role);
  final String name;
  final String phone;
  final AdminRole role;
}

class NewsItem {
  const NewsItem(this.date, this.title, this.text);
  final DateTime date;
  final String title;
  final String text;
}

enum DonationState { counted, pending }

class Donation {
  const Donation(this.target, this.method, this.amount, this.state);
  final String target;
  final String method;
  final int amount;
  final DonationState state;
}

enum ReviewKind { request, details, receipt, volunteer }

class ReviewItem {
  const ReviewItem(
    this.id,
    this.kind,
    this.title,
    this.sub,
    this.note, {
    this.photos = 0,
    this.videos = 0,
    this.docs = 0,
  });
  final String id;
  final ReviewKind kind;
  final String title;
  final String sub;
  final String note;

  /// Вложения заявки: фото, видеообращения, документы.
  final int photos;
  final int videos;
  final int docs;

  bool get hasEvidence => photos + videos + docs > 0;
}

class FundReport {
  const FundReport(
    this.name,
    this.open,
    this.goal,
    this.collected,
    this.paidOut,
    this.donors,
  );
  final String name;
  final bool open;
  final int goal;
  final int collected;
  final int paidOut;
  final int donors;
}
