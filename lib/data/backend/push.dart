import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'config.dart';
import 'remote.dart';

/// Push-уведомления (FCM).
///
/// Сервер шлёт личные уведомления на токены из `push_tokens`, а рассылки —
/// в темы `all_ru` / `all_ky`. Включается флагом `--dart-define=PUSH=true`
/// после `flutterfire configure` (google-services.json и
/// GoogleService-Info.plist). Без флага ничего не делает.
///
/// Токены берутся через getToken/onTokenRefresh: сервер (push-dispatch)
/// шлёт по регистрационному токену FCM HTTP v1. Новый способ по FID
/// (register/onRegistered) в Firebase пока выключен по умолчанию.
// ignore_for_file: deprecated_member_use
class Push {
  static bool _ready = false;
  static String _topic = 'all_ru';

  static Future<void> init() async {
    if (!BackendConfig.push) return;
    try {
      await Firebase.initializeApp();
      final m = FirebaseMessaging.instance;
      await m.requestPermission();
      _ready = true;
      m.onTokenRefresh.listen((t) => _save(t));
      await m.subscribeToTopic(_topic);
      await register();
    } catch (e) {
      debugPrint('Push выключен: $e');
    }
  }

  /// Сохранить токен устройства для вошедшего пользователя.
  static Future<void> register() async {
    if (!_ready || Remote.uid == null) return;
    final t = await FirebaseMessaging.instance.getToken();
    if (t != null) await _save(t);
  }

  static Future<void> _save(String token) async {
    try {
      await Remote.savePushToken(token, _platform);
    } catch (e) {
      debugPrint('push token: $e');
    }
  }

  static String get _platform => kIsWeb
      ? 'web'
      : defaultTargetPlatform == TargetPlatform.iOS
      ? 'ios'
      : 'android';

  /// Рассылки приходят на языке приложения.
  static Future<void> setLang(String lang) async {
    final next = lang == 'ky' ? 'all_ky' : 'all_ru';
    if (!_ready || next == _topic) {
      _topic = next;
      return;
    }
    final m = FirebaseMessaging.instance;
    await m.unsubscribeFromTopic(_topic);
    _topic = next;
    await m.subscribeToTopic(_topic);
  }

  /// При выходе: токен больше не привязан к пользователю.
  static Future<void> unregister() async {
    if (!_ready) return;
    try {
      final t = await FirebaseMessaging.instance.getToken();
      if (t != null) {
        await Remote.db.from('push_tokens').delete().eq('token', t);
      }
    } catch (e) {
      debugPrint('push unregister: $e');
    }
  }
}
