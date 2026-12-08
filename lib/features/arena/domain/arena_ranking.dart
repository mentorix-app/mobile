import 'package:mentorix_app/features/arena/domain/entities/arena_score.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard_entry.dart';
import 'package:mentorix_app/features/arena/domain/entities/score_type.dart';

/// Порядок результатов как на сервере (F1): ключ `rank_value`, меньше — лучше;
/// место — `RANK()`. Нужен фейковому источнику и расчёту «до N-го места».
abstract final class ArenaRanking {
  static const _cappedBase = 1000000;

  /// `time` — `time_sec`; `time` + CAP — `1 000 000 − reps`; `rounds_reps` —
  /// `−(rounds × 10 000 + reps)`; остальные — `−value`.
  static num rankValue(ScoreType type, ArenaScore score) => switch (type) {
    ScoreType.time when score.isCapped => _cappedBase - (score.reps ?? 0),
    ScoreType.time => score.timeSec ?? _cappedBase * 2,
    ScoreType.roundsReps =>
      -((score.rounds ?? 0) * 10000 + (score.reps ?? 0)),
    ScoreType.reps => -(score.reps ?? 0),
    ScoreType.loadKg => -(score.loadKg ?? 0),
    ScoreType.distanceM => -(score.distanceM ?? 0),
    ScoreType.calories => -(score.calories ?? 0),
  };

  /// Места `RANK()` для ключей, уже отсортированных по возрастанию:
  /// `[1, 2, 2, 4]`.
  static List<int> ranks(List<num> sortedValues) {
    final result = <int>[];
    for (var i = 0; i < sortedValues.length; i++) {
      final shared = i > 0 && sortedValues[i] == sortedValues[i - 1];
      result.add(shared ? result[i - 1] : i + 1);
    }
    return result;
  }

  /// Ближайший, кто выше [myRank]: строка с наибольшим местом меньше моего.
  /// `null` — я первый или меня нет в рейтинге.
  static LeaderboardEntry? nextAbove(List<LeaderboardEntry> entries, int? myRank) {
    if (myRank == null) return null;
    LeaderboardEntry? best;
    for (final entry in entries) {
      if (entry.isMe || entry.rank >= myRank) continue;
      if (best == null || entry.rank > best.rank) best = entry;
    }
    return best;
  }

  /// Лидер — первая строка с местом 1, если это не я.
  static LeaderboardEntry? leader(List<LeaderboardEntry> entries) {
    for (final entry in entries) {
      if (entry.rank == 1 && !entry.isMe) return entry;
    }
    return null;
  }

  /// Доля атлетов программы, которых я обошёл: `#3 из 10` → 70.
  static int betterThanPercent({required int rank, required int total}) {
    if (total <= 0 || rank > total) return 0;
    return ((total - rank) * 100 / total).floor();
  }
}
