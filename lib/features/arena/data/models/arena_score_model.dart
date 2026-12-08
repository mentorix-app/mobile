import 'package:mentorix_app/features/arena/data/models/arena_json.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_score.dart';
import 'package:mentorix_app/features/arena/domain/entities/score_type.dart';

/// `score` в API: всегда все поля, лишние `null`.
abstract final class ArenaScoreModel {
  static ArenaScore fromJson(Map<String, dynamic> json) => ArenaScore(
    timeSec: ArenaJson.optionalInt(json, 'time_sec'),
    isCapped: ArenaJson.boolean(json, 'is_capped'),
    rounds: ArenaJson.optionalInt(json, 'rounds'),
    reps: ArenaJson.optionalInt(json, 'reps'),
    loadKg: ArenaJson.optionalDouble(json, 'load_kg'),
    distanceM: ArenaJson.optionalInt(json, 'distance_m'),
    calories: ArenaJson.optionalInt(json, 'calories'),
  );

  /// Поля тела `PUT …/result` по типу: `{"time_sec": 468}` ·
  /// `{"is_capped": true, "reps": 142}` · `{"rounds": 18, "reps": 7}` ·
  /// `{"load_kg": 102.5}`. Лишних полей не шлём.
  static Map<String, Object?> toRequestJson(ScoreType type, ArenaScore score) =>
      switch (type) {
        ScoreType.time when score.isCapped => {
          'is_capped': true,
          'reps': score.reps,
        },
        ScoreType.time => {'time_sec': score.timeSec},
        ScoreType.roundsReps => {'rounds': score.rounds, 'reps': score.reps},
        ScoreType.reps => {'reps': score.reps},
        ScoreType.loadKg => {'load_kg': score.loadKg},
        ScoreType.distanceM => {'distance_m': score.distanceM},
        ScoreType.calories => {'calories': score.calories},
      };
}
