import 'package:mentorix_app/features/today/domain/entities/next_workout.dart';
import 'package:mentorix_app/features/today/domain/failures/today_failure.dart';
import 'package:mentorix_app/features/today/domain/repositories/next_workout_source.dart';
import 'package:mentorix_app/features/trainers/domain/entities/trainer_summary.dart';
import 'package:mentorix_app/features/trainers/domain/repositories/trainer_summaries_repository.dart';
import 'package:mentorix_app/features/workout/domain/failures/workout_failure.dart';
import 'package:mentorix_app/features/workout/domain/repositories/workout_repository.dart';

/// «Следующая тренировка» из `program_summary` в `GET /client/trainers`:
/// прогресс и `next_day` приходят с сервера, программы тренеров не грузятся.
/// Чипов типов блоков у такой карточки нет — в сводке их нет.
///
/// Тренер без сводки (`unknown`) пропускается. Упал список — ошибка блока.
class SummariesNextWorkoutSource implements NextWorkoutSource {
  SummariesNextWorkoutSource({
    required WorkoutRepository repository,
    required TrainerSummariesRepository summaries,
  }) : _repository = repository,
       _summaries = summaries;

  final WorkoutRepository _repository;
  final TrainerSummariesRepository _summaries;

  @override
  Future<List<NextWorkout>> load() async {
    try {
      final trainers = await _repository.trainers();
      final summaries = await _summaries.summaries([
        for (final trainer in trainers) trainer.trainerId,
      ]);

      return [
        for (final trainer in trainers)
          ?_card(
            trainer.trainerId,
            trainer.trainerDisplayName,
            summaries[trainer.trainerId],
          ),
      ];
    } on WorkoutFailure catch (failure) {
      throw _map(failure);
    }
  }

  NextWorkout? _card(String trainerId, String name, TrainerSummary? summary) {
    final program = summary?.program;
    return switch (summary?.status) {
      ProgramSummaryStatus.noProgram => NextWorkout(
        trainerId: trainerId,
        trainerName: name,
        kind: NextWorkoutKind.noProgram,
      ),
      ProgramSummaryStatus.available when program != null => NextWorkout(
        trainerId: trainerId,
        trainerName: name,
        kind: program.nextDay == null
            ? NextWorkoutKind.finished
            : NextWorkoutKind.next,
        programName: program.name,
        programNameRu: program.nameRu,
        weekNumber: program.nextDay?.weekNumber ?? 0,
        dayNumber: program.nextDay?.dayNumber ?? 0,
        dayKey: program.nextDay?.dayKey ?? '',
        completedDays: program.completedDays,
        totalDays: program.totalTrainingDays,
      ),
      _ => null,
    };
  }

  TodayFailure _map(WorkoutFailure failure) => switch (failure) {
    WorkoutNetworkFailure() => const TodayNetworkFailure(),
    WorkoutSessionExpiredFailure() => const TodaySessionExpiredFailure(),
    _ => const TodayUnavailableFailure(),
  };
}
