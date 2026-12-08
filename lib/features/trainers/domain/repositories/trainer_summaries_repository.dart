import 'package:mentorix_app/features/trainers/domain/entities/trainer_summary.dart';
import 'package:mentorix_app/features/workout/domain/failures/workout_failure.dart';

/// Сводки программ тренеров для S-09. Бросает только [WorkoutFailure]: эндпоинт
/// тот же, что у списка тренеров (`GET /client/trainers`), и ошибки у них общие.
abstract class TrainerSummariesRepository {
  /// Сводки по `trainer_id` для [trainerIds]. Тренера без сводки в ответе нет
  /// или он со статусом `unknown`.
  Future<Map<String, TrainerSummary>> summaries(List<String> trainerIds);
}
