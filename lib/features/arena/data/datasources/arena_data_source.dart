import 'package:mentorix_app/features/arena/domain/entities/arena_score.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard_summary.dart';
import 'package:mentorix_app/features/arena/domain/entities/reaction_state.dart';
import 'package:mentorix_app/features/arena/domain/entities/score_type.dart';
import 'package:mentorix_app/features/arena/domain/entities/submit_result_outcome.dart';

/// Источник данных Арены: настоящий ([ArenaRemoteDataSource]) или фейковый
/// ([FakeArenaDataSource]) — какой, решает флаг `ArenaConfig.useFake`. Бросает
/// только `ArenaFailure`.
abstract interface class ArenaDataSource {
  Future<List<LeaderboardSummary>> leaderboards();

  Future<Leaderboard> leaderboard(String leaderboardId);

  Future<SubmitResultOutcome> submitResult({
    required String leaderboardId,
    required ScoreType scoreType,
    required ArenaScore score,
    required String note,
    String? programVersionId,
  });

  Future<void> deleteResult(String leaderboardId);

  Future<ReactionState> setReaction(String resultId, {required bool on});

  Future<void> report(
    String resultId, {
    required ArenaReportReason reason,
    String comment,
  });
}
