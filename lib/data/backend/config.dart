/// Настройки подключения к серверу.
///
/// Задаются при сборке, в коде ключей нет:
///
/// ```
/// flutter run \
///   --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
///   --dart-define=SUPABASE_ANON_KEY=eyJ... \
///   --dart-define=ELQR_MOCK=true      # тестовая оплата без банка
///   --dart-define=PUSH=true           # после flutterfire configure
/// ```
///
/// Без SUPABASE_URL приложение работает в демо-режиме на тестовых данных
/// (как прототип) — так запускаются и тесты.
class BackendConfig {
  static const url = String.fromEnvironment('SUPABASE_URL');
  static const anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// Сервер в тестовом режиме ELQR: в окне оплаты есть кнопка
  /// «Оплатить (тест)» (функция elqr-mock-pay).
  static const elqrMock = bool.fromEnvironment('ELQR_MOCK');

  /// Push-уведомления через Firebase. Включать после того, как в проект
  /// добавлены google-services.json и GoogleService-Info.plist.
  static const push = bool.fromEnvironment('PUSH');

  /// Длина кода из SMS (Supabase Auth по умолчанию — 6 цифр).
  static const otpLength = int.fromEnvironment('OTP_LENGTH', defaultValue: 6);

  static bool get enabled => url.isNotEmpty && anonKey.isNotEmpty;
}
