import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/features/calendar/domain/entities/day_completion.dart';

/// Переходы из листа дня и «Сегодня» в другие вкладки — `context.go`
/// (CLAUDE.md, 6.2). Пути — из `RouteNames`; при переносе маршрутов (ветка
/// shell) правится только этот файл.
abstract final class CalendarNavigation {
  /// «Открыть день» (только `is_current_cycle`, MOB-10.4).
  static void openDay(BuildContext context, DayCompletion completion) =>
      context.go(
        RouteNames.workoutDayPath(completion.trainerId, completion.dayKey),
      );

  static void openWorkoutDay(
    BuildContext context, {
    required String trainerId,
    required String dayKey,
  }) => context.go(RouteNames.workoutDayPath(trainerId, dayKey));

  static void openProgram(BuildContext context, String trainerId) =>
      context.go(RouteNames.trainerProgramPath(trainerId));

  /// Ввод кода тренера (нет тренера).
  static void openInvite(BuildContext context) => context.push(RouteNames.invite);
}
