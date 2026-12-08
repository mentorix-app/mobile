import 'package:equatable/equatable.dart';
import 'package:mentorix_app/features/timer/domain/timer_config.dart';
import 'package:mentorix_app/features/timer/domain/timer_engine.dart';
import 'package:mentorix_app/features/timer/domain/timer_result.dart';
import 'package:mentorix_app/features/timer/domain/timer_session.dart';

enum TimerStatus {
  /// Ещё не запущен: выбор отсчёта (и длины отдыха).
  setup,
  running,
  paused,
  finished,
}

/// Состояние экрана таймера. Цифры каждую долю секунды здесь не меняются —
/// их считает самотикающий виджет из [session]; кубит выпускает новое
/// состояние только на событиях: старт, пауза, смена фазы, тап, конец.
class TimerState extends Equatable {
  const TimerState({
    required this.config,
    this.status = TimerStatus.setup,
    this.session,
    this.countdownSec = 0,
    this.muted = false,
    this.phase = TimerPhase.countdown,
    this.phaseIndex = -1,
    this.round = 0,
    this.result,
  });

  final TimerConfig config;
  final TimerStatus status;
  final TimerSession? session;

  /// Выбранный отсчёт перед стартом.
  final int countdownSec;
  final bool muted;

  /// Текущая фаза — для объявлений VoiceOver / TalkBack.
  final TimerPhase phase;
  final int phaseIndex;
  final int round;

  /// Итог; есть только в [TimerStatus.finished].
  final TimerResult? result;

  int get tapRounds => session?.tapRounds ?? 0;

  TimerState copyWith({
    TimerConfig? config,
    TimerStatus? status,
    TimerSession? session,
    bool clearSession = false,
    int? countdownSec,
    bool? muted,
    TimerPhase? phase,
    int? phaseIndex,
    int? round,
    TimerResult? result,
    bool clearResult = false,
  }) => TimerState(
    config: config ?? this.config,
    status: status ?? this.status,
    session: clearSession ? null : (session ?? this.session),
    countdownSec: countdownSec ?? this.countdownSec,
    muted: muted ?? this.muted,
    phase: phase ?? this.phase,
    phaseIndex: phaseIndex ?? this.phaseIndex,
    round: round ?? this.round,
    result: clearResult ? null : (result ?? this.result),
  );

  @override
  List<Object?> get props => [
    config,
    status,
    session,
    countdownSec,
    muted,
    phase,
    phaseIndex,
    round,
    result,
  ];
}
