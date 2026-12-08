/// Режим таймера (F2). Выбирается по типу блока в `TimerConfig.fromBlock`.
enum TimerMode {
  /// Секундомер вверх с кэпом и счётчиком раундов (тап).
  forTime('for_time'),

  /// Обратный отсчёт длительности блока и тап-счётчик раундов.
  amrap('amrap'),

  /// Интервалы по минуте.
  emom('emom'),

  /// Работа / отдых.
  intervals('intervals'),

  /// Секундомер вверх: чиппер, кондиция и блоки без нужных параметров.
  stopwatch('stopwatch'),

  /// Таймер отдыха: 60, 90, 120, 180 с или свой.
  rest('rest');

  const TimerMode(this.key);

  /// Ключ для сохранения на диске.
  final String key;

  static TimerMode? fromKey(String? key) {
    for (final mode in values) {
      if (mode.key == key) return mode;
    }
    return null;
  }

  /// Цифры растут (секундомер), а не убывают.
  bool get countsUp => this == forTime || this == stopwatch;

  /// Раунды считает атлет тапом.
  bool get hasTapCounter => this == forTime || this == amrap;
}
