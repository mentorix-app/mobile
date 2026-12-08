/// Тип результата Арены (`score_type`, F1 «Типы результата»). Задаётся тренером
/// при включении Арены и после первого результата не меняется (R-1.4).
enum ScoreType {
  /// мм:сс или «не уложился в кэп» + повторы. Меньше — лучше.
  time('time'),

  /// Раунды + повторы (AMRAP). Больше — лучше.
  roundsReps('rounds_reps'),

  /// Повторы. Больше — лучше.
  reps('reps'),

  /// Килограммы, шаг 0,25. Больше — лучше.
  loadKg('load_kg'),

  /// Метры. Больше — лучше.
  distanceM('distance_m'),

  /// Килокалории. Больше — лучше.
  calories('calories');

  const ScoreType(this.wire);

  /// Значение в API.
  final String wire;

  /// Неизвестное значение (новый тип на бэкенде) — `null`: строку с ним
  /// показать нечем, разбор её пропускает.
  static ScoreType? fromWire(Object? value) {
    for (final type in values) {
      if (type.wire == value) return type;
    }
    return null;
  }
}
