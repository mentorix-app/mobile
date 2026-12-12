import 'package:mentorix_app/features/workout/data/models/json_reading.dart';
import 'package:mentorix_app/features/workout/data/models/program_assignment_model.dart';
import 'package:mentorix_app/features/workout/data/models/program_model.dart';
import 'package:mentorix_app/features/workout/domain/entities/trainer_program.dart';

class TrainerProgramModel extends TrainerProgram {
  const TrainerProgramModel({
    required super.trainerId,
    super.trainerName,
    super.assignment,
    super.program,
    super.completedDayKeys,
    super.completedAt,
    super.completionIds,
  });

  /// [trainerId] — из пути запроса, а не из ответа.
  ///
  /// `assignment` и `program` — `null`, пока тренер программу не назначил: это не
  /// ошибка. `completed_days` — список объектов с `day_key`; пустой, отсутствующий
  /// или с неожиданными элементами не роняет разбор. `completed_at` у элемента
  /// необязателен (BE-10.2).
  factory TrainerProgramModel.fromJson(
    Map<String, dynamic> json, {
    required String trainerId,
  }) {
    final assignment = JsonReading.object(json, 'assignment');
    final program = JsonReading.object(json, 'program');
    final completed = JsonReading.objects(json, 'completed_days');

    return TrainerProgramModel(
      trainerId: trainerId,
      trainerName: JsonReading.optionalString(json, 'trainer_display_name') ?? '',
      assignment: assignment == null
          ? null
          : ProgramAssignmentModel.fromJson(assignment),
      program: program == null ? null : ProgramModel.fromJson(program),
      completedDayKeys: {
        for (final item in completed)
          ?JsonReading.optionalString(item, 'day_key'),
      },
      // `completed_at` (BE-10.2) необязателен: без него или с мусором дня просто
      // нет в карте дат.
      completedAt: {
        for (final item in completed)
          ?JsonReading.optionalString(item, 'day_key'):
              ?JsonReading.dateTime(item, 'completed_at'),
      },
      completionIds: {
        for (final item in completed)
          ?JsonReading.optionalString(item, 'day_key'):
              ?JsonReading.optionalString(item, 'completion_id'),
      },
    );
  }
}
