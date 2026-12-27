import 'package:mentorix_app/features/health/presentation/cubit/health_stats_cubit.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_stats_state.dart';
import 'package:mentorix_app/features/health/presentation/screens/health_screen.dart';
import 'package:mentorix_app/features/profile/presentation/widgets/health_sharing_loader.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/config/feature_flags.dart';
import 'package:mentorix_app/core/router/arena_routes.dart';
import 'package:mentorix_app/core/router/day_integration.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/core/router/workout_routes.dart';
import 'package:mentorix_app/features/app_config/presentation/cubit/app_config_cubit.dart';
import 'package:mentorix_app/features/app_config/presentation/cubit/app_config_state.dart';
import 'package:mentorix_app/features/profile/presentation/screens/health_sharing_screen.dart';
import 'package:mentorix_app/features/workout/presentation/screens/stats_screen.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/stats_scope.dart';

/// Экраны клиента **поверх вкладок**, на весь экран, без нижней панели: программа,
/// день, отметка, таймер, рейтинг, раскрытие места, статистика тренера, Health.
///
/// Лежат рядом с оболочкой, а не в ветке вкладки: переход из «Сегодня», Арены или
/// из push — обычный `push`, вкладка под экраном не меняется, и одно «Назад»
/// возвращает туда, откуда пришли (подход Addicted Gym). Открывать —
/// `context.openDetail` / `context.push`, не `context.go`: `go` стирает стек.
List<RouteBase> clientDetailRoutes({
  required bool hasArena,
  required FeatureFlags Function() currentFlags,
}) => [
  // Программа и день (S-10, S-11), отметка дня (S-14), таймер блока (S-13).
  ...workoutRoutes(dayActions: () => buildDayScreenActions(currentFlags())),
  completeDayRoute(
    dayActions: () => buildDayScreenActions(currentFlags(), completing: true),
  ),
  workoutTimerRoute(),
  // Рейтинг (S-16) и раскрытие места (S-18): без флага `arena` их нет.
  if (hasArena) ...[leaderboardRoute(), arenaRevealRoute()],
  // Статистика и ответы тренера (S-20).
  GoRoute(
    path: RouteNames.progressStats,
    builder: (context, state) {
      final trainerId = state.pathParameters['trainerId']!;

      return StatsScope(
        trainerId: trainerId,
        child: StatsScreen(trainerId: trainerId),
      );
    },
  ),
  // S-26 «Доступ тренеров к Health» (F4).
  GoRoute(
    path: RouteNames.profileSharing,
    redirect: (context, state) => currentFlags().health ? null : RouteNames.profile,
    builder: (context, state) => HealthSharingLoader(
      child: BlocListener<AppConfigCubit, AppConfigState>(
        listenWhen: (_, _) => !currentFlags().health,
        listener: (context, _) => context.go(RouteNames.profile),
        child: const HealthSharingScreen(),
      ),
    ),
  ),
  // S-28 «Health» (F5).
  GoRoute(
    path: RouteNames.profileHealth,
    redirect: (context, state) => currentFlags().health ? null : RouteNames.profile,
    builder: (context, state) => BlocProvider(
      create: (_) =>
          GetIt.I<HealthStatsCubit>(param1: HealthPeriod.month)..load(),
      child: BlocListener<AppConfigCubit, AppConfigState>(
        listenWhen: (_, _) => !currentFlags().health,
        listener: (context, _) => context.go(RouteNames.profile),
        child: const HealthSharingLoader(child: HealthScreen()),
      ),
    ),
  ),
];
