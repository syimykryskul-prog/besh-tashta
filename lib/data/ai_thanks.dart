import 'dart:math';

/// Тёплые слова после пожертвования.
///
/// В прототипе — набор шаблонов. В настоящем приложении сервер (Supabase
/// Edge Function) будет просить ИИ написать короткое личное сообщение
/// с учётом имени, суммы, сбора и статуса благотворителя, и присылать его
/// push-уведомлением. Ключ ИИ хранится только на сервере, не в приложении.
class AiThanks {
  static final _rnd = Random();

  static String generate({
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
      '${who != null ? '$who, ' : ''}спасибо от всего сердца! $som сом для «$target» — это чья-то надежда на завтра. Вы получили +$beshTashta ${_lepeshka(beshTashta)}.',
      'Доброе дело сделано${who != null ? ', $who' : ''}! Благодаря вам у «$target» на $som сом больше. Пусть добро вернётся к вам вдвойне.',
    ];
    final ky = <String>[
      '${who != null ? '$who, ' : ''}чоң рахмат! Сиздин $som сомуңуз «$target» чогултуусун максатка жакындатты. Ушундай иштер бизди эл кылат.',
      '${who != null ? '$who, ' : ''}жүрөгүбүздөн ыраазыбыз! «$target» үчүн $som сом — кимдир бирөөнүн эртеңкиге үмүтү. Сизге +$beshTashta нан.',
      'Жакшылык жасалды${who != null ? ', $who' : ''}! Сиздин аркаңызда «$target» $som сомго көбөйдү. Жакшылыгыңыз өзүңүзгө эки эсе болуп кайтсын.',
    ];
    final list = lang == 'ky' ? ky : ru;
    return list[_rnd.nextInt(list.length)];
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

/// Русское склонение: 1 лепёшка, 2 лепёшки, 5 лепёшек.
String _lepeshka(int n) {
  final m10 = n % 10, m100 = n % 100;
  if (m10 == 1 && m100 != 11) return 'лепёшка';
  if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return 'лепёшки';
  return 'лепёшек';
}
