import 'package:mentorix_app/features/arena/domain/entities/arena_program_day.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_score.dart';
import 'package:mentorix_app/features/arena/domain/entities/score_type.dart';
import 'package:mentorix_app/features/arena/domain/entities/teaser_avatar.dart';

/// Мой статус в Арене (`my_status`).
enum MyLeaderboardStatus {
  notSubmitted,
  submitted,

  /// Результат снят тренером.
  hidden;

  /// Неизвестное значение — «не внесён»: так карточка ведёт в день, а не
  /// обещает рейтинг, которого нет.
  static MyLeaderboardStatus fromWire(Object? value) => switch (value) {
    'submitted' => submitted,
    'hidden' => hidden,
    _ => notSubmitted,
  };
}

/// Строка топа в карточке табло (`top[]`, до 3; пусто, пока рейтинг закрыт).
class LeaderboardTopEntry {
  const LeaderboardTopEntry({
    required this.rank,
    required this.displayName,
    required this.avatarUrl,
    required this.score,
  });

  final int rank;
  final String displayName;
  final String? avatarUrl;
  final ArenaScore score;
}

/// Элемент табло (`GET /client/leaderboards`).
class LeaderboardSummary {
  const LeaderboardSummary({
    required this.leaderboardId,
    required this.title,
    required this.scoreType,
    required this.blockType,
    required this.day,
    required this.participantsCount,
    required this.submittedCount,
    required this.notSubmittedCount,
    required this.lastResultAt,
    required this.myStatus,
    required this.myRank,
    required this.myScore,
    required this.myReactionsCount,
    required this.top,
    required this.teaserAvatars,
  });

  final String leaderboardId;
  final String title;
  final ScoreType scoreType;
  final String? blockType;
  final ArenaProgramDay day;
  final int participantsCount;
  final int submittedCount;
  final int notSubmittedCount;
  final DateTime? lastResultAt;
  final MyLeaderboardStatus myStatus;
  final int? myRank;
  final ArenaScore? myScore;
  final int myReactionsCount;
  final List<LeaderboardTopEntry> top;
  final List<TeaserAvatar> teaserAvatars;

  /// Рейтинг открыт: есть свой результат, даже снятый (R-1.11).
  bool get isOpen => myStatus != MyLeaderboardStatus.notSubmitted;
}
