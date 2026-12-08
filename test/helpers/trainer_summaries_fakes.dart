import 'package:mentorix_app/features/trainers/domain/entities/trainer_summary.dart';
import 'package:mentorix_app/features/trainers/domain/repositories/trainer_summaries_repository.dart';
import 'package:mentorix_app/features/workout/domain/failures/workout_failure.dart';

/// Сводки S-09 без сети: что вернуть и сколько раз спросили — в полях.
class FakeTrainerSummariesRepository implements TrainerSummariesRepository {
  Map<String, TrainerSummary> result = const {};

  /// Если задан — `summaries()` бросает его.
  WorkoutFailure? failure;

  final List<List<String>> calls = [];

  @override
  Future<Map<String, TrainerSummary>> summaries(List<String> trainerIds) async {
    calls.add(trainerIds);
    final failure = this.failure;
    if (failure != null) throw failure;
    return result;
  }
}
