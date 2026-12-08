/// Настройки блока комплекса (`block` в рейтинге). Упражнения не разбираются:
/// Арене они не нужны, их показывает день программы.
class LeaderboardBlock {
  const LeaderboardBlock({
    this.blockType,
    this.rounds,
    this.timeCapSec,
    this.durationSec,
    this.instruction,
  });

  /// `for_time`, `amrap`, … — строкой: новый тип на бэкенде не ломает разбор.
  final String? blockType;
  final int? rounds;

  /// Кэп по времени. Есть — для `time` доступен «Не уложился в кэп».
  final int? timeCapSec;
  final int? durationSec;
  final String? instruction;
}
