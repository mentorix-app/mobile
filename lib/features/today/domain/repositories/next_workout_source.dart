import 'package:mentorix_app/features/today/domain/entities/next_workout.dart';

/// Следующая тренировка по каждому тренеру. Свой интерфейс, чтобы «Сегодня» не
/// зависело от устройства `lib/features/workout` (её меняет другая ветка):
/// адаптер — `WorkoutNextWorkoutSource`. Бросает только `TodayFailure`.
abstract class NextWorkoutSource {
  /// Пустой список — тренера нет.
  Future<List<NextWorkout>> load();
}
