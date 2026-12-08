import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/features/timer/domain/clock.dart';
import 'package:mentorix_app/features/timer/domain/timer_config.dart';
import 'package:mentorix_app/features/timer/domain/timer_effects.dart';
import 'package:mentorix_app/features/timer/domain/timer_engine.dart';
import 'package:mentorix_app/features/timer/domain/timer_mode.dart';
import 'package:mentorix_app/features/timer/domain/timer_result.dart';
import 'package:mentorix_app/features/timer/domain/timer_session.dart';
import 'package:mentorix_app/features/timer/domain/timer_store.dart';
import 'package:mentorix_app/features/timer/presentation/cubit/timer_state.dart';

/// Таймер блока (F2, S-13).
///
/// Время не копится тиками: на каждом тике оно считается заново от момента
/// старта по [Clock] ([TimerSession.activeMs]), поэтому переживает фон, а
/// сессия на диске — убийство приложения. Тик кубита нужен только для событий
/// (сигналы, смена фазы, авто-конец); цифры рисует самотикающий виджет.
class TimerCubit extends Cubit<TimerState> {
  TimerCubit({
    required TimerConfig config,
    required TimerStore store,
    required TimerFeedback feedback,
    required ScreenAwake screenAwake,
    required TimerNotifications notifications,
    Clock clock = const SystemClock(),
    Duration tickInterval = const Duration(milliseconds: 100),
  }) : _store = store,
       _feedback = feedback,
       _screenAwake = screenAwake,
       _notifications = notifications,
       _clock = clock,
       _tickInterval = tickInterval,
       super(TimerState(config: config));

  /// Сохранённый таймер старше этого не восстанавливается.
  static const staleAfter = Duration(hours: 12);

  final TimerStore _store;
  final TimerFeedback _feedback;
  final ScreenAwake _screenAwake;
  final TimerNotifications _notifications;
  final Clock _clock;
  final Duration _tickInterval;

  Timer? _ticker;
  String? _lastTickKey;

  Clock get clock => _clock;

  /// Предпочтения атлета и, если есть, запущенный таймер этого же блока.
  Future<void> init() async {
    var config = state.config;
    final savedRest = _store.restSec;
    if (config.mode == TimerMode.rest && savedRest != null) {
      config = config.withRest(savedRest);
    }
    final savedCountdown = _store.countdownSec;
    var next = state.copyWith(
      config: config,
      muted: _store.muted,
      countdownSec: TimerConfig.countdownOptions.contains(savedCountdown)
          ? savedCountdown
          : null,
    );

    final saved = _store.loadSession();
    if (saved != null) {
      final now = _clock.now();
      final sameBlock =
          saved.config.blockId == config.blockId &&
          saved.config.mode == config.mode;
      final fresh = now.difference(saved.startedAt) < staleAfter;
      if (sameBlock && fresh) {
        next = next.copyWith(
          config: saved.config,
          session: saved,
          countdownSec: saved.countdownSec,
          status: saved.isFinished
              ? TimerStatus.finished
              : saved.isPaused
              ? TimerStatus.paused
              : TimerStatus.running,
        );
      } else {
        await _store.clearSession();
      }
    }
    if (isClosed) return;
    emit(next);

    final session = next.session;
    if (session == null) return;
    // Восстановление: фаза — без сигналов, они уже прозвучали до убийства.
    final snapshot = _snapshot(session);
    _lastTickKey = _tickKey(snapshot);
    if (session.isFinished) {
      emit(state.copyWith(result: _result(session, snapshot)));
      return;
    }
    emit(state.copyWith(
      phase: snapshot.phase,
      phaseIndex: snapshot.phaseIndex,
      round: snapshot.round,
    ));
    if (!session.isPaused) {
      await _screenAwake.enable();
      _startTicker();
      tick();
    }
  }

  void selectCountdown(int seconds) {
    if (state.status != TimerStatus.setup) return;
    emit(state.copyWith(countdownSec: seconds));
    unawaited(_store.setCountdownSec(seconds));
  }

  /// Длина таймера отдыха (готовая или своя).
  void selectRest(int seconds) {
    if (state.config.mode != TimerMode.rest) return;
    if (state.status == TimerStatus.running || state.status == TimerStatus.paused) {
      return;
    }
    final config = state.config.withRest(seconds);
    emit(state.copyWith(
      config: config,
      status: TimerStatus.setup,
      clearSession: true,
      clearResult: true,
    ));
    unawaited(_store.setRestSec(config.restSec ?? TimerConfig.defaultRestSec));
  }

