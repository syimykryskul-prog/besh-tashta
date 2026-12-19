import 'package:flutter/foundation.dart';

import 'backend/config.dart';
import 'models.dart';
import 'store.dart';

/// Кто вошёл. С сервером заполняется из Supabase Auth и `me()`
/// (lib/data/backend/remote.dart), в демо-режиме — экраном входа.
class Session {
  /// null — пользователь ещё не вошёл (или смотрит как гость).
  static final ValueNotifier<UserProfile?> user = ValueNotifier(null);

  /// Пройден ли экран приветствия (вошёл или выбрал «без входа»).
  static final ValueNotifier<bool> started = ValueNotifier(false);

  /// Отправленная заявка нуждающегося, если есть.
  static final ValueNotifier<SubmittedApplication?> application = ValueNotifier(
    null,
  );

  /// Права в кабинете с сервера (`staff.role`).
  static AdminRole? serverRole;

  static void reset() {
    serverRole = null;
    user.value = null;
    started.value = false;
    application.value = null;
    if (BackendConfig.enabled) {
      // С сервером общие данные остаются, убираем только личное.
      Store.clearPersonal();
      Store.clearStaff();
    } else {
      Store.reset();
    }
  }

  /// Права текущего пользователя в кабинете администратора (null — нет доступа).
  static AdminRole? get adminRole {
    final u = user.value;
    if (u == null) return null;
    if (BackendConfig.enabled) return serverRole;
    for (final a in Store.admins.value) {
      if (a.phone.replaceAll(' ', '') == u.phone.replaceAll(' ', '')) {
        return a.role;
      }
    }
    return null;
  }

  /// Демо-вход владельцем фонда (для показа прототипа).
  static void demoOwner() {
    user.value = const UserProfile(
      phone: '+996 700 000 001',
      name: 'Сыймык Р.',
      city: 'Бишкек',
      gender: Gender.male,
      about: 'Основатель фонда «Беш Ташта».',
      isDonor: true,
      isVolunteer: true,
      isNeedy: false,
      showName: true,
    );
    started.value = true;
  }
}

class UserProfile {
  const UserProfile({
    this.id,
    this.nickname,
    this.avatarUrl,
    required this.phone,
    required this.name,
    required this.city,
    required this.gender,
    this.about = '',
    this.photo,
    this.inn = '',
    this.contactPerson = '',
    required this.isDonor,
    required this.isVolunteer,
    required this.isNeedy,
    required this.showName,
  });

  /// id на сервере (null в демо-режиме).
  final String? id;

  /// Псевдоним: виден вместо имени, если «показывать имя» выключено.
  final String? nickname;

  /// Фото профиля с сервера.
  final String? avatarUrl;
  final String phone;
  final String name;
  final String city;
  final Gender gender;

  /// «О себе» — видно другим пользователям.
  final String about;

  /// Фото профиля (байты картинки).
  final Uint8List? photo;

  /// Для компаний: ИНН и контактное лицо.
  final String inn;
  final String contactPerson;
  bool get isCompany => gender == Gender.company;
  final bool isDonor;
  final bool isVolunteer;
  final bool isNeedy;
  final bool showName;

  UserProfile copyWith({
    String? name,
    String? about,
    Uint8List? photo,
    Gender? gender,
  }) => UserProfile(
    id: id,
    nickname: nickname,
    avatarUrl: avatarUrl,
    phone: phone,
    name: name ?? this.name,
    city: city,
    gender: gender ?? this.gender,
    about: about ?? this.about,
    photo: photo ?? this.photo,
    inn: inn,
    contactPerson: contactPerson,
    isDonor: isDonor,
    isVolunteer: isVolunteer,
    isNeedy: isNeedy,
    showName: showName,
  );
}

class SubmittedApplication {
  const SubmittedApplication({
    required this.name,
    required this.photos,
    required this.videos,
    required this.docs,
    this.id,
    this.state = ApplicationState.pending,
    this.note = '',
    this.fundraiserId,
  });

  /// id заявки на сервере.
  final String? id;
  final ApplicationState state;

  /// Что дослать или почему отказ (пишет фонд).
  final String note;

  /// Сбор, созданный по заявке.
  final String? fundraiserId;
  final String name;
  final int photos;
  final int videos;
  final int docs;
}
