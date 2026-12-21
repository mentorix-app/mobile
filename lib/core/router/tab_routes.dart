import 'package:mentorix_app/features/settings/presentation/settings_route_builder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/config/feature_flags.dart';
import 'package:mentorix_app/core/router/arena_routes.dart';
import 'package:mentorix_app/core/router/day_integration.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/core/router/workout_routes.dart';
import 'package:mentorix_app/core/widgets/feature_placeholder_screen.dart';
import 'package:mentorix_app/features/calendar/presentation/screens/progress_calendar_screen.dart';
import 'package:mentorix_app/features/today/presentation/today_route_builders.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/account_deletion_cubit.dart';
import 'package:mentorix_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:mentorix_app/features/app_config/presentation/cubit/app_config_cubit.dart';
import 'package:mentorix_app/features/app_config/presentation/cubit/app_config_state.dart';
import 'package:mentorix_app/features/profile/presentation/cubit/avatar_cubit.dart';
import 'package:mentorix_app/features/profile/presentation/cubit/health_sharing_cubit.dart';
import 'package:mentorix_app/features/profile/presentation/screens/health_sharing_screen.dart';
import 'package:mentorix_app/features/shell/presentation/shell_tab.dart';
import 'package:mentorix_app/features/trainers/presentation/cubit/trainer_summaries_cubit.dart';
import 'package:mentorix_app/features/trainers/presentation/screens/trainers_screen.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/trainers_cubit.dart';
import 'package:mentorix_app/features/workout/presentation/screens/progress_screen.dart';
import 'package:mentorix_app/features/workout/presentation/screens/stats_screen.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/stats_scope.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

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
  // S-08 «Сегодня»: «Арена с прошлого раза» ведёт в рейтинг другой вкладки.
  ShellTab.today => [
    GoRoute(
      path: RouteNames.home,
      builder: (context, state) => TodayRouteBuilders.today(
        onOpenArena: flags.arena
            ? (change) => context.go(
                RouteNames.arenaLeaderboardPath(change.leaderboardId),
              )
            : null,
      ),
    ),
  ],
  ShellTab.trainers => [
    GoRoute(
      path: RouteNames.trainers,
      builder: (context, state) => BlocProvider(
        create: (context) => GetIt.I<TrainerSummariesCubit>()
          ..loadFrom(context.read<TrainersCubit>().state),
        child: const TrainersScreen(),
      ),
    ),
    // Программа и день (S-10, S-11) — зона program, `workout_routes.dart`.
    ...workoutRoutes(dayActions: () => buildDayScreenActions(currentFlags())),
  ],
  // S-15 «Арена» и рейтинг S-16 внутри вкладки; S-18 — поверх оболочки
  // (`arenaRevealRoute` в роутере).
  ShellTab.arena => [arenaTabRoute()],
  // S-19: календарь месяца и переход к статистике тренеров (S-20). Без флага
  // «Сегодня» (нет данных отметок) — прежний выбор тренера.
  ShellTab.progress => [
    GoRoute(
      path: RouteNames.progress,
      builder: (context, state) => flags.today
          ? TodayRouteBuilders.calendar(child: const ProgressCalendarScreen())
          : const ProgressScreen(),
    ),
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
  ],
  ShellTab.profile => [
    GoRoute(
      path: RouteNames.profile,
      builder: (context, state) {
        context.watch<AppConfigCubit?>();
        return MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => GetIt.I<AccountDeletionCubit>()),
            BlocProvider(create: (_) => GetIt.I<AvatarCubit>()),
          ],
          child: ProfileScreen(showHealth: currentFlags().health),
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
        // S-26 «Доступ тренеров к Health» (F4).
        GoRoute(
          path: 'sharing',
          redirect: (context, state) => currentFlags().health ? null : RouteNames.profile,
          builder: (context, state) => BlocProvider(
            create: (_) => GetIt.I<HealthSharingCubit>()..load(),
            child: BlocListener<AppConfigCubit, AppConfigState>(
              listenWhen: (_, _) => !currentFlags().health,
              listener: (context, _) => context.go(RouteNames.profile),
              child: const HealthSharingScreen(),
            ),
          ),
        ),
        // S-28 «Health» (F5) — заглушка.
        GoRoute(
          path: 'health',
          redirect: (context, state) => currentFlags().health ? null : RouteNames.profile,
          builder: (context, state) => FeaturePlaceholderScreen(
            title: AppLocalizations.of(context).profileHealthApple,
            icon: Icons.favorite_rounded,
          ),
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
