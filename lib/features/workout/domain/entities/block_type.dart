/// Тип блока тренировки (`block_type`, `docs/domain/programs.md`).
///
/// `single` — упражнение без группы. Тип, которого приложение не знает (его
/// добавили на сервере раньше, чем в приложении), — [unknown]: экран не падает,
/// а показывает запасную подпись «Блок». `ladder`, `death_by` и `complex`
/// бэкенд не знает (A-4, MOB-0.3): такие ключи тоже дают [unknown].
enum BlockType {
  single('single'),
  emom('emom'),
  amrap('amrap'),
  forTime('for_time'),
  intervals('intervals'),
  chipper('chipper'),
  superset('superset'),
  skillWork('skill_work'),
  strength('strength'),
  conditioning('conditioning'),
  gymnastics('gymnastics'),
  weightlifting('weightlifting'),

  /// Заметка тренера (F11): только текст в `instruction`, без упражнений, таймера
  /// и Арены. Показывается стикером тренера.
  note('note'),
  unknown('');

  const BlockType(this.key);

  /// Значение `block_type` в API.
  final String key;

  /// Тип по ключу API; пустой, `null` и незнакомый ключ — [unknown].
  static BlockType fromKey(String? key) {
    for (final type in values) {
      if (type != unknown && type.key == key) return type;
    }
    return unknown;
  }

  /// Упражнение без группы: показывается как обычное упражнение в нейтральной
  /// карточке, без подписи типа.
  bool get isSingle => this == single;

  /// Заметка тренера: не тренировка, день из одних заметок — отдых (R-11.4).
  bool get isNote => this == note;
}
