import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/features/arena/data/arena_endpoints.dart';
import 'package:mentorix_app/features/arena/data/datasources/arena_remote_data_source.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_score.dart';
import 'package:mentorix_app/features/arena/domain/entities/score_type.dart';
import 'package:mentorix_app/features/arena/domain/failures/arena_failure.dart';

import '../../helpers/fake_http_adapter.dart';

void main() {
  ArenaRemoteDataSource source(FakeHttpAdapter adapter) => ArenaRemoteDataSource(
    apiDio: Dio(BaseOptions(baseUrl: 'http://localhost'))..httpClientAdapter = adapter,
  );

  Future<ArenaFailure> failureFor(int status, Map<String, Object?> body) async {
    final adapter = FakeHttpAdapter((_) async => jsonBody(body, status: status));
    try {
      await source(adapter).leaderboard('lb-1');
    } on ArenaFailure catch (failure) {
      return failure;
    }
    fail('no failure');
  }

  test('ошибки по code', () async {
    expect(
      await failureFor(404, {'code': 'leaderboard_not_found', 'message': 'x'}),
      isA<ArenaNotFoundFailure>(),
    );
    expect(
      await failureFor(400, {'code': 'invalid_score'}),
      isA<ArenaInvalidScoreFailure>(),
    );
    expect(
      await failureFor(409, {'code': 'program_changed'}),
      isA<ArenaProgramChangedFailure>(),
    );
    expect(
      await failureFor(403, {'code': 'leaderboard_locked'}),
      isA<ArenaLockedFailure>(),
    );
    expect(
      await failureFor(422, {'code': 'cannot_react_own_result'}),
      isA<ArenaOwnResultFailure>(),
    );
  });

  test('неизвестный code — по статусу', () async {
    expect(await failureFor(400, {'code': 'bad_request'}), isA<ArenaInvalidRequestFailure>());
    expect(await failureFor(503, {'code': 'whatever'}), isA<ArenaServerUnavailableFailure>());
    expect(await failureFor(429, {}), isA<ArenaTooManyRequestsFailure>());
    expect(await failureFor(500, {}), isA<ArenaUnknownFailure>());
  });

  test('PUT …/result: тело по типу, previous_rank из ответа', () async {
    final adapter = FakeHttpAdapter(
      (_) async => jsonBody({
        'leaderboard_id': 'lb-1',
        'title': 'Fran',
        'score_type': 'time',
        'locked': false,
        'my_result': {'result_id': 'r', 'rank': 3, 'score': {'time_sec': 468}},
        'entries': [],
        'previous_rank': 5,
      }),
    );
    final outcome = await source(adapter).submitResult(
      leaderboardId: 'lb-1',
      scoreType: ScoreType.time,
      score: const ArenaScore.time(468),
      note: 'ok',
      programVersionId: 'v-4',
    );
    final request = adapter.requests.single;
    expect(request.method, 'PUT');
    expect(request.path, ArenaEndpoints.clientLeaderboardResult('lb-1'));
    expect(request.data, {'time_sec': 468, 'note': 'ok', 'program_version_id': 'v-4'});
    expect(outcome.previousRank, 5);
    expect(outcome.newRank, 3);
  });

  test('список: плохие элементы пропускаются', () async {
    final adapter = FakeHttpAdapter(
      (_) async => jsonBody({
        'items': [
          {'leaderboard_id': 'a', 'title': 'A', 'score_type': 'reps'},
          {'leaderboard_id': 'b', 'title': 'B', 'score_type': 'pace'},
          {'title': 'без id', 'score_type': 'reps'},
        ],
      }),
    );
    final items = await source(adapter).leaderboards();
    expect(items.map((i) => i.leaderboardId), ['a']);
  });
}
