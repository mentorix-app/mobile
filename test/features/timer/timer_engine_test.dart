import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/features/timer/domain/timer_config.dart';
import 'package:mentorix_app/features/timer/domain/timer_engine.dart';
import 'package:mentorix_app/features/workout/domain/entities/block_type.dart';

void main() {
  test('отсчёт перед стартом', () {
    final config = TimerConfig.fromParams(type: BlockType.forTime, timeCapSec: 60);
    final snap = TimerEngine.snapshot(config, -3000, countdownMs: 5000);
    expect(snap.phase, TimerPhase.countdown);
    expect(snap.phaseIndex, -1);
    expect(snap.displayMs, 3000);
  });

  test('For Time: вверх до кэпа, на кэпе — конец с CAP', () {
    final config = TimerConfig.fromParams(type: BlockType.forTime, timeCapSec: 720);
    final running = TimerEngine.snapshot(config, 468000);
    expect(running.displayMs, 468000);
    expect(running.phaseRemainingMs, 252000);
    final capped = TimerEngine.snapshot(config, 720000);
    expect(capped.isFinished, isTrue);
    expect(capped.isCapped, isTrue);
    expect(capped.activeMs, 720000);
  });

  test('AMRAP: вниз, конец без CAP', () {
    final config = TimerConfig.fromParams(type: BlockType.amrap, durationSec: 600);
    expect(TimerEngine.snapshot(config, 100000).displayMs, 500000);
    final end = TimerEngine.snapshot(config, 600000);
    expect(end.isFinished, isTrue);
    expect(end.isCapped, isFalse);
  });

  test('EMOM: минута за минутой', () {
    final config = TimerConfig.fromParams(type: BlockType.emom, rounds: 10);
    final snap = TimerEngine.snapshot(config, 125000);
    expect(snap.round, 3);
    expect(snap.phaseIndex, 2);
    expect(snap.displayMs, 55000);
  });

  test('Intervals: работа, отдых, следующий раунд', () {
    final config = TimerConfig.fromParams(
      type: BlockType.intervals,
      rounds: 3,
      workSec: 20,
      restSec: 10,
    );
    final work = TimerEngine.snapshot(config, 5000);
    expect(work.phase, TimerPhase.work);
    expect(work.displayMs, 15000);
    final rest = TimerEngine.snapshot(config, 25000);
    expect(rest.phase, TimerPhase.rest);
    expect(rest.displayMs, 5000);
    expect(rest.round, 1);
    final second = TimerEngine.snapshot(config, 31000);
    expect(second.phase, TimerPhase.work);
    expect(second.round, 2);
    // 3 × 20 + 2 × 10 = 80 с: последнего отдыха нет.
    expect(TimerEngine.snapshot(config, 80000).isFinished, isTrue);
  });

  test('секундомер без кэпа не кончается сам', () {
    final config = TimerConfig.fromParams(type: BlockType.chipper);
    final snap = TimerEngine.snapshot(config, 3600000);
    expect(snap.isFinished, isFalse);
    expect(snap.phaseRemainingMs, isNull);
  });

  test('границы для уведомлений: интервалы', () {
    final config = TimerConfig.fromParams(
      type: BlockType.intervals,
      rounds: 2,
      workSec: 20,
      restSec: 10,
    );
    final boundaries = TimerEngine.upcomingBoundaries(config, 5000);
    expect(boundaries.map((b) => (b.atActiveMs, b.phase)).toList(), [
      (20000, TimerPhase.rest),
      (30000, TimerPhase.work),
      (50000, TimerPhase.finished),
    ]);
  });

  test('границы: из отсчёта — старт работы первым', () {
    final config = TimerConfig.fromParams(type: BlockType.amrap, durationSec: 300);
    final boundaries = TimerEngine.upcomingBoundaries(config, -5000);
    expect(boundaries.first.atActiveMs, 0);
    expect(boundaries.last.phase, TimerPhase.finished);
  });

  test('границы EMOM без конца ограничены лимитом', () {
    final config = TimerConfig.fromParams(type: BlockType.emom);
    expect(TimerEngine.upcomingBoundaries(config, 0, limit: 5).length, lessThanOrEqualTo(5));
  });
}
