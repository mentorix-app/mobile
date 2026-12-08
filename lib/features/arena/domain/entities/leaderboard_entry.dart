import 'package:mentorix_app/features/arena/domain/entities/arena_score.dart';

/// Строка открытого рейтинга (`entries[]`).
class LeaderboardEntry {
  const LeaderboardEntry({
    required this.rank,
    required this.resultId,
    required this.userId,
    required this.displayName,
    required this.avatarUrl,
    required this.score,
    required this.isMe,
    required this.reactionsCount,
    required this.reactedByMe,
  });

  /// Место по `RANK()`: равные делят место (1, 2, 2, 4), R-1.12.
  final int rank;
  final String resultId;
  final String? userId;
  final String displayName;
  final String? avatarUrl;
  final ArenaScore score;
  final bool isMe;
  final int reactionsCount;
  final bool reactedByMe;

  LeaderboardEntry copyWith({int? reactionsCount, bool? reactedByMe}) =>
      LeaderboardEntry(
        rank: rank,
        resultId: resultId,
        userId: userId,
        displayName: displayName,
        avatarUrl: avatarUrl,
        score: score,
        isMe: isMe,
        reactionsCount: reactionsCount ?? this.reactionsCount,
        reactedByMe: reactedByMe ?? this.reactedByMe,
      );
}
