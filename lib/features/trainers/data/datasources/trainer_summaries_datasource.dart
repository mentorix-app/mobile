import 'package:mentorix_app/features/trainers/domain/entities/trainer_summary.dart';

/// Источник сводок для S-09 и «Сегодня»: `GET /client/trainers`.
abstract class TrainerSummariesDataSource {
  /// Сводки из `GET /client/trainers`. Бросает только `WorkoutFailure`.
  Future<List<TrainerSummary>> summaries(List<String> trainerIds);
}
