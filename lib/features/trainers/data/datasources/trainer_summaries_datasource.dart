import 'package:mentorix_app/features/trainers/domain/entities/trainer_summary.dart';

/// Источник сводок для S-09: настоящий API или Fake за флагом `useFakeData`.
abstract class TrainerSummariesDataSource {
  /// Сводки из `GET /client/trainers`. Бросает только `WorkoutFailure`.
  Future<List<TrainerSummary>> summaries(List<String> trainerIds);
}
