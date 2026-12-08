import 'package:mentorix_app/features/arena/data/datasources/arena_data_source.dart';
import 'package:mentorix_app/features/arena/domain/arena_ranking.dart';
import 'package:mentorix_app/features/arena/domain/arena_score_validator.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_program_day.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_score.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard_block.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard_entry.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard_summary.dart';
import 'package:mentorix_app/features/arena/domain/entities/my_leaderboard_result.dart';
import 'package:mentorix_app/features/arena/domain/entities/reaction_state.dart';
import 'package:mentorix_app/features/arena/domain/entities/score_type.dart';
import 'package:mentorix_app/features/arena/domain/entities/submit_result_outcome.dart';
import 'package:mentorix_app/features/arena/domain/entities/teaser_avatar.dart';
import 'package:mentorix_app/features/arena/domain/failures/arena_failure.dart';

/// Арена в памяти — данные из концепта (`docs/spec/mobile-v1-concept.html`,
/// S-15…S-18), пока бэкенд F1 не готов. Считает места как сервер (`RANK()` по
/// `rank_value`, при равенстве выше внёсший раньше), проверяет результат тем же
/// валидатором и отвечает теми же ошибками. Состояние живёт до перезапуска.
class FakeArenaDataSource implements ArenaDataSource {
  FakeArenaDataSource({this.latency = const Duration(milliseconds: 350)})
    : _boards = _seed();

  /// Задержка ответа: чтобы были видны скелетоны. В тестах — `Duration.zero`.
  final Duration latency;
  final List<_Board> _boards;
  var _clock = 1000;

  @override
  Future<List<LeaderboardSummary>> leaderboards() async {
    await _wait();
    final boards = [..._boards]
      ..sort((a, b) => b.lastResultAt.compareTo(a.lastResultAt));
    return [for (final board in boards) _summary(board)];
  }

  @override
  Future<Leaderboard> leaderboard(String leaderboardId) async {
    await _wait();
    return _leaderboard(_find(leaderboardId));
  }

  @override
  Future<SubmitResultOutcome> submitResult({
    required String leaderboardId,
    required ScoreType scoreType,
    required ArenaScore score,
    required String note,
    String? programVersionId,
  }) async {
    await _wait();
    final board = _find(leaderboardId);
    final error = ArenaScoreValidator.validate(
      board.scoreType,
      score,
      timeCapSec: board.block.timeCapSec,
      note: note,
    );
    if (scoreType != board.scoreType || error != null) {
      throw const ArenaInvalidScoreFailure();
    }

    final previousRank = board.myHiddenReason == null
        ? _leaderboard(board).myResult?.rank
        : null;
    final my = board.my;
    // Повторный PUT с тем же результатом мест не меняет: время внесения
    // остаётся прежним, как на сервере.
    final keepsTime = my != null && my.score == score;
    board.my = _Result(
      id: my?.id ?? 'r-${board.id}-me',
      name: _meName,
      score: score,
      submittedAt: keepsTime ? my.submittedAt : _clock++,
      reactions: my?.reactions ?? 0,
    );
    board.myNote = note;
    board.lastResultAt = DateTime.now().toUtc();
    return SubmitResultOutcome(
      leaderboard: _leaderboard(board),
      previousRank: previousRank,
    );
  }

  @override
  Future<void> deleteResult(String leaderboardId) async {
    await _wait();
    final board = _find(leaderboardId);
    board
      ..my = null
      ..myNote = ''
      ..myHiddenReason = null;
  }

  @override
  Future<ReactionState> setReaction(String resultId, {required bool on}) async {
    await _wait();
    final (board, result) = _findResult(resultId);
    if (board.my == null) throw const ArenaLockedFailure();
    if (identical(result, board.my)) throw const ArenaOwnResultFailure();
    if (result.reactedByMe != on) {
      result
        ..reactedByMe = on
        ..reactions += on ? 1 : -1;
    }
    return ReactionState(
      reactionsCount: result.reactions,
      reactedByMe: result.reactedByMe,
    );
  }

