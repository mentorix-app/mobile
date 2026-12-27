import 'package:mentorix_app/core/activity/client_activity_cubit.dart';
import 'package:mentorix_app/core/router/detail_navigation.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_cubit.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_stats_cubit.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_stats_state.dart';
import 'package:mentorix_app/features/settings/presentation/settings_route_builder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/config/feature_flags.dart';
import 'package:mentorix_app/core/router/arena_routes.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/features/calendar/presentation/screens/progress_calendar_screen.dart';
import 'package:mentorix_app/features/today/presentation/today_route_builders.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/account_deletion_cubit.dart';
import 'package:mentorix_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:mentorix_app/features/app_config/presentation/cubit/app_config_cubit.dart';
import 'package:mentorix_app/features/profile/presentation/cubit/avatar_cubit.dart';
import 'package:mentorix_app/features/shell/presentation/shell_tab.dart';
import 'package:mentorix_app/features/trainers/presentation/cubit/trainer_summaries_cubit.dart';
import 'package:mentorix_app/features/trainers/presentation/screens/trainers_screen.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/trainers_cubit.dart';
import 'package:mentorix_app/features/workout/presentation/screens/progress_screen.dart';

/// Маршруты вкладок оболочки — **единственное место**, где экраны других зон
/// подключаются к вкладкам. Заглушки «Сегодня», «Арена», S-26/S-27/S-28
/// заменяются здесь же, в билдере маршрута; роутер и панель менять не нужно.
///
/// [rootNavigatorKey] — для экранов поверх оболочки (клавиатура, без панели).
List<RouteBase> shellTabRoutes(
  ShellTab tab, {
  required FeatureFlags flags,
  required FeatureFlags Function() currentFlags,
  required GlobalKey<NavigatorState> rootNavigatorKey,
  required Widget Function({required bool editing}) nameScreen,
  required Widget Function(BuildContext context, String back) telegramScreen,
}) => switch (tab) {
  // S-08 «Сегодня»: «Арена с прошлого раза» ведёт в рейтинг.
  ShellTab.today => [
    GoRoute(
      path: RouteNames.home,
      builder: (context, state) {
        context.watch<AppConfigCubit?>();
        return TodayRouteBuilders.today(
          showHealth: currentFlags().health,
          onOpenArena: flags.arena
              ? (change) => context.openDetail(
                  RouteNames.arenaLeaderboardPath(change.leaderboardId),
                )
              : null,
        );
      },
    ),
  ],
  ShellTab.trainers => [
    GoRoute(
      path: RouteNames.trainers,
      builder: (context, state) => BlocProvider(
        create: (context) => GetIt.I<TrainerSummariesCubit>()
          ..loadFrom(context.read<TrainersCubit>().state),
        child: BlocListener<ClientActivityCubit, int>(
          listener: (context, _) => context
              .read<TrainerSummariesCubit>()
              .loadFrom(context.read<TrainersCubit>().state),
          child: const TrainersScreen(),
        ),
      ),
    ),
  ],
  // S-15 «Арена». Рейтинг S-16 — поверх вкладок (`arena_routes.dart`).
  ShellTab.arena => [arenaTabRoute()],
  // S-19: календарь месяца и переход к статистике тренеров (S-20). Без флага
  // «Сегодня» (нет данных отметок) — прежний выбор тренера.
  ShellTab.progress => [
    GoRoute(
      path: RouteNames.progress,
      builder: (context, state) {
        if (!flags.today) return const ProgressScreen();
        context.watch<AppConfigCubit?>();
        final showHealth = currentFlags().health;
        final tab = state.uri.queryParameters[RouteNames.progressTabParam];
        return TodayRouteBuilders.calendar(
          child: BlocProvider(
            create: (_) =>
                GetIt.I<HealthStatsCubit>(param1: HealthPeriod.week)..load(),
            child: ProgressCalendarScreen(
              showHealth: showHealth,
              health: showHealth && tab == RouteNames.progressHealthTab,
            ),
          ),
        );
      },
    ),
  ],
  ShellTab.profile => [
    GoRoute(
      path: RouteNames.profile,
      builder: (context, state) {
        context.watch<AppConfigCubit?>();
        final showHealth = currentFlags().health;
        return MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => GetIt.I<AccountDeletionCubit>()),
            BlocProvider(create: (_) => GetIt.I<AvatarCubit>()),
          ],
          child: ProfileScreen(
            showHealth: showHealth,
            healthConnected:
                showHealth &&
                context.select((HealthCubit c) => c.state.connected),
          ),
        );
      },
      routes: [
        GoRoute(
          path: 'settings',
          builder: (context, state) => buildSettingsScreen(),
        ),
        // S-27 «Уведомления»: напоминания и категории (пока на устройстве).
        GoRoute(
          path: 'notifications',
          builder: (context, state) => TodayRouteBuilders.notifications(context),
        ),
        // Изменение имени и привязка Telegram: поле ввода, поэтому поверх
        // оболочки, без панели. После привязки — назад в профиль (он к тому
        // времени уже обновлён через /auth/me).
        GoRoute(
          path: 'name',
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => nameScreen(editing: true),
        ),
        GoRoute(
          path: 'telegram',
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) =>
              telegramScreen(context, RouteNames.profile),
        ),
      ],
    ),
  ],
};
