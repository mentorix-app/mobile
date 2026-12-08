import 'package:mentorix_app/features/arena/domain/entities/leaderboard.dart';

/// Ответ `PUT …/result`: рейтинг после записи и место до неё.
class SubmitResultOutcome {
  const SubmitResultOutcome({required this.leaderboard, this.previousRank});

  final Leaderboard leaderboard;

  /// `null` — результата раньше не было (первая отправка) или он был снят.
  final int? previousRank;

  int? get newRank => leaderboard.myResult?.rank;

  /// S-18 показывается после первой отправки или смены места (MOB-1.4).
  bool get shouldReveal =>
      newRank != null && (previousRank == null || previousRank != newRank);
}
