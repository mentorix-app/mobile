import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/router/detail_navigation.dart';
import 'package:mentorix_app/core/widgets/app_snack_bar.dart';
import 'package:mentorix_app/features/arena/domain/failures/arena_failure.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/arena_day_cubit.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/arena_day_state.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_day_action.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_day_scope.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_day_status.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/program_cubit.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/program_state.dart';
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
///
/// [completing] — отметка дня (S-14): место видно в самой карточке, поэтому без
/// S-18 и перехода в рейтинг — введённый текст не теряется.
DayScreenActions buildDayScreenActions(
  FeatureFlags flags, {
  bool completing = false,
}) => DayScreenActions(
  showArena: flags.arena,
  completionDetailsBuilder: (context, completionId) =>
      CompletionDetailsLoader(completionId: completionId),
  onOpenTimer: flags.timers ? (context, ref) => _openTimer(context, ref, flags) : null,
  onSubmitResult: flags.arena ? (context, ref) => _openArenaResult(context, ref) : null,
  arenaScopeBuilder: (context, ref, child) =>
      ArenaDayScope(leaderboardId: ref.block.leaderboard!.leaderboardId, child: child),
  arenaStatusBuilder: (context, ref) => ArenaDayStatus(
    onOpenLeaderboard: completing
        ? null
        : () => context.openDetail(
            RouteNames.arenaLeaderboardPath(ref.block.leaderboard!.leaderboardId),
          ),
  ),
  arenaActionBuilder: (context, ref) => ArenaDayAction(
    onPressed: (context) =>
        _openArenaResult(context, ref, reveal: !completing),
  ),
);

/// Таймер. У комплекса Арены «Записать результат» на итоге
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

/// S-17 листом. Записанный результат с новым местом — S-18
/// ([reveal]).
///
/// Новая версия программы может пересоздать карточку дня, поэтому после первого
/// листа всё открывается от навигатора, а не от неё.
Future<void> _openArenaResult(
  BuildContext context,
  DayBlockRef ref, {
  ArenaTimerResult? timer,
  bool reveal = true,
}) async {
  final leaderboard = ref.block.leaderboard;
  final scoreType = ScoreType.fromWire(leaderboard?.scoreType);
  if (leaderboard == null || scoreType == null) return;

  final my = switch (context.read<ArenaDayCubit?>()?.state) {
    ArenaDayLoaded(:final leaderboard) => leaderboard.myResult,
    _ => null,
  };
  final program = context.read<ProgramCubit>();
  final navigator = Navigator.of(context);
  final formatLabel = ref.block.type.label(AppLocalizations.of(context));

  var request = ArenaResultRequest(
    leaderboardId: leaderboard.leaderboardId,
    title: leaderboard.title,
    scoreType: scoreType,
    timeCapSec: ref.block.timeCapSec,
    formatLabel: formatLabel,
    programVersionId: ref.programVersionId,
    timerResult: timer,
    currentScore: my?.score,
    currentNote: my?.note ?? '',
    hasResult: my != null,
  );
  var outcome = await showArenaResultSheet(context, request);

  while (outcome is ArenaResultProgramChanged) {
    await program.refresh(silent: true);
    if (!navigator.mounted) return;
    final next = _afterProgramChanged(program.state, ref.dayKey, request, outcome);
    if (next == null) {
      AppSnackBar.showInfo(
        navigator.context,
        AppLocalizations.of(navigator.context).arenaErrorNotFound,
      );
      return;
    }
    request = next;
    outcome = await showArenaResultSheet(navigator.context, request);
  }
  if (!navigator.mounted) return;

  switch (outcome) {
    case ArenaResultSubmitted(:final outcome) when reveal && outcome.shouldReveal:
      await navigator.context.push(
        RouteNames.arenaRevealPath(leaderboard.leaderboardId),
        extra: ArenaRevealArgs(
          leaderboard: outcome.leaderboard,
          previousRank: outcome.previousRank,
        ),
      );
    case ArenaResultDeleted():
      AppSnackBar.showSuccess(
        navigator.context,
        AppLocalizations.of(navigator.context).arenaDeleted,
      );
    case ArenaResultSubmitted() || ArenaResultProgramChanged() || null:
      break;
  }
}

/// Тот же ввод для перечитанной программы: новая версия и кэп, введённое
/// значение на месте. `null` — комплекса в дне больше нет.
ArenaResultRequest? _afterProgramChanged(
  ProgramState state,
  String dayKey,
  ArenaResultRequest request,
  ArenaResultProgramChanged changed,
) {
  if (state is! ProgramLoaded) return null;
  final block = state.data
      .locate(dayKey)
      ?.day
      .leaderboardBlocks
      .where((b) => b.leaderboard!.leaderboardId == request.leaderboardId)
      .firstOrNull;
  final scoreType = ScoreType.fromWire(block?.leaderboard?.scoreType);
  if (block == null || scoreType == null) return null;

  return ArenaResultRequest(
    leaderboardId: request.leaderboardId,
    title: block.leaderboard!.title,
    scoreType: scoreType,
    timeCapSec: block.timeCapSec,
    formatLabel: request.formatLabel,
    programVersionId: state.data.assignment?.programVersionId,
    currentScore: scoreType == request.scoreType ? changed.score : null,
    currentNote: changed.note,
    hasResult: request.hasResult,
    failure: const ArenaProgramChangedFailure(),
  );
}
