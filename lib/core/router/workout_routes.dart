import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/program_cubit.dart';
import 'package:mentorix_app/features/workout/presentation/screens/complete_day_screen.dart';
import 'package:mentorix_app/features/workout/presentation/screens/day_screen.dart';
import 'package:mentorix_app/features/workout/presentation/screens/program_screen.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/program_scope.dart';

/// Маршруты программы выбранного тренера: программа и день. Лежат в ветке
/// «Тренировки» оболочки (и в тестовой обвязке) — один источник, чтобы тесты не
/// расходились с приложением.
///
/// Один `ProgramCubit` на программу, день и отметку: его создаёт [ProgramScope] у
/// `ShellRoute`. Программа и день — внутри вкладки, панель видна. Отметка —
/// [completeDayRoute], поверх оболочки.
List<RouteBase> workoutRoutes() => [
  ShellRoute(
    builder: (context, state, child) => ProgramScope(
      trainerId: state.pathParameters['trainerId']!,
      child: child,
    ),
    routes: [
      GoRoute(
        path: RouteNames.trainerProgram,
        builder: (context, state) => const ProgramScreen(),
      ),
      GoRoute(
        path: RouteNames.workoutDay,
        builder: (context, state) => DayScreen(
          trainerId: state.pathParameters['trainerId']!,
          dayKey: state.pathParameters['dayKey']!,
        ),
      ),
    ],
  ),
];

/// Отметка дня: открывается **поверх оболочки** (без нижней панели: там
/// клавиатура). Для этого маршрут стоит на верхнем уровне роутера, рядом с
/// `StatefulShellRoute`, а не в ветке вкладки: страница ложится на корневой
/// навигатор. Вне `ProgramScope` её дерево не видит `ProgramCubit` дня, поэтому
/// кубит приходит в `extra` (`DayScreenBody`). `extra` не переживает
/// восстановление экрана системой: без него маршрут ведёт на экран дня. После
/// отметки страница закрывается, и под ней снова день внутри вкладки.
GoRoute completeDayRoute() => GoRoute(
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
    ),
  ),
);
