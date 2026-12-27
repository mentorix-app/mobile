import 'package:mentorix_app/features/arena/domain/entities/arena_score.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard_summary.dart';
import 'package:mentorix_app/features/arena/domain/entities/reaction_state.dart';
import 'package:mentorix_app/features/arena/domain/entities/score_type.dart';
import 'package:mentorix_app/features/arena/domain/entities/submit_result_outcome.dart';

/// Арена атлета (F1, BE-1.10…1.15). Все методы бросают только `ArenaFailure`.
abstract interface class ArenaRepository {
  /// Все Арены, где я участник, по всем тренерам; порядок сервера — по
  /// последнему результату.
  Future<List<LeaderboardSummary>> leaderboards();

  Future<Leaderboard> leaderboard(String leaderboardId);

  /// Внести или исправить результат. [programVersionId] — версия, которую
  /// показывал день (`program_changed`, если она уже другая).
  Future<SubmitResultOutcome> submitResult({
    required String leaderboardId,
    required ScoreType scoreType,
    required ArenaScore score,
    required String note,
    String? programVersionId,
  });

  /// Удалить свой результат: рейтинг снова закроется.
  Future<void> deleteResult(String leaderboardId);

  Future<ReactionState> setReaction(String resultId, {required bool on});

  Future<void> report(
    String resultId, {
    required ArenaReportReason reason,
    String comment = '',
  });

  /// Мой результат внесён, исправлен или удалён.
  Stream<void> get changes;
}
