import 'dart:async';

import 'package:mentorix_app/features/arena/data/datasources/arena_data_source.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_score.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard_summary.dart';
import 'package:mentorix_app/features/arena/domain/entities/reaction_state.dart';
import 'package:mentorix_app/features/arena/domain/entities/score_type.dart';
import 'package:mentorix_app/features/arena/domain/entities/submit_result_outcome.dart';
import 'package:mentorix_app/features/arena/domain/repositories/arena_repository.dart';

/// [ArenaRepository] поверх источника данных (настоящего или фейкового).
class ArenaRepositoryImpl implements ArenaRepository {
  ArenaRepositoryImpl(this._source);

  final ArenaDataSource _source;

  /// Живёт столько же, сколько приложение (singleton).
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  /// Табло и «Сегодня» просят список одновременно — запрос один на двоих.
  Future<List<LeaderboardSummary>>? _list;

  @override
  Future<List<LeaderboardSummary>> leaderboards() async {
    final running = _list ??= _source.leaderboards();
    try {
      return await running;
    } finally {
      if (identical(_list, running)) _list = null;
    }
  }

  @override
  Future<Leaderboard> leaderboard(String leaderboardId) =>
      _source.leaderboard(leaderboardId);

  @override
  Future<SubmitResultOutcome> submitResult({
    required String leaderboardId,
    required ScoreType scoreType,
    required ArenaScore score,
    required String note,
    String? programVersionId,
  }) => _change(
    () => _source.submitResult(
      leaderboardId: leaderboardId,
      scoreType: scoreType,
      score: score,
      note: note.trim(),
      programVersionId: programVersionId,
    ),
  );

  @override
  Future<void> deleteResult(String leaderboardId) =>
      _change(() => _source.deleteResult(leaderboardId));

  /// Список, запрошенный до изменения, уже устарел: следующий — новым запросом.
  Future<T> _change<T>(Future<T> Function() action) async {
    final result = await action();
    _list = null;
    _changes.add(null);
    return result;
  }

  @override
  Future<ReactionState> setReaction(String resultId, {required bool on}) =>
      _source.setReaction(resultId, on: on);

  @override
  Future<void> report(
    String resultId, {
    required ArenaReportReason reason,
    String comment = '',
  }) => _source.report(resultId, reason: reason, comment: comment);
}
