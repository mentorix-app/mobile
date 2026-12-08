import 'package:mentorix_app/features/arena/domain/entities/arena_score.dart';
import 'package:mentorix_app/features/arena/domain/entities/score_type.dart';

/// Почему результат не прошёл проверку. Текст подставляет слой представления.
enum ArenaScoreError {
  /// Нужное для типа поле не заполнено.
  missingValue,

  /// `time_sec` вне 1…86400.
  timeOutOfRange,

  /// Время больше кэпа блока.
  timeOverCap,

  /// «Не уложился в кэп» у блока без кэпа.
  capNotAllowed,

  /// Повторы при кэпе вне 0…100000.
  cappedRepsOutOfRange,

  /// Раунды вне 0…1000.
  roundsOutOfRange,

  /// Повторы в неполном раунде вне 0…9999.
  roundRepsOutOfRange,

  /// Повторы вне 1…100000.
  repsOutOfRange,

  /// Вес вне 0,25…1000.
  loadOutOfRange,

  /// Вес не кратен 0,25.
  loadStep,

  /// Метры вне 1…1000000.
  distanceOutOfRange,

  /// Калории вне 1…100000.
  caloriesOutOfRange,

  /// Заметка длиннее [ArenaScoreValidator.maxNoteLength].
  noteTooLong,
}

/// Проверка результата **как на сервере** (F1, «Типы результата»): то, что
/// здесь прошло, сервер не отклонит как `invalid_score` (кроме смены кэпа в
/// новой версии программы — тогда придёт `program_changed`).
abstract final class ArenaScoreValidator {
  static const maxTimeSec = 86400;
  static const maxCappedReps = 100000;
  static const maxRounds = 1000;
  static const maxRoundReps = 9999;
  static const maxReps = 100000;
  static const minLoadKg = 0.25;
  static const maxLoadKg = 1000.0;
  static const loadStepKg = 0.25;
  static const maxDistanceM = 1000000;
  static const maxCalories = 100000;

  /// Длина заметки в контракте не задана; взят лимит текста отметки дня
  /// (`decisions-arena.md`).
  static const maxNoteLength = 1000;

  static ArenaScoreError? validate(
    ScoreType type,
    ArenaScore score, {
    int? timeCapSec,
    String note = '',
  }) {
    if (note.length > maxNoteLength) return ArenaScoreError.noteTooLong;

    return switch (type) {
      ScoreType.time => _time(score, timeCapSec),
      ScoreType.roundsReps => _roundsReps(score),
      ScoreType.reps => _range(
        score.reps,
        1,
        maxReps,
        ArenaScoreError.repsOutOfRange,
      ),
      ScoreType.loadKg => _load(score.loadKg),
      ScoreType.distanceM => _range(
        score.distanceM,
        1,
        maxDistanceM,
        ArenaScoreError.distanceOutOfRange,
      ),
      ScoreType.calories => _range(
        score.calories,
        1,
        maxCalories,
        ArenaScoreError.caloriesOutOfRange,
      ),
    };
  }

  static ArenaScoreError? _time(ArenaScore score, int? cap) {
    if (score.isCapped) {
      if (cap == null) return ArenaScoreError.capNotAllowed;
      return _range(
        score.reps,
        0,
        maxCappedReps,
        ArenaScoreError.cappedRepsOutOfRange,
      );
    }
    final error = _range(
      score.timeSec,
      1,
      maxTimeSec,
      ArenaScoreError.timeOutOfRange,
    );
    if (error != null) return error;
    if (cap != null && score.timeSec! > cap) return ArenaScoreError.timeOverCap;
    return null;
  }

  static ArenaScoreError? _roundsReps(ArenaScore score) =>
      _range(score.rounds, 0, maxRounds, ArenaScoreError.roundsOutOfRange) ??
      _range(score.reps, 0, maxRoundReps, ArenaScoreError.roundRepsOutOfRange);

  static ArenaScoreError? _load(double? kg) {
    if (kg == null) return ArenaScoreError.missingValue;
    if (!kg.isFinite || kg < minLoadKg || kg > maxLoadKg) {
      return ArenaScoreError.loadOutOfRange;
    }
    // Кратность 0,25 — в сотых, чтобы 102.5 * 4 не страдало от двоичной дроби.
    final hundredths = (kg * 100).round();
    if ((kg * 100 - hundredths).abs() > 1e-6 || hundredths % 25 != 0) {
      return ArenaScoreError.loadStep;
    }
    return null;
  }

  static ArenaScoreError? _range(
    int? value,
    int min,
    int max,
    ArenaScoreError error,
  ) {
    if (value == null) return ArenaScoreError.missingValue;
    return value < min || value > max ? error : null;
  }
}
