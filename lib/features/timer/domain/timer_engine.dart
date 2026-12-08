import 'package:equatable/equatable.dart';
import 'package:mentorix_app/features/timer/domain/timer_config.dart';
import 'package:mentorix_app/features/timer/domain/timer_mode.dart';

/// Фаза таймера в данный момент.
enum TimerPhase { countdown, work, rest, finished }

/// Что показывает таймер в момент [activeMs]. Чистое значение: считается
/// заново из настроек и времени, поэтому одно и то же и на экране, и в кубите.
class TimerSnapshot extends Equatable {
  const TimerSnapshot({
    required this.phase,
    required this.phaseIndex,
    required this.activeMs,
    required this.displayMs,
    required this.progress,
    this.phaseRemainingMs,
    this.round = 0,
    this.totalRounds,
    this.isCapped = false,
  });

  final TimerPhase phase;

  /// Номер фазы: −1 — отсчёт перед стартом, дальше 0, 1, … Меняется — значит,
  /// сменился интервал (сигнал, объявление VoiceOver).
  final int phaseIndex;

  /// Время работы (без отсчёта и пауз), не меньше нуля.
  final int activeMs;

  /// Что показывать крупными цифрами, в миллисекундах.
  final int displayMs;

  /// Сколько осталось до конца фазы; `null` — фаза без конца (секундомер).
  final int? phaseRemainingMs;

  /// Заполнение кольца, 0…1.
  final double progress;

  /// Текущий раунд (EMOM, интервалы), с единицы; 0 — режим без авто-раундов.
  final int round;
  final int? totalRounds;

  /// Кончился кэп (For Time, секундомер с кэпом).
  final bool isCapped;

  bool get isFinished => phase == TimerPhase.finished;

  @override
  List<Object?> get props => [
    phase,
    phaseIndex,
    activeMs,
    displayMs,
    phaseRemainingMs,
    progress,
    round,
    totalRounds,
    isCapped,
  ];
}

/// Граница фазы впереди: для локальных уведомлений, пока приложение в фоне.
class TimerBoundary extends Equatable {
  const TimerBoundary({required this.atActiveMs, required this.phase, this.round = 0});

  /// В какой момент работы (может быть отрицательным — нет, только ≥ 0).
  final int atActiveMs;

  /// Фаза, которая начнётся на границе; [TimerPhase.finished] — конец.
  final TimerPhase phase;
  final int round;

  @override
  List<Object?> get props => [atActiveMs, phase, round];
}

/// Расчёт таймера. Без состояния и без часов: на вход — настройки, длина
/// отсчёта и время работы (отрицательное — ещё идёт отсчёт перед стартом).
abstract final class TimerEngine {
  static TimerSnapshot snapshot(
    TimerConfig config,
    int activeMs, {
    int countdownMs = 0,
  }) {
    if (activeMs < 0) {
      final remaining = -activeMs;
      return TimerSnapshot(
        phase: TimerPhase.countdown,
        phaseIndex: -1,
        activeMs: 0,
        displayMs: remaining,
        phaseRemainingMs: remaining,
        progress: countdownMs <= 0 ? 0 : (remaining / countdownMs).clamp(0, 1),
        totalRounds: config.rounds,
      );
    }

    final totalSec = config.totalSec;
    final totalMs = totalSec == null ? null : totalSec * 1000;
    if (totalMs != null && activeMs >= totalMs) {
      return _finished(config, totalMs);
    }

    switch (config.mode) {
      case TimerMode.forTime:
      case TimerMode.stopwatch:
        return TimerSnapshot(
          phase: TimerPhase.work,
          phaseIndex: 0,
          activeMs: activeMs,
          displayMs: activeMs,
          phaseRemainingMs: totalMs == null ? null : totalMs - activeMs,
          progress: totalMs == null
              ? (activeMs % 60000) / 60000
              : activeMs / totalMs,
          totalRounds: config.rounds,
        );
      case TimerMode.amrap:
      case TimerMode.rest:
        // totalMs здесь всегда задан: у AMRAP без длительности режим —
        // секундомер, у отдыха длина есть всегда.
        final total = totalMs ?? 1;
        final remaining = total - activeMs;
        return TimerSnapshot(
          phase: config.mode == TimerMode.rest ? TimerPhase.rest : TimerPhase.work,
          phaseIndex: 0,
          activeMs: activeMs,
          displayMs: remaining,
          phaseRemainingMs: remaining,
          progress: remaining / total,
        );
      case TimerMode.emom:
        const interval = TimerConfig.emomIntervalSec * 1000;
        final index = activeMs ~/ interval;
        final remaining = interval - activeMs % interval;
        return TimerSnapshot(
          phase: TimerPhase.work,
          phaseIndex: index,
          activeMs: activeMs,
          displayMs: remaining,
          phaseRemainingMs: remaining,
          progress: remaining / interval,
          round: index + 1,
          totalRounds: config.rounds,
        );
      case TimerMode.intervals:
        final work = (config.workSec ?? 0) * 1000;
        final rest = (config.restSec ?? 0) * 1000;
        final cycle = work + rest;
        final index = activeMs ~/ cycle;
        final position = activeMs % cycle;
        final isWork = position < work;
        final remaining = isWork ? work - position : cycle - position;
        return TimerSnapshot(
          phase: isWork ? TimerPhase.work : TimerPhase.rest,
          phaseIndex: index * 2 + (isWork ? 0 : 1),
          activeMs: activeMs,
          displayMs: remaining,
          phaseRemainingMs: remaining,
          progress: remaining / (isWork ? work : rest),
          round: index + 1,
          totalRounds: config.rounds,
        );
    }
  }

