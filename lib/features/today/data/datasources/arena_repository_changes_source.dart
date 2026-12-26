import 'package:mentorix_app/features/arena/domain/entities/arena_seen.dart' as arena;
import 'package:mentorix_app/features/arena/domain/failures/arena_failure.dart';
import 'package:mentorix_app/features/arena/domain/repositories/arena_repository.dart';
import 'package:mentorix_app/features/arena/domain/repositories/arena_seen_repository.dart';
import 'package:mentorix_app/features/today/domain/entities/arena_change.dart';
import 'package:mentorix_app/features/today/domain/failures/today_failure.dart';
import 'package:mentorix_app/features/today/domain/repositories/arena_changes_source.dart';

/// «Арена · с прошлого раза» (F7): табло Арены против увиденного на этом
/// телефоне (D-22). Только комплексы, где что-то изменилось.
class ArenaRepositoryChangesSource implements ArenaChangesSource {
  ArenaRepositoryChangesSource(this._repository, this._seen);

  final ArenaRepository _repository;
  final ArenaSeenRepository _seen;

  @override
  Stream<Object?> get changes => _seen.changes;

  @override
  Future<List<ArenaChange>> load() async {
    try {
      final summaries = await _repository.leaderboards();
      final seen = _seen.readAll();
      final result = <ArenaChange>[];
      for (final summary in summaries.where((s) => s.isOpen)) {
        final change = arena.ArenaChange.between(
          seen: seen[summary.leaderboardId],
          rank: summary.myRank,
          reactions: summary.myReactionsCount,
        );
        if (!change.hasChange) continue;
        result.add(
          ArenaChange(
            leaderboardId: summary.leaderboardId,
            title: summary.title,
            rank: summary.myRank,
            participantsCount: summary.participantsCount,
            // В Арене плюс — место ухудшилось, на «Сегодня» плюс — поднялся.
            rankDelta: -change.rankDelta,
            newReactions: change.newReactions,
          ),
        );
      }
      return result;
    } on ArenaFailure catch (failure) {
      throw switch (failure) {
        ArenaNetworkFailure() => const TodayNetworkFailure(),
        ArenaSessionExpiredFailure() => const TodaySessionExpiredFailure(),
        _ => const TodayUnavailableFailure(),
      };
    }
  }
}
