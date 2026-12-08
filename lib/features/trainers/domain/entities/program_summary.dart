import 'package:equatable/equatable.dart';

/// Следующий невыполненный тренировочный день (`program_summary.next_day`).
class NextProgramDay extends Equatable {
  const NextProgramDay({
    required this.weekNumber,
    required this.dayNumber,
    required this.dayKey,
  });

  final int weekNumber;
  final int dayNumber;

  /// Может быть пустым: тогда «Далее» показывается, но открыть день нельзя.
  final String dayKey;

  @override
  List<Object?> get props => [weekNumber, dayNumber, dayKey];
}

/// Сводка программы тренера для карточки S-09 (`program_summary`, BE-0.4).
class ProgramSummary extends Equatable {
  const ProgramSummary({
    required this.programId,
    required this.name,
    required this.nameRu,
    required this.totalTrainingDays,
    required this.completedDays,
    this.nextDay,
    this.lastCompletedAt,
    this.hasLeaderboardNext = false,
  });

  final String programId;

  /// Может быть пустым.
  final String name;

  /// Может быть пустым: тогда берётся [name].
  final String nameRu;
  final int totalTrainingDays;
  final int completedDays;

  /// `null` — всё выполнено или тренировочных дней нет.
  final NextProgramDay? nextDay;

  /// `null` — ещё ни одной отметки или источник не знает дат.
  final DateTime? lastCompletedAt;

  /// В следующем дне есть комплекс Арены (🏆).
  final bool hasLeaderboardNext;

  /// Доля выполненного 0…1. Без тренировочных дней — 0.
  double get progress => totalTrainingDays <= 0
      ? 0
      : (completedDays / totalTrainingDays).clamp(0, 1).toDouble();

  @override
  List<Object?> get props => [
    programId,
    name,
    nameRu,
    totalTrainingDays,
    completedDays,
    nextDay,
    lastCompletedAt,
    hasLeaderboardNext,
  ];
}
