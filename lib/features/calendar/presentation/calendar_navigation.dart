import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/router/detail_navigation.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/features/calendar/domain/entities/day_completion.dart';

/// Переходы из листа дня и «Сегодня» к программе и дню: экран открывается поверх
/// текущей вкладки, «Назад» возвращает на неё (CLAUDE.md, 6.2).
abstract final class CalendarNavigation {
  /// «Открыть день» (только `is_current_cycle`, MOB-10.4).
  static void openDay(BuildContext context, DayCompletion completion) =>
      context.openDetail(
        RouteNames.workoutDayPath(completion.trainerId, completion.dayKey),
      );

  static void openWorkoutDay(
    BuildContext context, {
    required String trainerId,
    required String dayKey,
  }) => context.openDetail(RouteNames.workoutDayPath(trainerId, dayKey));

  static void openProgram(BuildContext context, String trainerId) =>
      context.openDetail(RouteNames.trainerProgramPath(trainerId));

  /// Ввод кода тренера (нет тренера).
  static void openInvite(BuildContext context) => context.push(RouteNames.invite);
}