  void adjustRest(int deltaSeconds) =>
      selectRest((state.config.restSec ?? TimerConfig.defaultRestSec) + deltaSeconds);

  void toggleMute() {
    final muted = !state.muted;
    emit(state.copyWith(muted: muted));
    unawaited(_store.setMuted(muted));
  }

  Future<void> start() async {
    if (state.status == TimerStatus.running || state.status == TimerStatus.paused) {
      return;
    }
    final session = TimerSession(
      config: state.config,
      startedAt: _clock.now(),
      countdownSec: state.countdownSec,
      // For Time: счётчик — текущий раунд, с первого; AMRAP — закрытые раунды.
      tapRounds: state.config.mode == TimerMode.forTime ? 1 : 0,
    );
    final snapshot = _snapshot(session);
    _lastTickKey = null;
    emit(state.copyWith(
      session: session,
      status: TimerStatus.running,
      phase: snapshot.phase,
      phaseIndex: snapshot.phaseIndex,
      round: snapshot.round,
      clearResult: true,
    ));
    await _store.saveSession(session);
    unawaited(_notifications.requestPermission());
    await _screenAwake.enable();
    if (isClosed) return;
    _startTicker();
    tick();
  }

  Future<void> pause() async {
    final session = state.session;
    if (session == null || state.status != TimerStatus.running) return;
    _stopTicker();
    final paused = session.pause(_clock.now());
    emit(state.copyWith(session: paused, status: TimerStatus.paused));
    await _store.saveSession(paused);
    await _screenAwake.disable();
  }

  Future<void> resume() async {
    final session = state.session;
    if (session == null || state.status != TimerStatus.paused) return;
    final resumed = session.resume(_clock.now());
    emit(state.copyWith(session: resumed, status: TimerStatus.running));
    await _store.saveSession(resumed);
    await _screenAwake.enable();
    if (isClosed) return;
    _startTicker();
    tick();
  }

  /// Тап по счётчику раундов: For Time — следующий раунд (не дальше заданных),
  /// AMRAP — ещё один закрытый раунд.
  void tapRound() {
    final session = state.session;
    if (session == null || !state.config.mode.hasTapCounter) return;
    if (state.status != TimerStatus.running) return;
    final limit = state.config.mode == TimerMode.forTime ? state.config.rounds : null;
    if (limit != null && session.tapRounds >= limit) return;
    _updateTapRounds(session, session.tapRounds + 1);
  }

  /// Долгое нажатие: отменить ошибочный тап.
  void undoRound() {
    final session = state.session;
    if (session == null || !state.config.mode.hasTapCounter) return;
    if (state.status != TimerStatus.running && state.status != TimerStatus.paused) {
      return;
    }
    final min = state.config.mode == TimerMode.forTime ? 1 : 0;
    if (session.tapRounds <= min) return;
    _updateTapRounds(session, session.tapRounds - 1);
  }

  void _updateTapRounds(TimerSession session, int value) {
    final updated = session.withTapRounds(value);
    emit(state.copyWith(session: updated));
    unawaited(_store.saveSession(updated));
  }

  /// «Финиш»: время останавливается на текущем моменте.
  Future<void> finish() async {
    final session = state.session;
    if (session == null) return;
    if (state.status != TimerStatus.running && state.status != TimerStatus.paused) {
      return;
    }
    final snapshot = _snapshot(session);
    await _complete(session, snapshot);
  }

  /// Таймер отдыха после конца — ещё раз той же длины.
  Future<void> restart() async {
    if (state.status != TimerStatus.finished) return;
    await _store.clearSession();
    if (isClosed) return;
    emit(state.copyWith(status: TimerStatus.setup, clearSession: true, clearResult: true));
    await start();
  }

  /// Выход с экрана: таймер сбрасывается, сохранённая сессия удаляется.
  Future<void> discard() async {
    _stopTicker();
    await _store.clearSession();
    await _notifications.cancelAll();
    await _screenAwake.disable();
  }