  @override
  Future<void> report(
    String resultId, {
    required ArenaReportReason reason,
    String comment = '',
  }) async {
    await _wait();
    final (board, _) = _findResult(resultId);
    if (board.my == null) throw const ArenaLockedFailure();
  }

  // --- расчёт ---------------------------------------------------------------

  Future<void> _wait() =>
      latency == Duration.zero ? Future.value() : Future.delayed(latency);

  _Board _find(String id) {
    for (final board in _boards) {
      if (board.id == id) return board;
    }
    throw const ArenaNotFoundFailure();
  }

  (_Board, _Result) _findResult(String resultId) {
    for (final board in _boards) {
      for (final result in [...board.others, ?board.my]) {
        if (result.id == resultId) return (board, result);
      }
    }
    throw const ArenaNotFoundFailure();
  }

  /// Результаты в рейтинге (без снятого моего) по `rank_value`, при равенстве —
  /// раньше внесённый выше; с местами `RANK()`.
  List<(int, _Result)> _ranked(_Board board) {
    final visible = [
      ...board.others,
      if (board.my != null && board.myHiddenReason == null) board.my!,
    ];
    num key(_Result r) => ArenaRanking.rankValue(board.scoreType, r.score);
    visible.sort((a, b) {
      final byValue = key(a).compareTo(key(b));
      return byValue != 0 ? byValue : a.submittedAt.compareTo(b.submittedAt);
    });
    final ranks = ArenaRanking.ranks([for (final r in visible) key(r)]);
    return [for (var i = 0; i < visible.length; i++) (ranks[i], visible[i])];
  }

  Leaderboard _leaderboard(_Board board) {
    final ranked = _ranked(board);
    final my = board.my;
    final locked = my == null;
    int? myRank;
    for (final (rank, result) in ranked) {
      if (identical(result, my)) myRank = rank;
    }
    return Leaderboard(
      leaderboardId: board.id,
      title: board.title,
      scoreType: board.scoreType,
      day: board.day,
      block: board.block,
      participantsCount: board.participants,
      submittedCount: ranked.length,
      notSubmittedCount:
          board.participants -
          ranked.length -
          (board.myHiddenReason != null ? 1 : 0),
      locked: locked,
      teaserAvatars: locked ? _teaser(board) : const [],
      myResult: my == null
          ? null
          : MyLeaderboardResult(
              resultId: my.id,
              rank: myRank,
              score: my.score,
              note: board.myNote,
              hidden: board.myHiddenReason == null
                  ? null
                  : ResultHidden(reason: board.myHiddenReason!),
              submittedAt: null,
              modifiedAt: null,
            ),
      entries: locked
          ? const []
          : [
              for (final (rank, result) in ranked)
                LeaderboardEntry(
                  rank: rank,
                  resultId: result.id,
                  userId: identical(result, my) ? 'u-me' : 'u-${result.id}',
                  displayName: result.name,
                  avatarUrl: null,
                  score: result.score,
                  isMe: identical(result, my),
                  reactionsCount: result.reactions,
                  reactedByMe: result.reactedByMe,
                ),
            ],
    );
  }

  /// До 5 последних закрывших, без имён (R-1.11).
  List<TeaserAvatar> _teaser(_Board board) {
    final latest = [...board.others]
      ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
    return [for (final _ in latest.take(5)) const TeaserAvatar()];
  }

