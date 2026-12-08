import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_score.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard_entry.dart';
import 'package:mentorix_app/features/arena/domain/entities/score_type.dart';
import 'package:mentorix_app/features/arena/presentation/arena_score_format.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

void main() {
  final ru = lookupAppLocalizations(const Locale('ru'));
  final en = lookupAppLocalizations(const Locale('en'));

  setUpAll(() => initializeDateFormatting());

  String f(ArenaScore s, ScoreType t, [AppLocalizations? l10n]) =>
      ArenaScoreFormat.format(s, t, l10n ?? ru);

  // В ru разделитель разрядов — неразрывный пробел.
  String nb(String s) => s.replaceAll(' ', ' ');

  test('показ по типу (F1)', () {
    expect(f(const ArenaScore.time(468), ScoreType.time), '7:48');
    expect(f(const ArenaScore.time(2290), ScoreType.time), '38:10');
    expect(f(const ArenaScore.time(3725), ScoreType.time), '1:02:05');
    expect(f(const ArenaScore.capped(142), ScoreType.time), 'CAP 142');
    expect(f(const ArenaScore(rounds: 18, reps: 7), ScoreType.roundsReps), '18+7');
    expect(f(const ArenaScore(reps: 142), ScoreType.reps), '142');
    expect(f(const ArenaScore(loadKg: 102.5), ScoreType.loadKg), '102,5 кг');
    expect(f(const ArenaScore(loadKg: 100), ScoreType.loadKg), '100 кг');
    expect(nb(f(const ArenaScore(distanceM: 2000), ScoreType.distanceM)), '2 000 м');
    expect(f(const ArenaScore(calories: 45), ScoreType.calories), '45 ккал');
  });

  test('английская локаль', () {
    expect(f(const ArenaScore(loadKg: 102.5), ScoreType.loadKg, en), '102.5 kg');
    expect(f(const ArenaScore(distanceM: 2000), ScoreType.distanceM, en), '2,000 m');
    expect(f(const ArenaScore(calories: 45), ScoreType.calories, en), '45 kcal');
  });

  LeaderboardEntry entry(ArenaScore score) => LeaderboardEntry(
    rank: 2,
    resultId: 'r',
    userId: 'u',
    displayName: 'Анна К.',
    avatarUrl: null,
    score: score,
    isMe: false,
    reactionsCount: 0,
    reactedByMe: false,
  );

  test('разница до места выше', () {
    expect(
      ArenaScoreFormat.gap(
        const ArenaScore.time(468),
        entry(const ArenaScore.time(427)),
        ScoreType.time,
        ru,
      ),
      '−0:41',
    );
    expect(
      ArenaScoreFormat.gap(
        const ArenaScore.capped(96),
        entry(const ArenaScore.time(427)),
        ScoreType.time,
        ru,
      ),
      isNull,
    );
    expect(
      ArenaScoreFormat.gap(
        const ArenaScore(loadKg: 100),
        entry(const ArenaScore(loadKg: 102.5)),
        ScoreType.loadKg,
        ru,
      ),
      '+2,5 кг',
    );
  });
}
