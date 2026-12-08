import 'package:flutter/foundation.dart';

/// Состояние входа в прототипе (позже — Supabase Auth по номеру телефона).
class Session {
  /// null — пользователь ещё не вошёл (или смотрит как гость).
  static final ValueNotifier<UserProfile?> user = ValueNotifier(null);

  /// Пройден ли экран приветствия (вошёл или выбрал «без входа»).
  static final ValueNotifier<bool> started = ValueNotifier(false);

  /// Отправленная заявка нуждающегося, если есть.
  static final ValueNotifier<SubmittedApplication?> application = ValueNotifier(
    null,
  );

  static void reset() {
    user.value = null;
    started.value = false;
    application.value = null;
  }
}

class UserProfile {
  const UserProfile({
    required this.phone,
    required this.name,
    required this.city,
    required this.isDonor,
    required this.isVolunteer,
    required this.isNeedy,
    required this.showName,
  });

  final String phone;
  final String name;
  final String city;
  final bool isDonor;
  final bool isVolunteer;
  final bool isNeedy;
  final bool showName;
}

class SubmittedApplication {
  const SubmittedApplication({
    required this.name,
    required this.photos,
    required this.videos,
    required this.docs,
  });
  final String name;
  final int photos;
  final int videos;
  final int docs;
}
