import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Ошибка сервера с машинным кодом.
///
/// Функции базы и Edge Functions отвечают текстом «код: сообщение»
/// (`too_low: минимальная ставка 46 000 сом`). Приложение показывает
/// свой перевод по коду, а если кода не знает — сообщение сервера.
class AppError implements Exception {
  const AppError(this.code, this.message);

  /// auth_required, blocked, forbidden, not_found, invalid, too_low, ended,
  /// fundraiser_closed, not_enough_nan, already_paid, conflict,
  /// bank_unavailable, network, server_error.
  final String code;
  final String message;

  static final _coded = RegExp(r'^([a-z_]+):\s*(.*)$', dotAll: true);

  static AppError from(Object e) {
    if (e is AppError) return e;
    if (e is PostgrestException) {
      // Повтор уникального ключа (жалоба на тот же сбор и т.п.).
      if (e.code == '23505') return AppError('conflict', e.message);
      if (e.code == '42501') return AppError('forbidden', e.message);
      return _parse(e.message);
    }
    if (e is FunctionException) {
      final d = e.details;
      if (d is Map && d['error'] is String) {
        return AppError(d['error'] as String, '${d['message'] ?? ''}');
      }
      return AppError(e.status >= 500 ? 'server_error' : 'invalid', '$d');
    }
    if (e is AuthException) {
      final m = e.message.toLowerCase();
      if (m.contains('expired') || m.contains('invalid')) {
        return AppError('bad_code', e.message);
      }
      if (m.contains('rate') || e.statusCode == '429') {
        return AppError('too_many', e.message);
      }
      return AppError('auth', e.message);
    }
    if (e is StorageException) return _parse(e.message);
    // Без dart:io, чтобы собиралась и веб-версия.
    final t = e.toString();
    if (e is TimeoutException ||
        t.contains('SocketException') ||
        t.contains('ClientException') ||
        t.contains('Failed host lookup') ||
        t.contains('Connection refused')) {
      return const AppError('network', 'Нет соединения с сервером');
    }
    return AppError('server_error', e.toString());
  }

  static AppError _parse(String text) {
    final m = _coded.firstMatch(text);
    if (m == null) return AppError('server_error', text);
    return AppError(m.group(1)!, m.group(2)!.trim());
  }

  /// Текст для пользователя.
  String text(String lang) {
    final ky = lang == 'ky';
    return switch (code) {
      'network' =>
        ky
            ? 'Интернет жок. Байланышты текшерип, кайра аракет кылыңыз.'
            : 'Нет интернета. Проверьте связь и попробуйте ещё раз.',
      'auth_required' => ky ? 'Адегенде кириңиз.' : 'Сначала войдите.',
      'blocked' =>
        ky
            ? 'Аккаунтуңуз бөгөттөлгөн. Фонд менен байланышыңыз.'
            : 'Ваш аккаунт заблокирован. Свяжитесь с фондом.',
      'forbidden' => ky ? 'Буга укугуңуз жок.' : 'Нет прав на это действие.',
      'not_found' => ky ? 'Табылган жок.' : 'Не найдено.',
      'fundraiser_closed' =>
        ky ? 'Бул чогултуу жабылган.' : 'Этот сбор уже закрыт.',
      'not_enough_nan' => ky ? 'Нан жетишсиз.' : 'Не хватает лепёшек.',
      'already_paid' => ky ? 'Мурда төлөнгөн.' : 'Уже оплачено.',
      'conflict' => ky ? 'Мурда жөнөтүлгөн.' : 'Уже отправлено.',
      'bad_code' =>
        ky ? 'Код туура эмес же эскирген.' : 'Неверный или устаревший код.',
      'too_many' =>
        ky
            ? 'Өтө көп аракет. Бир аздан кийин кайталаңыз.'
            : 'Слишком много попыток. Повторите чуть позже.',
      'bank_unavailable' =>
        ky
            ? 'Банк жооп берген жок. Бир мүнөттөн кийин кайталаңыз.'
            : 'Банк не ответил. Попробуйте через минуту.',
      _ when message.isNotEmpty => message,
      _ => ky ? 'Ката чыкты.' : 'Что-то пошло не так.',
    };
  }

  @override
  String toString() => '$code: $message';
}
