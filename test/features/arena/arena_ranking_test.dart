import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/features/arena/domain/arena_ranking.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_score.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_seen.dart';
import 'package:mentorix_app/features/arena/domain/entities/score_type.dart';

void main() {
  test('rank_value как на сервере', () {
    expect(ArenaRanking.rankValue(ScoreType.time, const ArenaScore.time(468)), 468);
    expect(
      ArenaRanking.rankValue(ScoreType.time, const ArenaScore.capped(142)),
      1000000 - 142,
    );
    expect(
      ArenaRanking.rankValue(
        ScoreType.roundsReps,
        const ArenaScore(rounds: 18, reps: 7),
      ),
      -180007,
    );
    expect(
      ArenaRanking.rankValue(ScoreType.loadKg, const ArenaScore(loadKg: 102.5)),
      -102.5,
    );
  });

  test('CAP всегда ниже финишировавших, между собой — по повторам', () {
    final finished = ArenaRanking.rankValue(
      ScoreType.time,
      const ArenaScore.time(86400),
    );
    final cap142 = ArenaRanking.rankValue(ScoreType.time, const ArenaScore.capped(142));
    final cap96 = ArenaRanking.rankValue(ScoreType.time, const ArenaScore.capped(96));
    expect(finished < cap142, isTrue);
    expect(cap142 < cap96, isTrue);
  });

  test('RANK(): равные делят место', () {
    expect(ArenaRanking.ranks([1, 2, 2, 4]), [1, 2, 2, 4]);
    expect(ArenaRanking.ranks([5, 5, 5]), [1, 1, 1]);
  });

  test('процент обойдённых: #3 из 10 → 70', () {
    expect(ArenaRanking.betterThanPercent(rank: 3, total: 10), 70);
    expect(ArenaRanking.betterThanPercent(rank: 1, total: 1), 0);
  });

  group('дельта D-22', () {
    test('нет сохранённого — изменений нет', () {
      expect(
        ArenaChange.between(seen: null, rank: 5, reactions: 3).hasChange,
        isFalse,
      );
    });

    test('обогнали на 1 и +2 🔥', () {
      final change = ArenaChange.between(
        seen: const ArenaSeen(rank: 4, reactions: 1),
        rank: 5,
        reactions: 3,
      );
      expect(change.rankDelta, 1);
      expect(change.newReactions, 2);
    });

    test('сняли 🔥 — не отрицательное число', () {
      final change = ArenaChange.between(
        seen: const ArenaSeen(rank: 2, reactions: 3),
        rank: 2,
        reactions: 1,
      );
      expect(change.hasChange, isFalse);
    });
  });
}
