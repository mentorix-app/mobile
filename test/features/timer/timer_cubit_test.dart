import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/features/timer/domain/timer_config.dart';
import 'package:mentorix_app/features/timer/domain/timer_effects.dart';
import 'package:mentorix_app/features/timer/domain/timer_engine.dart';
import 'package:mentorix_app/features/timer/domain/timer_result.dart';
import 'package:mentorix_app/features/timer/presentation/cubit/timer_cubit.dart';
import 'package:mentorix_app/features/timer/presentation/cubit/timer_state.dart';
import 'package:mentorix_app/features/workout/domain/entities/block_type.dart';

import 'timer_fakes.dart';

void main() {
  late FakeClock clock;
  late FakeTimerStore store;
  late FakeTimerFeedback feedback;
  late FakeScreenAwake awake;
  late FakeTimerNotifications notifications;

  setUp(() {
    clock = FakeClock();
    store = FakeTimerStore();
    feedback = FakeTimerFeedback();
    awake = FakeScreenAwake();
    notifications = FakeTimerNotifications();
  });

  TimerCubit build(TimerConfig config) => TimerCubit(
    config: config,
    store: store,
    feedback: feedback,
    screenAwake: awake,
    notifications: notifications,
    clock: clock,
    // Тики — вручную через tick(): тест управляет временем сам.
    tickInterval: const Duration(days: 1),
  );

  final forTime = TimerConfig.fromParams(
    type: BlockType.forTime,
    blockId: 'fran',
    rounds: 3,
    timeCapSec: 720,
  );

  test('For Time: отсчёт, старт, время от момента старта, «Финиш»', () async {
    final cubit = build(forTime);
    await cubit.init();
    cubit.selectCountdown(5);
    await cubit.start();
    expect(cubit.state.status, TimerStatus.running);
    expect(cubit.state.phase, TimerPhase.countdown);
    expect(awake.enabled, isTrue);
    expect(notifications.permissionRequests, 1);

    clock.advance(const Duration(seconds: 5));
    cubit.tick();
    expect(cubit.state.phase, TimerPhase.work);
    expect(feedback.events, contains('start'));

    // 7:48 работы, даже если тиков всё это время не было (фон).
    clock.advance(const Duration(minutes: 7, seconds: 48));
    cubit.tapRound();
    cubit.tapRound();
    cubit.tapRound(); // дальше заданных трёх раундов не идёт
    await cubit.finish();
    expect(cubit.state.status, TimerStatus.finished);
    expect(cubit.state.result, const TimerResult(timeSec: 468, rounds: 3));
    expect(awake.enabled, isFalse);
    expect(feedback.events.last, 'end');
    await cubit.close();
  });

  test('For Time: кэп истёк сам — CAP', () async {
    final cubit = build(forTime);
    await cubit.init();
    await cubit.start();
    clock.advance(const Duration(minutes: 13));
    cubit.tick();
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.status, TimerStatus.finished);
    expect(cubit.state.result?.isCapped, isTrue);
    expect(cubit.state.result?.timeSec, 720);
    await cubit.close();
  });

  test('пауза не считается во время', () async {
    final cubit = build(forTime);
    await cubit.init();
    await cubit.start();
    clock.advance(const Duration(seconds: 30));
    await cubit.pause();
    expect(awake.enabled, isFalse);
    clock.advance(const Duration(minutes: 5));
    await cubit.resume();
    clock.advance(const Duration(seconds: 10));
    await cubit.finish();
    expect(cubit.state.result?.timeSec, 40);
    await cubit.close();
  });

  test('AMRAP: тап-счётчик и отмена', () async {
    final cubit = build(
      TimerConfig.fromParams(type: BlockType.amrap, blockId: 'a', durationSec: 600),
    );
    await cubit.init();
    await cubit.start();
    cubit
      ..tapRound()
      ..tapRound()
      ..tapRound()
      ..undoRound();
    clock.advance(const Duration(minutes: 10));
    cubit.tick();
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.result, const TimerResult(timeSec: 600, rounds: 2));
    await cubit.close();
  });

  test('сигналы последних трёх секунд и смены интервала — по одному', () async {
    final cubit = build(TimerConfig.fromParams(type: BlockType.emom, rounds: 2));
    await cubit.init();
    await cubit.start();
    feedback.events.clear();
    clock.advance(const Duration(seconds: 57));
    cubit.tick();
    cubit.tick();
    clock.advance(const Duration(seconds: 1));
    cubit.tick();
    clock.advance(const Duration(seconds: 1));
    cubit.tick();
    clock.advance(const Duration(seconds: 1));
    cubit.tick();
    expect(feedback.events, ['tick', 'tick', 'tick', 'phase']);
    expect(cubit.state.round, 2);
    await cubit.close();
  });

  test('переживает убийство: новый кубит продолжает с того же момента', () async {
    final first = build(forTime);
    await first.init();
    await first.start();
    clock.advance(const Duration(minutes: 2));
    // Приложение убито: close не вызывается, сессия уже на диске.

    clock.advance(const Duration(minutes: 1));
    final second = build(forTime);
    await second.init();
    expect(second.state.status, TimerStatus.running);
    expect(second.snapshotNow().activeMs, 180000);
    expect(feedback.events, isNot(contains('phase')));
    await second.finish();
    expect(second.state.result?.timeSec, 180);
    await second.close();
    await first.close();
  });

  test('сохранённый таймер другого блока не восстанавливается', () async {
    final first = build(forTime);
    await first.init();
    await first.start();
    final other = build(
      TimerConfig.fromParams(type: BlockType.forTime, blockId: 'other'),
    );
    await other.init();
    expect(other.state.status, TimerStatus.setup);
    expect(store.session, isNull);
    await other.close();
    await first.close();
  });

  test('фон: уведомления на границы фаз, возврат — снимаются', () async {
    final cubit = build(
      TimerConfig.fromParams(
        type: BlockType.intervals,
        rounds: 2,
        workSec: 20,
        restSec: 10,
      ),
    );
    await cubit.init();
    await cubit.start();
    clock.advance(const Duration(seconds: 5));
    await cubit.enterBackground(
      (boundary, at) => TimerAlert(at: at, title: boundary.phase.name),
    );
    expect(notifications.scheduled.map((a) => a.title), ['rest', 'work', 'finished']);
    expect(
      notifications.scheduled.first.at,
      clock.now().add(const Duration(seconds: 15)),
    );
    await cubit.enterForeground();
    expect(notifications.scheduled, isEmpty);
    await cubit.close();
  });

  test('таймер отдыха: выбор длины запоминается, «ещё раз»', () async {
    store.restSec = 120;
    final cubit = build(TimerConfig.fromParams(type: BlockType.strength));
    await cubit.init();
    expect(cubit.state.config.restSec, 120);
    cubit.adjustRest(15);
    expect(cubit.state.config.restSec, 135);
    expect(store.restSec, 135);
    await cubit.start();
    clock.advance(const Duration(seconds: 135));
    cubit.tick();
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.status, TimerStatus.finished);
    await cubit.restart();
    expect(cubit.state.status, TimerStatus.running);
    await cubit.close();
  });

  test('выход сбрасывает сохранённый таймер', () async {
    final cubit = build(forTime);
    await cubit.init();
    await cubit.start();
    await cubit.discard();
    expect(store.session, isNull);
    await cubit.close();
  });
}
