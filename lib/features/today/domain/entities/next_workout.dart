import 'package:equatable/equatable.dart';
import 'package:mentorix_app/features/workout/domain/entities/block_type.dart';

/// Что показывает карточка тренера в «Следующей тренировке» (F7).
enum NextWorkoutKind {
  /// Есть первый невыполненный тренировочный день (R-10.6).
  next,

  /// Тренер ещё не назначил программу.
  noProgram,

  /// Все тренировочные дни выполнены.
  finished,
}

/// Карточка карусели «Следующая тренировка»: один тренер.
class NextWorkout extends Equatable {
  const NextWorkout({
    required this.trainerId,
    required this.trainerName,
    required this.kind,
    this.programName = '',
    this.programNameRu = '',
    this.weekNumber = 0,
    this.dayNumber = 0,
    this.dayKey = '',
    this.completedDays = 0,
    this.totalDays = 0,
    this.blockTypes = const [],
  });

  final String trainerId;
  final String trainerName;
  final NextWorkoutKind kind;
  final String programName;
  final String programNameRu;
  final int weekNumber;
  final int dayNumber;
  final String dayKey;
  final int completedDays;
  final int totalDays;

  /// Типы групповых блоков дня — чипы на карточке.
  final List<BlockType> blockTypes;

  bool get hasProgram => kind != NextWorkoutKind.noProgram;

  @override
  List<Object?> get props => [
    trainerId,
    trainerName,
    kind,
    programName,
    programNameRu,
    weekNumber,
    dayNumber,
    dayKey,
    completedDays,
    totalDays,
    blockTypes,
  ];
}
