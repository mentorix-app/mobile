import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_score.dart';
import 'package:mentorix_app/features/arena/domain/entities/score_type.dart';
import 'package:mentorix_app/features/arena/domain/failures/arena_failure.dart';
import 'package:mentorix_app/features/arena/domain/repositories/arena_repository.dart';
import 'package:mentorix_app/features/arena/domain/repositories/arena_seen_repository.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/leaderboard_result_state.dart';

/// Внести, исправить или удалить свой результат (S-17, MOB-1.3). Проверка
/// значения — в листе до вызова ([ArenaScoreValidator]); сервер проверит ещё раз.
class LeaderboardResultCubit extends Cubit<LeaderboardResultState> {
  LeaderboardResultCubit(this._repository, this._seen)
    : super(const LeaderboardResultIdle());

  final ArenaRepository _repository;
  final ArenaSeenRepository _seen;

  Future<void> submit({
    required String leaderboardId,
    required ScoreType scoreType,
    required ArenaScore score,
    required String note,
    String? programVersionId,
  }) async {
    if (state is LeaderboardResultSending) return;
    emit(const LeaderboardResultSending());
    try {
      final outcome = await _repository.submitResult(
        leaderboardId: leaderboardId,
        scoreType: scoreType,
        score: score,
        note: note,
        programVersionId: programVersionId,
      );
      // Своё новое место атлет увидит в S-18 — дельта на табло от него не нужна.
      await _seen.markSeen(
        leaderboardId,
        rank: outcome.newRank,
        reactions: outcome.leaderboard.myEntry?.reactionsCount ?? 0,
      );
      if (isClosed) return;
      emit(LeaderboardResultSubmitted(outcome));
    } on ArenaFailure catch (failure) {
      if (isClosed) return;
      emit(LeaderboardResultFailed(failure));
    }
  }

  Future<void> delete(String leaderboardId) async {
    if (state is LeaderboardResultSending) return;
    emit(const LeaderboardResultSending());
    try {
      await _repository.deleteResult(leaderboardId);
      await _seen.forget(leaderboardId);
      if (isClosed) return;
      emit(const LeaderboardResultDeleted());
    } on ArenaFailure catch (failure) {
      if (isClosed) return;
      emit(LeaderboardResultFailed(failure));
    }
  }
}
