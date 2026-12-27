import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard_entry.dart';
import 'package:mentorix_app/features/arena/domain/entities/reaction_state.dart';
import 'package:mentorix_app/features/arena/domain/failures/arena_failure.dart';
import 'package:mentorix_app/features/arena/domain/repositories/arena_repository.dart';
import 'package:mentorix_app/features/arena/domain/repositories/arena_seen_repository.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/leaderboard_state.dart';

/// Рейтинг комплекса (S-16, MOB-1.5/1.6). Открытый рейтинг отмечается
/// «увиденным» (D-22): дельта на табло после этого гаснет.
class LeaderboardCubit extends Cubit<LeaderboardState> {
  LeaderboardCubit(this._repository, this._seen, {required this.leaderboardId})
    : super(const LeaderboardLoading());

  final ArenaRepository _repository;
  final ArenaSeenRepository _seen;
  final String leaderboardId;

  Future<void> load() async {
    emit(const LeaderboardLoading());
    await _fetch();
  }

  /// [silent] — обновление само по себе: об ошибке не сообщаем.
  Future<void> refresh({bool silent = false}) async {
    if (state is! LeaderboardLoaded && !silent) return load();
    await _fetch(keepOnError: true, silent: silent);
  }

  Future<void> _fetch({bool keepOnError = false, bool silent = false}) async {
    final previous = state;
    try {
      final leaderboard = await _repository.leaderboard(leaderboardId);
      if (isClosed) return;
      emit(LeaderboardLoaded(leaderboard));
      await _markSeen(leaderboard);
    } on ArenaFailure catch (failure) {
      if (isClosed || (silent && previous is LeaderboardLoaded)) return;
      emit(
        keepOnError && previous is LeaderboardLoaded
            ? LeaderboardLoaded(
                previous.leaderboard,
                notice: LeaderboardActionFailed(failure),
              )
            : LeaderboardFailed(failure),
      );
    }
  }

  Future<void> _markSeen(Leaderboard leaderboard) async {
    final my = leaderboard.myResult;
    if (leaderboard.locked || my == null) return;
    await _seen.markSeen(
      leaderboardId,
      rank: my.rank,
      reactions: leaderboard.myEntry?.reactionsCount ?? 0,
    );
  }

  /// 🔥 на чужую строку: сразу на экране, при ошибке — откат.
  Future<void> toggleReaction(LeaderboardEntry entry) async {
    final current = state;
    if (current is! LeaderboardLoaded || entry.isMe) return;
    final on = !entry.reactedByMe;
    emit(
      LeaderboardLoaded(
        _replace(
          current.leaderboard,
          entry.resultId,
          ReactionState(
            reactionsCount: entry.reactionsCount + (on ? 1 : -1),
            reactedByMe: on,
          ),
        ),
      ),
    );
    try {
      final result = await _repository.setReaction(entry.resultId, on: on);
      if (isClosed) return;
      final now = state;
      if (now is! LeaderboardLoaded) return;
      emit(
        LeaderboardLoaded(_replace(now.leaderboard, entry.resultId, result)),
      );
    } on ArenaFailure catch (failure) {
      if (isClosed) return;
      emit(
        LeaderboardLoaded(
          current.leaderboard,
          notice: LeaderboardActionFailed(failure),
        ),
      );
    }
  }

  Future<void> report(LeaderboardEntry entry, ArenaReportReason reason) async {
    final current = state;
    if (current is! LeaderboardLoaded) return;
    try {
      await _repository.report(entry.resultId, reason: reason);
      if (isClosed) return;
      emit(
        LeaderboardLoaded(
          current.leaderboard,
          notice: const LeaderboardReportSent(),
        ),
      );
    } on ArenaFailure catch (failure) {
      if (isClosed) return;
      emit(
        LeaderboardLoaded(
          current.leaderboard,
          notice: LeaderboardActionFailed(failure),
        ),
      );
    }
  }

  static Leaderboard _replace(
    Leaderboard leaderboard,
    String resultId,
    ReactionState reaction,
  ) => leaderboard.copyWith(
    entries: [
      for (final e in leaderboard.entries)
        e.resultId == resultId
            ? e.copyWith(
                reactionsCount: reaction.reactionsCount,
                reactedByMe: reaction.reactedByMe,
              )
            : e,
    ],
  );
}