  /// Расчёт на сейчас — для самотикающего виджета.
  TimerSnapshot snapshotNow() {
    final session = state.session;
    // До старта — как будет в первый момент работы: полное время блока.
    if (session == null) return TimerEngine.snapshot(state.config, 0);
    return _snapshot(session);
  }

  /// Один тик: сигналы последних трёх секунд, смена фазы, авто-конец.
  void tick() {
    final session = state.session;
    if (isClosed || session == null || state.status != TimerStatus.running) return;
    final snapshot = _snapshot(session);

    if (snapshot.isFinished) {
      unawaited(_complete(session, snapshot));
      return;
    }

    if (snapshot.phaseIndex != state.phaseIndex) {
      final wasCountdown = state.phaseIndex < 0;
      unawaited(
        wasCountdown
            ? _feedback.start(sound: !state.muted)
            : _feedback.phaseChange(sound: !state.muted),
      );
      emit(state.copyWith(
        phase: snapshot.phase,
        phaseIndex: snapshot.phaseIndex,
        round: snapshot.round,
      ));
    }

    final remaining = snapshot.phaseRemainingMs;
    if (remaining != null) {
      final secondsLeft = (remaining / 1000).ceil();
      if (secondsLeft >= 1 && secondsLeft <= 3) {
        final key = _tickKey(snapshot);
        if (key != _lastTickKey) {
          _lastTickKey = key;
          unawaited(_feedback.tick(sound: !state.muted));
        }
      }
    }
  }

  /// Приложение уходит в фон: уведомления на ближайшие границы фаз. Тексты
  /// даёт экран (у кубита нет локализации).
  Future<void> enterBackground(TimerAlert Function(TimerBoundary, DateTime) alertFor) async {
    final session = state.session;
    if (session == null || state.status != TimerStatus.running) return;
    final now = _clock.now();
    final active = session.activeMs(now);
    final boundaries = TimerEngine.upcomingBoundaries(session.config, active);
    final alerts = [
      for (final boundary in boundaries)
        alertFor(
          boundary,
          now.add(Duration(milliseconds: boundary.atActiveMs - active)),
        ),
    ];
    await _notifications.schedule(alerts);
  }

  /// Вернулись из фона: уведомления больше не нужны, время досчитывается.
  Future<void> enterForeground() async {
    await _notifications.cancelAll();
    if (isClosed) return;
    tick();
  }

  Future<void> _complete(TimerSession session, TimerSnapshot snapshot) async {
    _stopTicker();
    final finished = session.finish(snapshot.activeMs);
    final finalSnapshot = _snapshot(finished);
    final result = _result(finished, finalSnapshot);
    emit(state.copyWith(
      session: finished,
      status: TimerStatus.finished,
      phase: TimerPhase.finished,
      phaseIndex: finalSnapshot.phaseIndex,
      result: result,
    ));
    unawaited(_feedback.end(sound: !state.muted));
    await _store.saveSession(finished);
    await _notifications.cancelAll();
    await _screenAwake.disable();
  }

  TimerResult _result(TimerSession session, TimerSnapshot snapshot) {
    final config = session.config;
    final timeSec = snapshot.activeMs ~/ 1000;
    final cap = config.timeCapSec;
    final capped =
        config.mode.countsUp && cap != null && snapshot.activeMs >= cap * 1000;
    return TimerResult(
      timeSec: capped ? cap : timeSec,
      isCapped: capped,
      rounds: switch (config.mode) {
        TimerMode.forTime || TimerMode.amrap => session.tapRounds,
        TimerMode.emom || TimerMode.intervals =>
          snapshot.isFinished ? config.rounds : snapshot.round,
        TimerMode.stopwatch || TimerMode.rest => null,
      },
    );
  }

  TimerSnapshot _snapshot(TimerSession session) => TimerEngine.snapshot(
    session.config,
    session.activeMs(_clock.now()),
    countdownMs: session.countdownSec * 1000,
  );

  String _tickKey(TimerSnapshot snapshot) {
    final remaining = snapshot.phaseRemainingMs;
    final seconds = remaining == null ? -1 : (remaining / 1000).ceil();
    return '${snapshot.phaseIndex}:$seconds';
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(_tickInterval, (_) => tick());
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  @override
  Future<void> close() async {
    _stopTicker();
    await _screenAwake.disable();
    await _notifications.cancelAll();
    return super.close();
  }
}
