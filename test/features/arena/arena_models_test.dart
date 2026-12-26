import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/core/config/api_config.dart';
import 'package:mentorix_app/features/arena/data/models/arena_score_model.dart';
import 'package:mentorix_app/features/arena/data/models/leaderboard_model.dart';
import 'package:mentorix_app/features/arena/data/models/leaderboard_summary_model.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_score.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard_summary.dart';
import 'package:mentorix_app/features/arena/domain/entities/score_type.dart';

const _score = {
  'time_sec': 468,
  'is_capped': false,
  'rounds': null,
  'reps': null,
  'load_kg': null,
  'distance_m': null,
  'calories': null,
};

Map<String, dynamic> _open() => {
  'leaderboard_id': 'lb-1',
  'title': 'Fran',
  'score_type': 'time',
  'trainer_id': 't-1',
  'trainer_display_name': 'Алексей Смирнов',
  'program_id': 'p-1',
  'program_name': 'Strength 8 weeks',
  'program_name_ru': 'Сила 8 недель',
  'day_key': 'd-1',
  'week_number': 2,
  'day_number': 3,
  'block': {
    'block_type': 'for_time',
    'rounds': 3,
    'time_cap_sec': 720,
    'duration_sec': null,
    'instruction': '21-15-9',
    'exercises': [],
  },
  'participants_count': 12,
  'submitted_count': 10,
  'not_submitted_count': 1,
  'locked': false,
  'teaser_avatars': [],
  'my_result': {
    'result_id': 'r-me',
    'rank': 3,
    'score': _score,
    'note': 'Подтягивания по 3',
    'hidden': null,
    'submitted_at': '2026-11-24T18:40:00Z',
    'modified_at': '2026-11-24T18:40:00Z',
  },
  'entries': [
    {
      'rank': 1,
      'result_id': 'r-1',
      'user_id': 'u-1',
      'display_name': 'Дмитрий П.',
      'avatar_url': '/users/u-1/avatar?exp=1&sig=x',
      'score': {..._score, 'time_sec': 372},
      'is_me': false,
      'reactions_count': 7,
      'reacted_by_me': true,
      'something_new': {'nested': true},
    },
    'not an object',
    {'rank': 2, 'display_name': 'без result_id'},
  ],
  'unknown_field': 42,
};

void main() {
  group('LeaderboardModel', () {
    test('открытый рейтинг по контракту F1', () {
      final board = LeaderboardModel.fromJson(_open());
      expect(board.scoreType, ScoreType.time);
      expect(board.day.programNameFor('ru'), 'Сила 8 недель');
      expect(board.day.programNameFor('en'), 'Strength 8 weeks');
      expect(board.day.weekNumber, 2);
      expect(board.block.timeCapSec, 720);
      expect(board.locked, isFalse);
      expect(board.myResult!.rank, 3);
      expect(board.myResult!.score, const ArenaScore.time(468));
      expect(board.myResult!.hidden, isNull);
      // Не-объект и строка без result_id пропущены, остальное разобрано.
      expect(board.entries, hasLength(1));
      expect(board.entries.single.reactedByMe, isTrue);
      expect(board.entries.single.score.timeSec, 372);
    });

    test('закрытый: my_result null, entries пусто, тизер без имён', () {
      final json = _open()
        ..['locked'] = true
        ..['my_result'] = null
        ..['entries'] = []
        ..['teaser_avatars'] = [
          {'avatar_url': null, 'initials': 'ДП'},
          {'avatar_url': '/a'},
        ];
      final board = LeaderboardModel.fromJson(json);
      expect(board.locked, isTrue);
      expect(board.myResult, isNull);
      expect(board.teaserAvatars, hasLength(2));
      expect(board.teaserAvatars.last.avatarUrl, '${ApiConfig.baseUrl}/a');
    });

    test('снят тренером: причина', () {
      final json = _open();
      (json['my_result'] as Map<String, dynamic>)
        ..['rank'] = null
        ..['hidden'] = {'hidden_at': '2026-11-25T10:00:00Z', 'reason': 'не тот вес'};
      final board = LeaderboardModel.fromJson(json);
      expect(board.isMyResultHidden, isTrue);
      expect(board.myResult!.hidden!.reason, 'не тот вес');
      expect(board.myResult!.rank, isNull);
    });

    test('null и типы не те не роняют разбор', () {
      final json = _open()
        ..['participants_count'] = null
        ..['week_number'] = '2'
        ..['block'] = null
        ..['teaser_avatars'] = 'x'
        ..['program_name_ru'] = null;
      final board = LeaderboardModel.fromJson(json);
      expect(board.participantsCount, 0);
      expect(board.day.weekNumber, 2);
      expect(board.block.timeCapSec, isNull);
      expect(board.teaserAvatars, isEmpty);
      expect(board.day.programNameFor('ru'), 'Strength 8 weeks');
    });

    test('неизвестный score_type — FormatException', () {
      expect(
        () => LeaderboardModel.fromJson(_open()..['score_type'] = 'pace'),
        throwsFormatException,
      );
    });
  });

  group('LeaderboardSummaryModel', () {
    test('элемент табло', () {
      final summary = LeaderboardSummaryModel.fromJson({
        'leaderboard_id': 'lb-2',
        'title': 'Cindy',
        'score_type': 'rounds_reps',
        'block_type': 'amrap',
        'week_number': 1,
        'day_number': 6,
        'participants_count': 8,
        'submitted_count': 8,
        'not_submitted_count': 0,
        'last_result_at': '2026-12-01T10:00:00Z',
        'my_status': 'submitted',
        'my_rank': 2,
        'my_score': {'rounds': 18, 'reps': 7},
        'my_reactions_count': 3,
        'top': [
          {'rank': 1, 'display_name': 'Игорь С.', 'score': {'rounds': 19, 'reps': 3}},
        ],
        'teaser_avatars': [],
      });
      expect(summary.myStatus, MyLeaderboardStatus.submitted);
      expect(summary.isOpen, isTrue);
      expect(summary.myScore, const ArenaScore(rounds: 18, reps: 7));
      expect(summary.top.single.displayName, 'Игорь С.');
      expect(summary.lastResultAt, DateTime.utc(2026, 12, 1, 10));
    });

    test('неизвестный my_status — не внесён', () {
      expect(MyLeaderboardStatus.fromWire('weird'), MyLeaderboardStatus.notSubmitted);
      expect(MyLeaderboardStatus.fromWire('hidden'), MyLeaderboardStatus.hidden);
    });
  });

  group('тело PUT …/result', () {
    test('по типу, без лишних полей', () {
      expect(
        ArenaScoreModel.toRequestJson(ScoreType.time, const ArenaScore.time(468)),
        {'time_sec': 468},
      );
      expect(
        ArenaScoreModel.toRequestJson(ScoreType.time, const ArenaScore.capped(142)),
        {'is_capped': true, 'reps': 142},
      );
      expect(
        ArenaScoreModel.toRequestJson(
          ScoreType.roundsReps,
          const ArenaScore(rounds: 18, reps: 7),
        ),
        {'rounds': 18, 'reps': 7},
      );
      expect(
        ArenaScoreModel.toRequestJson(
          ScoreType.loadKg,
          const ArenaScore(loadKg: 102.5),
        ),
        {'load_kg': 102.5},
      );
    });

    test('load_kg строкой из numeric разбирается', () {
      expect(ArenaScoreModel.fromJson({'load_kg': '102.50'}).loadKg, 102.5);
    });
  });
}
