import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/config/feature_flags.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/features/arena/arena_entry.dart';
import 'package:mentorix_app/features/calendar/presentation/widgets/completion_details_loader.dart';
import 'package:mentorix_app/features/timer/domain/timer_result.dart';
import 'package:mentorix_app/features/workout/presentation/block_type_label.dart';
import 'package:mentorix_app/features/workout/presentation/day_screen_actions.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Связка экрана дня (S-11, зона program) с таймером (S-13) и вводом результата
/// Арены (S-17). Фичи друг о друге не знают: всё соединяется здесь, в роутере.
///
/// Флаги: `timers` выключен — нет кнопки «Таймер»; `arena` выключен — комплекс
/// рисуется обычным блоком, кнопки «Внести результат» нет.
DayScreenActions buildDayScreenActions(FeatureFlags flags) => DayScreenActions(
  showArena: flags.arena,
  completionDetailsBuilder: (context, completionId) =>
      CompletionDetailsLoader(completionId: completionId),
  onOpenTimer: flags.timers ? (context, ref) => _openTimer(context, ref, flags) : null,
  onSubmitResult: flags.arena ? (context, ref) => _openArenaResult(context, ref) : null,
);

/// Таймер — поверх оболочки. У комплекса Арены «Записать результат» на итоге
/// таймера закрывает таймер и открывает S-17 с подставленным итогом.
Future<void> _openTimer(
  BuildContext context,
  DayBlockRef ref,
  FeatureFlags flags,
) async {
  final result = await context.push<TimerResult>(
    RouteNames.workoutTimerPath(ref.trainerId, ref.dayKey),
    extra: ref,
  );
  if (result == null || !context.mounted) return;
  if (!flags.arena || ref.block.leaderboard == null) return;
  await _openArenaResult(
    context,
    ref,
    timer: ArenaTimerResult(
      timeSec: result.timeSec,
      isCapped: result.isCapped,
      rounds: result.rounds,
    ),
  );
}

/// S-17 листом. Записанный результат с новым местом — S-18 поверх оболочки.
Future<void> _openArenaResult(
  BuildContext context,
  DayBlockRef ref, {
  ArenaTimerResult? timer,
}) async {
  final leaderboard = ref.block.leaderboard;
  final scoreType = ScoreType.fromWire(leaderboard?.scoreType);
  if (leaderboard == null || scoreType == null) return;

  final outcome = await showArenaResultSheet(
    context,
    ArenaResultRequest(
      leaderboardId: leaderboard.leaderboardId,
      title: leaderboard.title,
      scoreType: scoreType,
      timeCapSec: ref.block.timeCapSec,
      formatLabel: ref.block.type.label(AppLocalizations.of(context)),
      programVersionId: ref.programVersionId,
      timerResult: timer,
    ),
  );
  if (!context.mounted) return;
  switch (outcome) {
    case ArenaResultSubmitted(:final outcome) when outcome.shouldReveal:
      await context.push(
        RouteNames.arenaRevealPath(leaderboard.leaderboardId),
        extra: ArenaRevealArgs(
          leaderboard: outcome.leaderboard,
          previousRank: outcome.previousRank,
        ),
      );
    // 409 program_changed: день перечитает программу при следующем открытии;
    // повторный ввод — TODO после BE-1.12 на stage (decisions-integration).
    case ArenaResultSubmitted() ||
        ArenaResultDeleted() ||
        ArenaResultProgramChanged() ||
        null:
      break;
  }
}
