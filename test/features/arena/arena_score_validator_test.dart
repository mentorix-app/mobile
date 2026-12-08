import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/features/arena/domain/arena_score_validator.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_score.dart';
import 'package:mentorix_app/features/arena/domain/entities/score_type.dart';

void main() {
  ArenaScoreError? check(ScoreType t, ArenaScore s, {int? cap, String note = ''}) =>
      ArenaScoreValidator.validate(t, s, timeCapSec: cap, note: note);

  group('time', () {
    test('1…86400 и не больше кэпа', () {
      expect(check(ScoreType.time, const ArenaScore.time(1)), isNull);
      expect(check(ScoreType.time, const ArenaScore.time(86400)), isNull);
      expect(
        check(ScoreType.time, const ArenaScore.time(0)),
        ArenaScoreError.timeOutOfRange,
      );
      expect(
        check(ScoreType.time, const ArenaScore.time(86401)),
        ArenaScoreError.timeOutOfRange,
      );
      expect(check(ScoreType.time, const ArenaScore.time(720), cap: 720), isNull);
      expect(
        check(ScoreType.time, const ArenaScore.time(721), cap: 720),
        ArenaScoreError.timeOverCap,
      );
      expect(check(ScoreType.time, const ArenaScore()), ArenaScoreError.missingValue);
    });

    test('CAP — только при кэпе, повторы 0…100000', () {
      expect(
        check(ScoreType.time, const ArenaScore.capped(10)),
        ArenaScoreError.capNotAllowed,
      );
      expect(check(ScoreType.time, const ArenaScore.capped(0), cap: 600), isNull);
      expect(
        check(ScoreType.time, const ArenaScore.capped(100000), cap: 600),
        isNull,
      );
      expect(
        check(ScoreType.time, const ArenaScore.capped(100001), cap: 600),
        ArenaScoreError.cappedRepsOutOfRange,
      );
    });
  });

  test('rounds_reps: раунды 0…1000, повторы 0…9999', () {
    expect(check(ScoreType.roundsReps, const ArenaScore(rounds: 0, reps: 0)), isNull);
    expect(
      check(ScoreType.roundsReps, const ArenaScore(rounds: 1001, reps: 0)),
      ArenaScoreError.roundsOutOfRange,
    );
    expect(
      check(ScoreType.roundsReps, const ArenaScore(rounds: 18, reps: 10000)),
      ArenaScoreError.roundRepsOutOfRange,
    );
  });

  test('reps, distance_m, calories — от 1', () {
    expect(check(ScoreType.reps, const ArenaScore(reps: 1)), isNull);
    expect(
      check(ScoreType.reps, const ArenaScore(reps: 0)),
      ArenaScoreError.repsOutOfRange,
    );
    expect(
      check(ScoreType.distanceM, const ArenaScore(distanceM: 1000001)),
      ArenaScoreError.distanceOutOfRange,
    );
    expect(check(ScoreType.calories, const ArenaScore(calories: 100000)), isNull);
    expect(
      check(ScoreType.calories, const ArenaScore(calories: 0)),
      ArenaScoreError.caloriesOutOfRange,
    );
  });

  test('load_kg: 0,25…1000 с шагом 0,25', () {
    expect(check(ScoreType.loadKg, const ArenaScore(loadKg: 0.25)), isNull);
    expect(check(ScoreType.loadKg, const ArenaScore(loadKg: 102.5)), isNull);
    expect(check(ScoreType.loadKg, const ArenaScore(loadKg: 1000)), isNull);
    expect(
      check(ScoreType.loadKg, const ArenaScore(loadKg: 0)),
      ArenaScoreError.loadOutOfRange,
    );
    expect(
      check(ScoreType.loadKg, const ArenaScore(loadKg: 1000.25)),
      ArenaScoreError.loadOutOfRange,
    );
    expect(
      check(ScoreType.loadKg, const ArenaScore(loadKg: 102.3)),
      ArenaScoreError.loadStep,
    );
  });

  test('заметка не длиннее лимита', () {
    expect(
      check(
        ScoreType.reps,
        const ArenaScore(reps: 5),
        note: 'x' * (ArenaScoreValidator.maxNoteLength + 1),
      ),
      ArenaScoreError.noteTooLong,
    );
  });
}
