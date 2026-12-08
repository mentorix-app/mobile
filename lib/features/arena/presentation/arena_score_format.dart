import 'package:intl/intl.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_score.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard_entry.dart';
import 'package:mentorix_app/features/arena/domain/entities/score_type.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Показ результата по типу и локали (F1, столбец «Показ»): `7:48`, `CAP 142`,
/// `18+7`, `142`, `102,5 кг`, `2 000 м`, `45 ккал`.
abstract final class ArenaScoreFormat {
  static String format(
    ArenaScore score,
    ScoreType type,
    AppLocalizations l10n,
  ) {
    final locale = l10n.localeName;
    return switch (type) {
      ScoreType.time when score.isCapped => l10n.arenaScoreCapped(
        number(score.reps ?? 0, locale),
      ),
      ScoreType.time => duration(score.timeSec ?? 0),
      ScoreType.roundsReps => '${score.rounds ?? 0}+${score.reps ?? 0}',
      ScoreType.reps => number(score.reps ?? 0, locale),
      ScoreType.loadKg => l10n.arenaUnitKg(number(score.loadKg ?? 0, locale)),
      ScoreType.distanceM => l10n.arenaUnitMeters(
        number(score.distanceM ?? 0, locale),
      ),
      ScoreType.calories => l10n.arenaUnitKcal(
        number(score.calories ?? 0, locale),
      ),
    };
  }

  /// `m:ss`, от часа — `h:mm:ss`.
  static String duration(int totalSec) {
    final sec = totalSec < 0 ? 0 : totalSec;
    final h = sec ~/ 3600;
    final m = (sec % 3600) ~/ 60;
    final s = (sec % 60).toString().padLeft(2, '0');
    return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$s' : '$m:$s';
  }

  /// Число с разделителями локали и до двух знаков после запятой:
  /// `2 000`, `102,5`.
  static String number(num value, String locale) =>
      NumberFormat('#,##0.##', locale).format(value);

  /// Подпись типа результата в карточке: «время», «раунды», «кг».
  static String typeLabel(ScoreType type, AppLocalizations l10n) =>
      switch (type) {
        ScoreType.time => l10n.arenaScoreTypeTime,
        ScoreType.roundsReps => l10n.arenaScoreTypeRoundsReps,
        ScoreType.reps => l10n.arenaScoreTypeReps,
        ScoreType.loadKg => l10n.arenaScoreTypeLoadKg,
        ScoreType.distanceM => l10n.arenaScoreTypeDistanceM,
        ScoreType.calories => l10n.arenaScoreTypeCalories,
      };

  /// Сколько не хватает до [above] (S-18, «до N-го места: −0:41»). `null` —
  /// разницу честно не посчитать (раунды+повторы, CAP против финиша).
  static String? gap(
    ArenaScore mine,
    LeaderboardEntry above,
    ScoreType type,
    AppLocalizations l10n,
  ) {
    final theirs = above.score;
    final locale = l10n.localeName;
    switch (type) {
      case ScoreType.time:
        if (mine.isCapped != theirs.isCapped) return null;
        if (mine.isCapped) {
          return '+${number((theirs.reps ?? 0) - (mine.reps ?? 0), locale)}';
        }
        return '−${duration((mine.timeSec ?? 0) - (theirs.timeSec ?? 0))}';
      case ScoreType.roundsReps:
        return null;
      case ScoreType.reps:
        return '+${number((theirs.reps ?? 0) - (mine.reps ?? 0), locale)}';
      case ScoreType.loadKg:
        return '+${l10n.arenaUnitKg(number((theirs.loadKg ?? 0) - (mine.loadKg ?? 0), locale))}';
      case ScoreType.distanceM:
        return '+${l10n.arenaUnitMeters(number((theirs.distanceM ?? 0) - (mine.distanceM ?? 0), locale))}';
      case ScoreType.calories:
        return '+${l10n.arenaUnitKcal(number((theirs.calories ?? 0) - (mine.calories ?? 0), locale))}';
    }
  }
}
