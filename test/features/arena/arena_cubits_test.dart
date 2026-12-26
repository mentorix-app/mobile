import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard_summary.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/arena_day_cubit.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/arena_day_state.dart';
import 'package:mentorix_app/features/today/data/datasources/arena_repository_changes_source.dart';
import 'package:mentorix_app/features/arena/data/datasources/fake_arena_data_source.dart';
import 'package:mentorix_app/features/arena/data/repositories/arena_repository_impl.dart';
import 'package:mentorix_app/features/arena/data/storage/arena_seen_storage.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_score.dart';
import 'package:mentorix_app/features/arena/domain/entities/score_type.dart';
import 'package:mentorix_app/features/arena/domain/failures/arena_failure.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/arena_list_cubit.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/arena_list_state.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/leaderboard_cubit.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/leaderboard_result_cubit.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/leaderboard_result_state.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/leaderboard_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late ArenaRepositoryImpl repository;
  late ArenaSeenStorage seen;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    seen = ArenaSeenStorage(await SharedPreferences.getInstance());
    repository = ArenaRepositoryImpl(FakeArenaDataSource(latency: Duration.zero));
  });

  test('табло: дельта D-22 по сохранённому месту, изменённые сверху', () async {
    await seen.markSeen('lb-row-2k', rank: 4, reactions: 2);
    await seen.markSeen('lb-cindy', rank: 2, reactions: 3);
    final cubit = ArenaListCubit(repository, seen);
    await cubit.load();
    final state = cubit.state as ArenaListLoaded;
    expect(state.items.first.summary.leaderboardId, 'lb-row-2k');
    expect(state.items.first.change.rankDelta, 1);
    expect(state.hasNews, isTrue);
    final cindy = state.items.firstWhere((i) => i.summary.title == 'Cindy');
    expect(cindy.change.hasChange, isFalse);
  });

  test('табло: фильтр по программе', () async {
    final cubit = ArenaListCubit(repository, seen);
    await cubit.load();
    expect((cubit.state as ArenaListLoaded).programs, hasLength(2));
    cubit.selectProgram('p-mobility');
    final state = cubit.state as ArenaListLoaded;
    expect(state.items.map((i) => i.summary.title), ['Murph']);
    cubit.selectProgram(null);
    expect((cubit.state as ArenaListLoaded).items, hasLength(6));
  });

  test('открытый рейтинг отмечается увиденным', () async {
    final cubit = LeaderboardCubit(repository, seen, leaderboardId: 'lb-row-2k');
    await cubit.load();
    expect(cubit.state, isA<LeaderboardLoaded>());
    expect(seen.read('lb-row-2k')!.rank, 5);
  });

  test('закрытый рейтинг не отмечается; неизвестный — not found', () async {
    final fran = LeaderboardCubit(repository, seen, leaderboardId: 'lb-fran');
    await fran.load();
    expect(seen.read('lb-fran'), isNull);
    final missing = LeaderboardCubit(repository, seen, leaderboardId: 'x');
    await missing.load();
    expect(
      (missing.state as LeaderboardFailed).failure,
      isA<ArenaNotFoundFailure>(),
    );
  });

  test('🔥 на чужую строку', () async {
    final cubit = LeaderboardCubit(repository, seen, leaderboardId: 'lb-row-2k');
    await cubit.load();
    final entry = (cubit.state as LeaderboardLoaded).leaderboard.entries.first;
    await cubit.toggleReaction(entry);
    final updated = (cubit.state as LeaderboardLoaded).leaderboard.entries.first;
    expect(updated.reactedByMe, !entry.reactedByMe);
  });

  test('отправка результата: место и сохранённое место', () async {
    final cubit = LeaderboardResultCubit(repository, seen);
    await cubit.submit(
      leaderboardId: 'lb-fran',
      scoreType: ScoreType.time,
      score: const ArenaScore.time(468),
      note: '  Подтягивания по 3 ',
    );
    final state = cubit.state as LeaderboardResultSubmitted;
    expect(state.outcome.newRank, 3);
    expect(state.outcome.leaderboard.myResult!.note, 'Подтягивания по 3');
    expect(seen.read('lb-fran')!.rank, 3);
  });

  test('ошибка отправки — Failed', () async {
    final cubit = LeaderboardResultCubit(repository, seen);
    await cubit.submit(
      leaderboardId: 'lb-fran',
      scoreType: ScoreType.time,
      score: const ArenaScore.time(9999),
      note: '',
    );
    expect(
      (cubit.state as LeaderboardResultFailed).failure,
      isA<ArenaInvalidScoreFailure>(),
    );
  });

  test('внесли и удалили результат: табло, день и «Сегодня» перечитываются', () async {
    final board = ArenaListCubit(repository, seen);
    final day = ArenaDayCubit(repository, seen, leaderboardId: 'lb-fran');
    await Future.wait([board.load(), day.load()]);
    MyLeaderboardStatus status() => (board.state as ArenaListLoaded).all
        .firstWhere((i) => i.summary.leaderboardId == 'lb-fran')
        .summary
        .myStatus;
    expect((day.state as ArenaDayLoaded).leaderboard.myResult, isNull);

    await LeaderboardResultCubit(repository, seen).submit(
      leaderboardId: 'lb-fran',
      scoreType: ScoreType.time,
      score: const ArenaScore.time(468),
      note: '',
    );
    await pumpEventQueue();
    expect(status(), MyLeaderboardStatus.submitted);
    expect((day.state as ArenaDayLoaded).leaderboard.myResult!.rank, 3);

    await LeaderboardResultCubit(repository, seen).delete('lb-fran');
    await pumpEventQueue();
    expect(status(), MyLeaderboardStatus.notSubmitted);
    expect((day.state as ArenaDayLoaded).leaderboard.myResult, isNull);
    expect(seen.read('lb-fran'), isNull);
    await board.close();
    await day.close();
  });

  test('«Сегодня»: обогнали — знак обратный; посмотрели рейтинг — пусто', () async {
    await seen.markSeen('lb-row-2k', rank: 4, reactions: 0);
    final source = ArenaRepositoryChangesSource(repository, seen);
    final change = (await source.load()).single;
    expect(change.leaderboardId, 'lb-row-2k');
    expect(change.rank, 5);
    expect(change.rankDelta, -1);

    await LeaderboardCubit(repository, seen, leaderboardId: 'lb-row-2k').load();
    expect(await source.load(), isEmpty);
  });

  test('табло и «Сегодня» вместе — один запрос', () async {
    final source = _CountingSource();
    final repository = ArenaRepositoryImpl(source);
    await Future.wait([repository.leaderboards(), repository.leaderboards()]);
    expect(source.calls, 1);
    await repository.leaderboards();
    expect(source.calls, 2);
  });
}

class _CountingSource extends FakeArenaDataSource {
  _CountingSource() : super(latency: Duration.zero);

  int calls = 0;

  @override
  Future<List<LeaderboardSummary>> leaderboards() {
    calls++;
    return super.leaderboards();
  }
}
