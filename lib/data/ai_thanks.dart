import 'models.dart';

import 'dart:math';

/// Тёплые слова после пожертвования.
///
/// В прототипе — набор шаблонов. В настоящем приложении сервер (Supabase
/// Edge Function) будет просить ИИ написать короткое личное сообщение
/// с учётом имени, суммы, сбора и статуса благотворителя, и присылать его
/// push-уведомлением. Ключ ИИ хранится только на сервере, не в приложении.
class AiThanks {
  static final _rnd = Random();

  /// Один и тот же текст на русском и кыргызском (ru, ky),
  /// чтобы уведомление показывалось на языке, который выбран в приложении.
  static (String, String) generateBoth({
    String? name,
    required int amount,
    required String target,
    required int beshTashta,
    String? honoree,
  }) {
    final i = _rnd.nextInt(3);
    String one(String lang) {
      final t = generate(
        lang: lang,
        name: name,
        amount: amount,
        target: target,
        beshTashta: beshTashta,
        index: i,
      );
      if (honoree == null) return t;
      return lang == 'ky'
          ? '$t\n$honoree урматына жасалган жардам.'
          : '$t\nПожертвование сделано в честь: $honoree.';
    }

    return (one('ru'), one('ky'));
  }

  static String generate({
    int? index,
    required String lang,
    required String? name,
    required int amount,
    required String target,
    required int beshTashta,
  }) {
    final who = (name == null || name.isEmpty) ? null : name.split(' ').first;
    final som = _fmt(amount);
    final ru = <String>[
      '${who != null ? '$who, ' : ''}рахмат! Ваши $som сом уже работают: сбор «$target» стал ближе к цели. Такие поступки и делают нас народом.',
      '${who != null ? '$who, ' : ''}спасибо от всего сердца! $som сом для «$target» — это чья-то надежда на завтра. Вы получили +$beshTashta ${lepeshkaWord(beshTashta)}.',
      'Доброе дело сделано${who != null ? ', $who' : ''}! Благодаря вам у «$target» на $som сом больше. Пусть добро вернётся к вам вдвойне.',
    ];
    final ky = <String>[
      '${who != null ? '$who, ' : ''}чоң рахмат! Сиздин $som сомуңуз «$target» чогултуусун максатка жакындатты. Ушундай иштер бизди эл кылат.',
      '${who != null ? '$who, ' : ''}жүрөгүбүздөн ыраазыбыз! «$target» үчүн $som сом — кимдир бирөөнүн эртеңкиге үмүтү. Сизге +$beshTashta нан.',
      'Жакшылык жасалды${who != null ? ', $who' : ''}! Сиздин аркаңызда «$target» $som сомго көбөйдү. Жакшылыгыңыз өзүңүзгө эки эсе болуп кайтсын.',
    ];
    final list = lang == 'ky' ? ky : ru;
    return list[(index ?? _rnd.nextInt(list.length)) % list.length];
  }

  static String _fmt(int n) {
    final s = n.toString();
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(' ');
      b.write(s[i]);
    }
    return b.toString();
  }
}
