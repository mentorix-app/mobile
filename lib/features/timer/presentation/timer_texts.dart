import 'package:mentorix_app/features/timer/domain/timer_config.dart';
import 'package:mentorix_app/features/timer/domain/timer_effects.dart';
import 'package:mentorix_app/features/timer/domain/timer_engine.dart';
import 'package:mentorix_app/features/timer/domain/timer_mode.dart';
import 'package:mentorix_app/features/timer/presentation/timer_format.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Подписи таймера. Переводит только слой представления.
extension TimerModeText on TimerMode {
  String title(AppLocalizations l10n) => switch (this) {
    TimerMode.forTime => l10n.timerModeForTime,
    TimerMode.amrap => l10n.timerModeAmrap,
    TimerMode.emom => l10n.timerModeEmom,
    TimerMode.intervals => l10n.timerModeIntervals,
    TimerMode.stopwatch => l10n.timerModeStopwatch,
    TimerMode.rest => l10n.timerModeRest,
  };
}

/// Параметры под заголовком: «кэп 12:00», «10:00», «8 раундов · 0:20 / 0:10».
String timerParamsText(AppLocalizations l10n, TimerConfig config) {
  final cap = config.timeCapSec;
  final rounds = config.rounds;
  return [
    if (config.mode == TimerMode.amrap && config.durationSec != null)
      formatTimerSec(config.durationSec!),
    if (rounds != null && config.mode != TimerMode.rest) l10n.timerRoundsParam(rounds),
    if (config.mode == TimerMode.intervals && config.workSec != null)
      l10n.timerIntervalsParam(
        formatTimerSec(config.workSec!),
        formatTimerSec(config.restSec ?? 0),
      ),
    if (cap != null && config.mode.countsUp) l10n.timerCapParam(formatTimerSec(cap)),
  ].join(' · ');
}

/// Подпись над цифрами.
String timerPhaseLabel(AppLocalizations l10n, TimerConfig config, TimerSnapshot snapshot) =>
    switch (snapshot.phase) {
      TimerPhase.countdown => l10n.timerPhaseGetReady,
      TimerPhase.finished =>
        snapshot.isCapped ? l10n.timerPhaseCapped : l10n.timerPhaseDone,
      TimerPhase.rest => l10n.timerPhaseRest,
      TimerPhase.work => switch (config.mode) {
        TimerMode.forTime || TimerMode.stopwatch => l10n.timerPhaseElapsed,
        TimerMode.amrap || TimerMode.rest => l10n.timerPhaseRemaining,
        TimerMode.emom || TimerMode.intervals => l10n.timerPhaseWork,
      },
    };

/// Подпись под цифрами: «4:12 до кэпа», «Раунд 2 из 8»; пусто — ничего.
String timerPhaseDetail(AppLocalizations l10n, TimerConfig config, TimerSnapshot snapshot) {
  if (snapshot.phase == TimerPhase.countdown || snapshot.isFinished) return '';
  final remaining = snapshot.phaseRemainingMs;
  if (config.mode.countsUp) {
    return remaining == null
        ? ''
        : l10n.timerUntilCap(formatTimerMs(remaining, roundUp: true));
  }
  if (snapshot.round == 0) return '';
  final total = snapshot.totalRounds;
  return total == null
      ? l10n.timerRoundOpen(snapshot.round)
      : l10n.timerRoundOf(snapshot.round, total);
}

/// Объявление VoiceOver / TalkBack и текст уведомления о начале фазы.
String timerPhaseAnnouncement(
  AppLocalizations l10n,
  TimerMode mode,
  TimerPhase phase,
  int round,
) => switch (phase) {
  TimerPhase.countdown => l10n.timerPhaseGetReady,
  TimerPhase.finished => l10n.timerNotifEnd,
  TimerPhase.rest => mode == TimerMode.rest ? l10n.timerNotifStart : l10n.timerNotifRest,
  TimerPhase.work => switch (mode) {
    TimerMode.emom when round > 1 => l10n.timerNotifMinute(round),
    TimerMode.intervals when round > 1 => l10n.timerNotifWork(round),
    _ => l10n.timerNotifStart,
  },
};

/// Уведомление для границы фазы, пока приложение в фоне.
TimerAlert timerAlertFor(
  AppLocalizations l10n,
  TimerConfig config,
  TimerBoundary boundary,
  DateTime at,
) => TimerAlert(
  at: at,
  title: timerPhaseAnnouncement(l10n, config.mode, boundary.phase, boundary.round),
  body: config.mode.title(l10n),
);
