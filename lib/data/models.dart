// Модели прототипа. Позже их будут заполнять данные из Supabase.

/// Статус участника: Красавчик → Сейтек → Семетей → Манас.
enum Status { krasavchik, seitek, semetei, manas }

/// Статус жертвователя по общей сумме пожертвований (сом).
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

  double get progress => goal == 0 ? 0 : (collected / goal).clamp(0, 1);
}

class RatingEntry {
  const RatingEntry(this.name, this.value, this.status);
  final String name;

  /// Сумма в сомах (жертвователи) или число проектов (волонтёры).
  final int value;
  final Status status;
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
