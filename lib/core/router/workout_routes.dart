import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/features/timer/presentation/screens/timer_screen.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/program_cubit.dart';
import 'package:mentorix_app/features/workout/presentation/day_screen_actions.dart';
import 'package:mentorix_app/features/workout/presentation/screens/complete_day_screen.dart';
import 'package:mentorix_app/features/workout/presentation/screens/day_screen.dart';
import 'package:mentorix_app/features/workout/presentation/screens/program_screen.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/program_scope.dart';

DayScreenActions _noActions() => const DayScreenActions();
DayScreenActions _noArena() => const DayScreenActions(showArena: false);

/// Маршруты программы выбранного тренера: программа и день (`clientDetailRoutes` и
/// тестовая обвязка — один источник, чтобы тесты не расходились с приложением).
///
/// День, открытый **из программы**, получает её `ProgramCubit` в `extra`: после
/// отметки оба экрана показывают одно и то же. День, открытый из «Сегодня»,
/// календаря, Арены или по ссылке, загружает программу сам ([ProgramScope]).
///
/// [dayActions] вызывается при каждом открытии дня: флаги из `GET /app/config`
/// действуют без перезапуска.
List<RouteBase> workoutRoutes({
  DayScreenActions Function() dayActions = _noActions,
}) => [
  GoRoute(
    path: RouteNames.trainerProgram,
    builder: (context, state) => ProgramScope(
      trainerId: state.pathParameters['trainerId']!,
      child: const ProgramScreen(),
    ),
  ),
  GoRoute(
    path: RouteNames.workoutDay,
    builder: (context, state) {
      final trainerId = state.pathParameters['trainerId']!;
      final screen = DayScreen(
        trainerId: trainerId,
        dayKey: state.pathParameters['dayKey']!,
        actions: dayActions(),
      );

      return switch (state.extra) {
        final ProgramCubit program => BlocProvider.value(
          value: program,
          child: screen,
        ),
        _ => ProgramScope(trainerId: trainerId, child: screen),
      };
    },
  ),
];

/// Отметка дня. `ProgramCubit` дня приходит в `extra` (`DayScreenBody`): после
/// отметки день под этим экраном сразу показывает «Выполнено». `extra` не
/// переживает восстановление экрана системой: без него маршрут ведёт на день.
///
/// [dayActions] — Арена в отметке дня (MOB-1.8).
GoRoute completeDayRoute({
  DayScreenActions Function() dayActions = _noArena,
}) => GoRoute(
  path: RouteNames.completeDay,
  redirect: (context, state) => state.extra is ProgramCubit
      ? null
      : RouteNames.workoutDayPath(
          state.pathParameters['trainerId']!,
          state.pathParameters['dayKey']!,
        ),
  builder: (context, state) => BlocProvider<ProgramCubit>.value(
    value: state.extra! as ProgramCubit,
    child: CompleteDayScreen(
      trainerId: state.pathParameters['trainerId']!,
      dayKey: state.pathParameters['dayKey']!,
      actions: dayActions(),
    ),
  ),
);

/// Таймер блока (S-13). Блок приходит в `extra`
/// ([DayBlockRef]); без него (восстановление экрана системой) — экран дня.
/// «Записать результат» закрывает таймер и отдаёт итог тому, кто его открыл.
GoRoute workoutTimerRoute() => GoRoute(
  path: RouteNames.workoutTimer,
  redirect: (context, state) => state.extra is DayBlockRef
      ? null
      : RouteNames.workoutDayPath(
          state.pathParameters['trainerId']!,
          state.pathParameters['dayKey']!,
        ),
  builder: (context, state) {
    final ref = state.extra! as DayBlockRef;

    return TimerScreen(
      block: ref.block,
      onFinished: ref.block.leaderboard == null
          ? null
          : (result) => context.pop(result),
    );
  },
);
