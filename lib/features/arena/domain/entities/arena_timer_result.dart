/// Итог таймера (F2) для предзаполнения ввода результата (S-17). Простой класс
/// без зависимости от фичи таймера: таймер отдаёт эти поля, день передаёт их сюда.
class ArenaTimerResult {
  const ArenaTimerResult({this.timeSec, this.isCapped = false, this.rounds});

  /// Время финиша (For Time).
  final int? timeSec;

  /// Кэп истёк до финиша: ввод переключается на повторы.
  final bool isCapped;

  /// Раунды тап-счётчика (AMRAP).
  final int? rounds;
}
