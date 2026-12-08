import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/features/arena/arena_entry.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_score.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_result_draft.dart';

void main() {
  ArenaResultRequest request(ScoreType type, {int? cap, ArenaTimerResult? timer, ArenaScore? current}) =>
      ArenaResultRequest(
        leaderboardId: 'lb',
        title: 'Fran',
        scoreType: type,
        timeCapSec: cap,
        timerResult: timer,
        currentScore: current,
      );

  test('время из таймера', () {
    final draft = ArenaResultDraft.from(
      request(ScoreType.time, cap: 720, timer: const ArenaTimerResult(timeSec: 468)),
    );
    expect(draft.score(ScoreType.time), const ArenaScore.time(468));
    draft.dispose();
  });

  test('CAP из таймера → повторы; без кэпа CAP недоступен', () {
    final capped = ArenaResultDraft.from(
      request(ScoreType.time, cap: 720, timer: const ArenaTimerResult(isCapped: true)),
    );
    expect(capped.capped.value, isTrue);
    expect(capped.score(ScoreType.time), isNull);
    capped.primary.text = '142';
    expect(capped.score(ScoreType.time), const ArenaScore.capped(142));
    capped.dispose();

    final noCap = ArenaResultDraft.from(
      request(ScoreType.time, timer: const ArenaTimerResult(isCapped: true)),
    );
    expect(noCap.capped.value, isFalse);
    noCap.dispose();
  });

  test('раунды из таймера, повторы по умолчанию 0', () {
    final draft = ArenaResultDraft.from(
      request(ScoreType.roundsReps, timer: const ArenaTimerResult(rounds: 18)),
    );
    expect(draft.score(ScoreType.roundsReps), const ArenaScore(rounds: 18, reps: 0));
    draft.dispose();
  });

  test('кг с запятой; дробные повторы не принимаются', () {
    final draft = ArenaResultDraft.from(request(ScoreType.loadKg));
    draft.primary.text = '102,5';
    expect(draft.score(ScoreType.loadKg), const ArenaScore(loadKg: 102.5));
    draft.primary.text = '';
    expect(draft.score(ScoreType.loadKg), isNull);
    expect(draft.score(ScoreType.reps), isNull);
    draft.primary.text = '1.5';
    expect(draft.score(ScoreType.reps), isNull);
    draft.dispose();
  });

  test('правка своего результата: значения подставлены', () {
    final draft = ArenaResultDraft.from(
      request(ScoreType.loadKg, current: const ArenaScore(loadKg: 100)),
    );
    expect(draft.primary.text, '100');
    draft.dispose();
  });
}