  static TimerSnapshot _finished(TimerConfig config, int totalMs) {
    final capped =
        config.mode == TimerMode.forTime || config.mode == TimerMode.stopwatch;
    return TimerSnapshot(
      phase: TimerPhase.finished,
      phaseIndex: 1 << 20,
      activeMs: totalMs,
      displayMs: config.mode.countsUp ? totalMs : 0,
      phaseRemainingMs: 0,
      progress: capped ? 1 : 0,
      round: config.rounds ?? 0,
      totalRounds: config.rounds,
      isCapped: capped,
    );
  }

  /// Границы фаз после [activeMs], по порядку, не больше [limit]: начало работы
  /// после отсчёта, смены интервалов и конец. У секундомера без кэпа — пусто.
  static List<TimerBoundary> upcomingBoundaries(
    TimerConfig config,
    int activeMs, {
    int limit = 20,
  }) {
    final result = <TimerBoundary>[];
    void add(int at, TimerPhase phase, [int round = 0]) {
      if (at > activeMs && result.length < limit) {
        result.add(TimerBoundary(atActiveMs: at, phase: phase, round: round));
      }
    }

    final totalSec = config.totalSec;
    final totalMs = totalSec == null ? null : totalSec * 1000;
    add(0, config.mode == TimerMode.rest ? TimerPhase.rest : TimerPhase.work, 1);

    switch (config.mode) {
      case TimerMode.emom:
        const interval = TimerConfig.emomIntervalSec * 1000;
        final start = activeMs < 0 ? 1 : activeMs ~/ interval + 1;
        for (var i = start; result.length < limit - 1; i++) {
          final at = i * interval;
          if (totalMs != null && at >= totalMs) break;
          add(at, TimerPhase.work, i + 1);
        }
      case TimerMode.intervals:
        final work = (config.workSec ?? 0) * 1000;
        final rest = (config.restSec ?? 0) * 1000;
        final cycle = work + rest;
        final start = activeMs < 0 ? 0 : activeMs ~/ cycle;
        for (var i = start; result.length < limit - 1; i++) {
          if (rest > 0) {
            final restAt = i * cycle + work;
            if (totalMs != null && restAt >= totalMs) break;
            add(restAt, TimerPhase.rest, i + 1);
          }
          final nextAt = (i + 1) * cycle;
          if (totalMs != null && nextAt >= totalMs) break;
          add(nextAt, TimerPhase.work, i + 2);
        }
      default:
        break;
    }
    if (totalMs != null) add(totalMs, TimerPhase.finished);
    return result;
  }
}