  LeaderboardSummary _summary(_Board board) {
    final leaderboard = _leaderboard(board);
    final my = leaderboard.myResult;
    return LeaderboardSummary(
      leaderboardId: board.id,
      title: board.title,
      scoreType: board.scoreType,
      blockType: board.block.blockType,
      day: board.day,
      participantsCount: leaderboard.participantsCount,
      submittedCount: leaderboard.submittedCount,
      notSubmittedCount: leaderboard.notSubmittedCount,
      lastResultAt: board.lastResultAt,
      myStatus: switch (my) {
        null => MyLeaderboardStatus.notSubmitted,
        MyLeaderboardResult(hidden: _?) => MyLeaderboardStatus.hidden,
        _ => MyLeaderboardStatus.submitted,
      },
      myRank: my?.rank,
      myScore: my?.score,
      myReactionsCount: board.my?.reactions ?? 0,
      top: leaderboard.locked
          ? const []
          : [
              for (final entry in leaderboard.entries.take(3))
                LeaderboardTopEntry(
                  rank: entry.rank,
                  displayName: entry.displayName,
                  avatarUrl: entry.avatarUrl,
                  score: entry.score,
                ),
            ],
      teaserAvatars: leaderboard.teaserAvatars,
    );
  }

  // --- данные концепта --------------------------------------------------------

  static const _meName = 'Максим К.';

  static const _strength = (
    id: 'p-strength',
    name: 'Strength 8 weeks',
    nameRu: 'Сила 8 недель',
  );
  static const _mobility = (
    id: 'p-mobility',
    name: 'Mobility',
    nameRu: 'Мобильность',
  );

  static ArenaProgramDay _day(
    ({String id, String name, String nameRu}) program,
    int week,
    int day,
  ) => ArenaProgramDay(
    trainerId: 't-alexey',
    trainerDisplayName: 'Алексей Смирнов',
    programId: program.id,
    programName: program.name,
    programNameRu: program.nameRu,
    dayKey: '${program.id}-w$week-d$day',
    weekNumber: week,
    dayNumber: day,
  );

  static List<_Result> _results(
    String board,
    List<(String, ArenaScore, int)> rows,
  ) => [
    for (var i = 0; i < rows.length; i++)
      _Result(
        id: 'r-$board-$i',
        name: rows[i].$1,
        score: rows[i].$2,
        submittedAt: i,
        reactions: rows[i].$3,
      ),
  ];

  static ArenaScore _rr(int rounds, int reps) =>
      ArenaScore(rounds: rounds, reps: reps);

