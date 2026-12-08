import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/features/arena/data/datasources/fake_arena_data_source.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_score.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard_summary.dart';
import 'package:mentorix_app/features/arena/domain/entities/score_type.dart';
import 'package:mentorix_app/features/arena/domain/failures/arena_failure.dart';

void main() {
  late FakeArenaDataSource source;

  setUp(() => source = FakeArenaDataSource(latency: Duration.zero));

  test('табло как в концепте', () async {
    final items = await source.leaderboards();
    final byTitle = {for (final item in items) item.title: item};
    expect(byTitle['Гребля 2 км']!.myRank, 5);
    expect(byTitle['Гребля 2 км']!.participantsCount, 9);
    expect(byTitle['Fran']!.myStatus, MyLeaderboardStatus.notSubmitted);
    expect(byTitle['Fran']!.submittedCount, 9);
    expect(byTitle['Fran']!.top, isEmpty);
    expect(byTitle['Cindy']!.myRank, 2);
    expect(byTitle['Murph']!.myRank, 1);
    expect(byTitle['Grace']!.myStatus, MyLeaderboardStatus.hidden);
    expect(byTitle['1ПМ приседа']!.submittedCount, 0);
  });

  test('закрытый Fran: имён нет, 5 аватаров тизера', () async {
    final fran = await source.leaderboard('lb-fran');
    expect(fran.locked, isTrue);
    expect(fran.entries, isEmpty);
    expect(fran.teaserAvatars, hasLength(5));
    expect(fran.notSubmittedCount, 3);
  });

  test('7:48 на Fran — #3 из 10, CAP ниже финишировавших', () async {
    final outcome = await source.submitResult(
      leaderboardId: 'lb-fran',
      scoreType: ScoreType.time,
      score: const ArenaScore.time(468),
      note: '',
    );
    expect(outcome.previousRank, isNull);
    expect(outcome.shouldReveal, isTrue);
    final board = outcome.leaderboard;
    expect(board.locked, isFalse);
    expect(board.myResult!.rank, 3);
    expect(board.submittedCount, 10);
    expect(board.entries.last.score.isCapped, isTrue);
  });

  test('время больше кэпа — invalid_score', () {
    expect(
      source.submitResult(
        leaderboardId: 'lb-fran',
        scoreType: ScoreType.time,
        score: const ArenaScore.time(721),
        note: '',
      ),
      throwsA(isA<ArenaInvalidScoreFailure>()),
    );
  });

  test('снятый результат: в рейтинге нет своей строки', () async {
    final grace = await source.leaderboard('lb-grace');
    expect(grace.isMyResultHidden, isTrue);
    expect(grace.myEntry, isNull);
    expect(grace.locked, isFalse);
  });

  test('🔥: себе нельзя, чужому — да', () async {
    final row = await source.leaderboard('lb-row-2k');
    final mine = row.myEntry!;
    final other = row.entries.first;
    expect(
      source.setReaction(mine.resultId, on: true),
      throwsA(isA<ArenaOwnResultFailure>()),
    );
    final state = await source.setReaction(other.resultId, on: true);
    expect(state.reactedByMe, isTrue);
    expect(state.reactionsCount, other.reactionsCount + 1);
  });

  test('удаление закрывает рейтинг; неизвестная Арена — not found', () async {
    await source.deleteResult('lb-row-2k');
    expect((await source.leaderboard('lb-row-2k')).locked, isTrue);
    expect(source.leaderboard('nope'), throwsA(isA<ArenaNotFoundFailure>()));
  });
}
