import 'package:equatable/equatable.dart';
import 'package:mentorix_app/features/timer/domain/timer_config.dart';

/// Запущенный таймер — то, что сохраняется на диске и переживает уход в фон
/// и убийство приложения. Время не накапливается тиками, а каждый раз
/// считается от [startedAt] по часам.
class TimerSession extends Equatable {
  const TimerSession({
    required this.config,
    required this.startedAt,
    this.countdownSec = 0,
    this.pausedAt,
    this.pausedTotalMs = 0,
    this.tapRounds = 0,
    this.finishedActiveMs,
  });

  final TimerConfig config;

  /// Момент нажатия «Старт» (до отсчёта).
  final DateTime startedAt;
  final int countdownSec;

  /// Пауза с этого момента; `null` — таймер идёт.
  final DateTime? pausedAt;

  /// Сумма прошлых пауз.
  final int pausedTotalMs;

  /// Счётчик раундов по тапу (For Time, AMRAP).
  final int tapRounds;

  /// Время работы на «Финише»; `null` — ещё не закончен.
  final int? finishedActiveMs;

  bool get isPaused => pausedAt != null;
  bool get isFinished => finishedActiveMs != null;

  /// Время работы на момент [now]: отрицательное — идёт отсчёт перед стартом.
  /// Часы, переведённые назад, не дают времени уйти раньше старта.
  int activeMs(DateTime now) {
    final finished = finishedActiveMs;
    if (finished != null) return finished;
    final end = pausedAt ?? now;
    final raw = end.difference(startedAt).inMilliseconds;
    return (raw < 0 ? 0 : raw) - pausedTotalMs - countdownSec * 1000;
  }

  TimerSession pause(DateTime now) =>
      isPaused || isFinished ? this : _copy(pausedAt: now);

  TimerSession resume(DateTime now) {
    final paused = pausedAt;
    if (paused == null || isFinished) return this;
    final pausedMs = now.difference(paused).inMilliseconds;
    return _copy(
      clearPausedAt: true,
      pausedTotalMs: pausedTotalMs + (pausedMs < 0 ? 0 : pausedMs),
    );
  }

  TimerSession withTapRounds(int value) => _copy(tapRounds: value < 0 ? 0 : value);

  TimerSession finish(int activeMs) =>
      _copy(finishedActiveMs: activeMs < 0 ? 0 : activeMs, clearPausedAt: true);

  TimerSession _copy({
    DateTime? pausedAt,
    bool clearPausedAt = false,
    int? pausedTotalMs,
    int? tapRounds,
    int? finishedActiveMs,
  }) => TimerSession(
    config: config,
    startedAt: startedAt,
    countdownSec: countdownSec,
    pausedAt: clearPausedAt ? null : (pausedAt ?? this.pausedAt),
    pausedTotalMs: pausedTotalMs ?? this.pausedTotalMs,
    tapRounds: tapRounds ?? this.tapRounds,
    finishedActiveMs: finishedActiveMs ?? this.finishedActiveMs,
  );

  Map<String, Object?> toJson() => {
    'config': config.toJson(),
    'started_at': startedAt.millisecondsSinceEpoch,
    'countdown_sec': countdownSec,
    'paused_at': pausedAt?.millisecondsSinceEpoch,
    'paused_total_ms': pausedTotalMs,
    'tap_rounds': tapRounds,
    'finished_active_ms': finishedActiveMs,
  };

  /// `null` — запись повреждена; такой таймер просто не восстанавливается.
  static TimerSession? fromJson(Map<String, Object?> json) {
    final rawConfig = json['config'];
    final started = json['started_at'];
    if (rawConfig is! Map<String, Object?> || started is! int) return null;
    final config = TimerConfig.fromJson(rawConfig);
    if (config == null) return null;
    final paused = json['paused_at'];
    int readInt(String key) => json[key] is int ? json[key] as int : 0;
    return TimerSession(
      config: config,
      startedAt: DateTime.fromMillisecondsSinceEpoch(started),
      countdownSec: readInt('countdown_sec'),
      pausedAt: paused is int ? DateTime.fromMillisecondsSinceEpoch(paused) : null,
      pausedTotalMs: readInt('paused_total_ms'),
      tapRounds: readInt('tap_rounds'),
      finishedActiveMs: json['finished_active_ms'] is int
          ? json['finished_active_ms'] as int
          : null,
    );
  }

  @override
  List<Object?> get props => [
    config,
    startedAt,
    countdownSec,
    pausedAt,
    pausedTotalMs,
    tapRounds,
    finishedActiveMs,
  ];
}