  static List<_Board> _seed() => [
    _Board(
      id: 'lb-row-2k',
      title: 'Гребля 2 км',
      scoreType: ScoreType.time,
      day: _day(_strength, 1, 5),
      block: const LeaderboardBlock(blockType: 'conditioning'),
      participants: 9,
      lastResultAt: DateTime.utc(2026, 12, 7, 18),
      others: _results('row', const [
        ('Дмитрий П.', ArenaScore.time(418), 3),
        ('Анна К.', ArenaScore.time(430), 2),
        ('Игорь С.', ArenaScore.time(442), 1),
        ('Мария Л.', ArenaScore.time(455), 0),
        ('Олег Т.', ArenaScore.time(478), 0),
        ('Сергей В.', ArenaScore.time(500), 1),
        ('Катя Н.', ArenaScore.time(524), 0),
        ('Павел Р.', ArenaScore.time(545), 0),
      ]),
      my: _Result(
        id: 'r-row-me',
        name: _meName,
        score: const ArenaScore.time(461),
        submittedAt: 3,
        reactions: 2,
      ),
    ),
    _Board(
      id: 'lb-fran',
      title: 'Fran',
      scoreType: ScoreType.time,
      day: _day(_strength, 2, 3),
      block: const LeaderboardBlock(
        blockType: 'for_time',
        rounds: 3,
        timeCapSec: 720,
        instruction: '21-15-9',
      ),
      participants: 12,
      lastResultAt: DateTime.utc(2026, 12, 6, 19),
      others: _results('fran', const [
        ('Дмитрий П.', ArenaScore.time(372), 7),
        ('Анна К.', ArenaScore.time(427), 4),
        ('Игорь С.', ArenaScore.time(495), 3),
        ('Мария Л.', ArenaScore.time(520), 5),
        ('Олег Т.', ArenaScore.time(598), 1),
        ('Сергей В.', ArenaScore.time(680), 0),
        ('Катя Н.', ArenaScore.capped(142), 2),
        ('Павел Р.', ArenaScore.capped(118), 0),
        ('Лена Ф.', ArenaScore.capped(96), 1),
      ]),
    ),
    _Board(
      id: 'lb-cindy',
      title: 'Cindy',
      scoreType: ScoreType.roundsReps,
      day: _day(_strength, 1, 6),
      block: const LeaderboardBlock(blockType: 'amrap', durationSec: 1200),
      participants: 8,
      lastResultAt: DateTime.utc(2026, 12, 5, 17),
      others: _results('cindy', [
        ('Игорь С.', _rr(19, 3), 4),
        ('Анна К.', _rr(17, 10), 1),
        ('Дмитрий П.', _rr(16, 5), 0),
        ('Мария Л.', _rr(15, 0), 2),
        ('Олег Т.', _rr(14, 12), 0),
        ('Катя Н.', _rr(13, 3), 0),
        ('Павел Р.', _rr(12, 8), 0),
      ]),
      my: _Result(
        id: 'r-cindy-me',
        name: _meName,
        score: _rr(18, 7),
        submittedAt: 2,
        reactions: 3,
      ),
    ),
    _Board(
      id: 'lb-murph',
      title: 'Murph',
      scoreType: ScoreType.time,
      day: _day(_mobility, 2, 1),
      block: const LeaderboardBlock(blockType: 'for_time'),
      participants: 4,
      lastResultAt: DateTime.utc(2026, 12, 3, 9),
      others: _results('murph', const [
        ('Анна К.', ArenaScore.time(2370), 1),
        ('Игорь С.', ArenaScore.time(2465), 0),
        ('Олег Т.', ArenaScore.time(2750), 0),
      ]),
      my: _Result(
        id: 'r-murph-me',
        name: _meName,
        score: const ArenaScore.time(2290),
        submittedAt: 0,
        reactions: 1,
      ),
    ),
    _Board(
      id: 'lb-grace',
      title: 'Grace',
      scoreType: ScoreType.time,
      day: _day(_strength, 2, 5),
      block: const LeaderboardBlock(blockType: 'for_time', timeCapSec: 600),
      participants: 7,
      lastResultAt: DateTime.utc(2026, 12, 2, 20),
      others: _results('grace', const [
        ('Дмитрий П.', ArenaScore.time(252), 2),
        ('Анна К.', ArenaScore.time(281), 1),
        ('Игорь С.', ArenaScore.time(310), 0),
        ('Мария Л.', ArenaScore.time(344), 1),
        ('Олег Т.', ArenaScore.time(390), 0),
      ]),
      my: _Result(
        id: 'r-grace-me',
        name: _meName,
        score: const ArenaScore.time(242),
        submittedAt: 5,
        reactions: 0,
      ),
      myHiddenReason: 'не тот вес на трастерах',
    ),
    _Board(
      id: 'lb-squat-1rm',
      title: '1ПМ приседа',
      scoreType: ScoreType.loadKg,
      day: _day(_strength, 3, 1),
      block: const LeaderboardBlock(blockType: 'strength'),
      participants: 12,
      lastResultAt: DateTime.utc(2026, 11, 30),
      others: const [],
    ),
  ];
}

class _Board {
  _Board({
    required this.id,
    required this.title,
    required this.scoreType,
    required this.day,
    required this.block,
    required this.participants,
    required this.lastResultAt,
    required this.others,
    this.my,
    this.myHiddenReason,
  });

  final String id;
  final String title;
  final ScoreType scoreType;
  final ArenaProgramDay day;
  final LeaderboardBlock block;
  final int participants;
  DateTime lastResultAt;
  final List<_Result> others;
  _Result? my;
  String myNote = '';
  String? myHiddenReason;
}

class _Result {
  _Result({
    required this.id,
    required this.name,
    required this.score,
    required this.submittedAt,
    this.reactions = 0,
  });

  final String id;
  final String name;
  final ArenaScore score;
  final int submittedAt;
  int reactions;
  bool reactedByMe = false;
}
