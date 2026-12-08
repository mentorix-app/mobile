import 'package:mentorix_app/features/today/domain/entities/next_workout.dart';
import 'package:mentorix_app/features/today/domain/failures/today_failure.dart';
import 'package:mentorix_app/features/today/domain/repositories/next_workout_source.dart';
import 'package:mentorix_app/features/workout/domain/entities/trainer_program.dart';
import 'package:mentorix_app/features/workout/domain/failures/workout_failure.dart';
import 'package:mentorix_app/features/workout/domain/repositories/workout_repository.dart';
import 'package:mentorix_app/features/workout/domain/usecases/find_next_workout_day.dart';

/// Адаптер к существующему `WorkoutRepository` (только чтение): тренеры, затем
/// программы всех тренеров параллельно, следующий день — `FindNextWorkoutDay`.
///
/// Упавшая программа одного тренера не роняет карусель: его карточка
/// пропускается. Упал список тренеров — ошибка всего блока.
class WorkoutNextWorkoutSource implements NextWorkoutSource {
  WorkoutNextWorkoutSource({
    required WorkoutRepository repository,
    FindNextWorkoutDay findNext = const FindNextWorkoutDay(),
  }) : _repository = repository,
       _findNext = findNext;

  final WorkoutRepository _repository;
  final FindNextWorkoutDay _findNext;

  @override
  Future<List<NextWorkout>> load() async {
    try {
      final trainers = await _repository.trainers();
      final cards = await Future.wait([
        for (final trainer in trainers)
          _card(trainer.trainerId, trainer.trainerDisplayName),
      ]);
      return cards.whereType<NextWorkout>().toList();
    } on WorkoutFailure catch (failure) {
      throw _map(failure);
    }
  }

  Future<NextWorkout?> _card(String trainerId, String trainerName) async {
    final TrainerProgram program;
    try {
      program = await _repository.program(trainerId);
    } on WorkoutFailure catch (failure) {
      if (failure is WorkoutSessionExpiredFailure) rethrow;
      return null;
    }

    final name = trainerName.isNotEmpty ? trainerName : program.trainerName;
    final source = program.program;
    if (!program.hasProgram || source == null) {
      return NextWorkout(
        trainerId: trainerId,
        trainerName: name,
        kind: NextWorkoutKind.noProgram,
      );
    }

    final next = _findNext(program);
    return NextWorkout(
      trainerId: trainerId,
      trainerName: name,
      kind: next == null ? NextWorkoutKind.finished : NextWorkoutKind.next,
      programName: source.name,
      programNameRu: source.nameRu,
      weekNumber: next?.weekNumber ?? 0,
      dayNumber: next?.day.dayNumber ?? 0,
      dayKey: next?.day.dayKey ?? '',
      completedDays: program.completedTrainingDays,
      totalDays: program.totalTrainingDays,
      blockTypes: next?.day.groupTypes ?? const [],
    );
  }

  TodayFailure _map(WorkoutFailure failure) => switch (failure) {
    WorkoutNetworkFailure() => const TodayNetworkFailure(),
    WorkoutSessionExpiredFailure() => const TodaySessionExpiredFailure(),
    _ => const TodayUnavailableFailure(),
  };
}
