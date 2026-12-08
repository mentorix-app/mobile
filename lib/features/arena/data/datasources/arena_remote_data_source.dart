import 'package:dio/dio.dart';
import 'package:mentorix_app/core/logging/app_logger.dart';
import 'package:mentorix_app/features/arena/data/arena_endpoints.dart';
import 'package:mentorix_app/features/arena/data/datasources/arena_data_source.dart';
import 'package:mentorix_app/features/arena/data/mappers/arena_error_mapper.dart';
import 'package:mentorix_app/features/arena/data/models/arena_json.dart';
import 'package:mentorix_app/features/arena/data/models/arena_score_model.dart';
import 'package:mentorix_app/features/arena/data/models/leaderboard_model.dart';
import 'package:mentorix_app/features/arena/data/models/leaderboard_summary_model.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_score.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard_summary.dart';
import 'package:mentorix_app/features/arena/domain/entities/reaction_state.dart';
import 'package:mentorix_app/features/arena/domain/entities/score_type.dart';
import 'package:mentorix_app/features/arena/domain/entities/submit_result_outcome.dart';
import 'package:mentorix_app/features/arena/domain/failures/arena_failure.dart';

/// Арена через свой API (F1). Идёт через основной `Dio`: Bearer и обновление
/// токена подставляет `AuthInterceptor`.
class ArenaRemoteDataSource implements ArenaDataSource {
  ArenaRemoteDataSource({required Dio apiDio}) : _dio = apiDio;

  final Dio _dio;

  @override
  Future<List<LeaderboardSummary>> leaderboards() => _guard(() async {
    final response = await _dio.get<Object?>(ArenaEndpoints.clientLeaderboards);
    final json = _object(response.data);
    if (json['items'] is! List) {
      throw const FormatException('items is not a list');
    }
    return ArenaJson.each(json, 'items', LeaderboardSummaryModel.fromJson);
  });

  @override
  Future<Leaderboard> leaderboard(String leaderboardId) => _guard(() async {
    final response = await _dio.get<Object?>(
      ArenaEndpoints.clientLeaderboard(leaderboardId),
    );
    return LeaderboardModel.fromJson(_object(response.data));
  });

  /// Ответ — рейтинг и `previous_rank` на верхнем уровне.
  @override
  Future<SubmitResultOutcome> submitResult({
    required String leaderboardId,
    required ScoreType scoreType,
    required ArenaScore score,
    required String note,
    String? programVersionId,
  }) => _guard(() async {
    final response = await _dio.put<Object?>(
      ArenaEndpoints.clientLeaderboardResult(leaderboardId),
      data: {
        ...ArenaScoreModel.toRequestJson(scoreType, score),
        'note': note,
        'program_version_id': ?programVersionId,
      },
    );
    final json = _object(response.data);
    return SubmitResultOutcome(
      leaderboard: LeaderboardModel.fromJson(json),
      previousRank: ArenaJson.optionalInt(json, 'previous_rank'),
    );
  });

  @override
  Future<void> deleteResult(String leaderboardId) => _guard(() async {
    await _dio.delete<Object?>(
      ArenaEndpoints.clientLeaderboardResult(leaderboardId),
    );
  });

  @override
  Future<ReactionState> setReaction(String resultId, {required bool on}) =>
      _guard(() async {
        final path = ArenaEndpoints.clientResultReaction(resultId);
        final response = on
            ? await _dio.put<Object?>(path)
            : await _dio.delete<Object?>(path);
        final json = _object(response.data);
        return ReactionState(
          reactionsCount: ArenaJson.integer(json, 'reactions_count'),
          reactedByMe: ArenaJson.boolean(json, 'reacted_by_me'),
        );
      });

  @override
  Future<void> report(
    String resultId, {
    required ArenaReportReason reason,
    String comment = '',
  }) => _guard(() async {
    await _dio.post<Object?>(
      ArenaEndpoints.clientResultReports(resultId),
      data: {'reason': reason.wire, 'comment': comment},
    );
  });

  Map<String, dynamic> _object(Object? data) {
    if (data is Map<String, dynamic>) return data;
    throw const FormatException('response body is not a JSON object');
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (e, st) {
      AppLogger.dioError(e, st);
      throw ArenaErrorMapper.map(e);
    } on FormatException catch (e, st) {
      AppLogger.error('unexpected arena response', e, st);
      throw const ArenaUnknownFailure();
    }
  }
}
