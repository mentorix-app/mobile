import 'package:mentorix_app/features/arena/domain/entities/arena_program_day.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard_block.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard_entry.dart';
import 'package:mentorix_app/features/arena/domain/entities/my_leaderboard_result.dart';
import 'package:mentorix_app/features/arena/domain/entities/score_type.dart';
import 'package:mentorix_app/features/arena/domain/entities/teaser_avatar.dart';

/// Рейтинг комплекса (`GET /client/leaderboards/{id}`), открытый или закрытый.
class Leaderboard {
  const Leaderboard({
    required this.leaderboardId,
    required this.title,
    required this.scoreType,
    required this.day,
    required this.block,
    required this.participantsCount,
    required this.submittedCount,
    required this.notSubmittedCount,
    required this.locked,
    required this.teaserAvatars,
    required this.myResult,
    required this.entries,
  });

  final String leaderboardId;
  final String title;
  final ScoreType scoreType;
  final ArenaProgramDay day;
  final LeaderboardBlock block;

  /// Все участники (R-1.8).
  final int participantsCount;

  /// Результаты в рейтинге, без снятых.
  final int submittedCount;

  /// Участники без результата.
  final int notSubmittedCount;

  /// Нет своего результата (give-to-get, R-1.11): имён и результатов нет.
  final bool locked;
  final List<TeaserAvatar> teaserAvatars;
  final MyLeaderboardResult? myResult;
  final List<LeaderboardEntry> entries;

  /// Мой результат снят тренером: рейтинг открыт, своей строки нет.
  bool get isMyResultHidden => myResult?.hidden != null;

  /// Ни одного результата в рейтинге.
  bool get isEmpty => submittedCount == 0 && entries.isEmpty;

  LeaderboardEntry? get myEntry {
    for (final entry in entries) {
      if (entry.isMe) return entry;
    }
    return null;
  }

  Leaderboard copyWith({List<LeaderboardEntry>? entries}) => Leaderboard(
    leaderboardId: leaderboardId,
    title: title,
    scoreType: scoreType,
    day: day,
    block: block,
    participantsCount: participantsCount,
    submittedCount: submittedCount,
    notSubmittedCount: notSubmittedCount,
    locked: locked,
    teaserAvatars: teaserAvatars,
    myResult: myResult,
    entries: entries ?? this.entries,
  );
}
