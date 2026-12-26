import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_score.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_timer_result.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard.dart';
import 'package:mentorix_app/features/arena/domain/entities/score_type.dart';
import 'package:mentorix_app/features/arena/domain/entities/submit_result_outcome.dart';
import 'package:mentorix_app/features/arena/domain/failures/arena_failure.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/leaderboard_result_cubit.dart';
import 'package:mentorix_app/features/arena/presentation/screens/arena_result_sheet.dart';

export 'package:mentorix_app/features/arena/domain/entities/arena_timer_result.dart';
export 'package:mentorix_app/features/arena/domain/entities/score_type.dart';

/// Публичная точка входа Арены для дня программы (S-11 → S-17) и таймера.
///
/// День знает про блок `leaderboard: {leaderboard_id, title, score_type}`
/// (BE-0.2), кэп блока и версию программы — этого хватает, чтобы открыть ввод.
class ArenaResultRequest {
  const ArenaResultRequest({
    required this.leaderboardId,
    required this.title,
    required this.scoreType,
    this.timeCapSec,
    this.formatLabel,
    this.programVersionId,
    this.timerResult,
    this.currentScore,
    this.currentNote = '',
    this.hasResult = false,
    this.failure,
  });

  final String leaderboardId;

  /// Название комплекса («Fran»).
  final String title;
  final ScoreType scoreType;

  /// Кэп блока: есть — для `time` доступен «Не уложился в кэп».
  final int? timeCapSec;

  /// Формат блока для подзаголовка («For Time»); подпись даёт день.
  final String? formatLabel;

  /// Версия программы, которую показывал день (`program_changed`, BE-1.12).
  final String? programVersionId;

  /// Итог таймера — предзаполнение (время, CAP, раунды).
  final ArenaTimerResult? timerResult;

  /// Предзаполнение: свой внесённый результат или введённое до `program_changed`.
  final ArenaScore? currentScore;
  final String currentNote;

  /// Результат уже есть на сервере: доступно удаление.
  final bool hasResult;

  /// Почему лист открыт снова (`program_changed`): текст показан сразу.
  final ArenaFailure? failure;
}

/// Чем закончился лист ввода.
sealed class ArenaResultSheetOutcome {
  const ArenaResultSheetOutcome();
}

/// Результат записан. Если [SubmitResultOutcome.shouldReveal] — открыть S-18
/// (`/arena/:id/reveal`, [ArenaRevealArgs]); из S-14 — место показывается в
/// самом дне (MOB-1.8).
final class ArenaResultSubmitted extends ArenaResultSheetOutcome {
  const ArenaResultSubmitted(this.outcome);

  final SubmitResultOutcome outcome;
}

/// Результат удалён: рейтинг снова закрыт.
final class ArenaResultDeleted extends ArenaResultSheetOutcome {
  const ArenaResultDeleted();
}

/// 409 `program_changed`: день перечитывает программу и открывает лист снова
/// с этим значением (`currentScore`/`currentNote`).
final class ArenaResultProgramChanged extends ArenaResultSheetOutcome {
  const ArenaResultProgramChanged({required this.score, required this.note});

  final ArenaScore score;
  final String note;
}

/// Параметры S-18 для `extra` маршрута `/arena/:leaderboardId/reveal`
/// (`redirect` маршрута проверяет тип: `extra` не сериализуется).
class ArenaRevealArgs {
  const ArenaRevealArgs({required this.leaderboard, this.previousRank});

  final Leaderboard leaderboard;
  final int? previousRank;
}

/// Открывает S-17 листом поверх текущего экрана. `null` — закрыли без действия.
Future<ArenaResultSheetOutcome?> showArenaResultSheet(
  BuildContext context,
  ArenaResultRequest request,
) => showModalBottomSheet<ArenaResultSheetOutcome>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => BlocProvider(
    create: (_) => GetIt.I<LeaderboardResultCubit>(),
    child: ArenaResultSheet(request: request),
  ),
);
