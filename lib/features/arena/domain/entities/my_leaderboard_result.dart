import 'package:mentorix_app/features/arena/domain/entities/arena_score.dart';

/// Мой результат в рейтинге (`my_result`).
class MyLeaderboardResult {
  const MyLeaderboardResult({
    required this.resultId,
    required this.rank,
    required this.score,
    required this.note,
    required this.hidden,
    required this.submittedAt,
    required this.modifiedAt,
  });

  final String resultId;

  /// `null` у снятого тренером результата.
  final int? rank;
  final ArenaScore score;

  /// Заметку видят только автор и тренер (R-1.15).
  final String note;

  /// Снят тренером (R-1.16): причина видна автору. `null` — в рейтинге.
  final ResultHidden? hidden;
  final DateTime? submittedAt;
  final DateTime? modifiedAt;
}

/// `my_result.hidden`: когда и почему тренер снял результат.
class ResultHidden {
  const ResultHidden({this.hiddenAt, this.reason = ''});

  final DateTime? hiddenAt;
  final String reason;
}
