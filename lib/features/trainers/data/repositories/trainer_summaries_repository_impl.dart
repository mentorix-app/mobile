import 'package:mentorix_app/features/trainers/data/datasources/trainer_summaries_datasource.dart';
import 'package:mentorix_app/features/trainers/domain/entities/program_summary.dart';
import 'package:mentorix_app/features/trainers/domain/entities/trainer_summary.dart';
import 'package:mentorix_app/features/trainers/domain/repositories/trainer_summaries_repository.dart';
import 'package:mentorix_app/features/workout/domain/entities/trainer_program.dart';
import 'package:mentorix_app/features/workout/domain/failures/workout_failure.dart';
import 'package:mentorix_app/features/workout/domain/repositories/workout_repository.dart';
import 'package:mentorix_app/features/workout/domain/usecases/find_next_workout_day.dart';

/// Сводки S-09. Пока бэкенд без BE-0.4 (в ответе нет `program_summary`),
/// сводка считается из загруженной программы тренера
/// (`GET /client/trainers/{id}/program`): прогресс и «Далее». Даты последней
/// отметки в программе нет — строка «Последняя тренировка» тогда не
/// показывается. Ошибка программы одного тренера не ломает остальных.
class TrainerSummariesRepositoryImpl implements TrainerSummariesRepository {
  TrainerSummariesRepositoryImpl(this._source, this._workout);

  final TrainerSummariesDataSource _source;
  final WorkoutRepository _workout;

  static const _findNext = FindNextWorkoutDay();

  @override
  Future<Map<String, TrainerSummary>> summaries(List<String> trainerIds) async {
    final fromApi = {
      for (final summary in await _source.summaries(trainerIds))
        summary.trainerId: summary,
    };

    final resolved = await Future.wait([
      for (final id in trainerIds) _resolve(id, fromApi[id]),
    ]);
    return {for (final summary in resolved) summary.trainerId: summary};
  }

  Future<TrainerSummary> _resolve(String trainerId, TrainerSummary? api) async {
    if (api != null && api.status != ProgramSummaryStatus.unknown) return api;

    try {
      final program = await _workout.program(trainerId);
      return _fromProgram(program, avatarUrl: api?.avatarUrl);
    } on WorkoutFailure {
      return TrainerSummary(trainerId: trainerId, avatarUrl: api?.avatarUrl);
    }
  }

  static TrainerSummary _fromProgram(
    TrainerProgram program, {
    String? avatarUrl,
  }) {
    final details = program.program;
    if (!program.hasProgram || details == null) {
      return TrainerSummary(
        trainerId: program.trainerId,
        avatarUrl: avatarUrl,
        status: ProgramSummaryStatus.noProgram,
      );
    }

    final next = _findNext(program);
    return TrainerSummary(
      trainerId: program.trainerId,
      avatarUrl: avatarUrl,
      status: ProgramSummaryStatus.available,
      program: ProgramSummary(
        programId: details.id,
        name: details.name,
        nameRu: details.nameRu,
        totalTrainingDays: program.totalTrainingDays,
        completedDays: program.completedTrainingDays,
        nextDay: next == null
            ? null
            : NextProgramDay(
                weekNumber: next.weekNumber,
                dayNumber: next.day.dayNumber,
                dayKey: next.day.dayKey,
              ),
      ),
    );
  }
}
