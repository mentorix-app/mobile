import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/config/feature_flags.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/core/router/workout_routes.dart';
import 'package:mentorix_app/core/widgets/feature_placeholder_screen.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/account_deletion_cubit.dart';
import 'package:mentorix_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:mentorix_app/features/settings/presentation/screens/settings_screen.dart';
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
  required GlobalKey<NavigatorState> rootNavigatorKey,
  required Widget Function({required bool editing}) nameScreen,
  required Widget Function(BuildContext context, String back) telegramScreen,
}) => switch (tab) {
  // S-08 «Сегодня»: заменить FeaturePlaceholderScreen на TodayScreen (ветка
  // today) вместе с её кубитом, как у других вкладок.
  ShellTab.today => [
    GoRoute(
      path: RouteNames.home,
      builder: (context, state) => FeaturePlaceholderScreen(
        title: AppLocalizations.of(context).navToday,
        icon: Icons.home_rounded,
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
    ...workoutRoutes(),
  ],
  // S-15 «Арена» и её дочерние S-16/S-18: заменить заглушку на ArenaScreen
  // (ветка arena), дочерние маршруты — в `routes:` этого GoRoute.
  ShellTab.arena => [
    GoRoute(
      path: RouteNames.arena,
      builder: (context, state) => FeaturePlaceholderScreen(
        title: AppLocalizations.of(context).navArena,
        icon: Icons.emoji_events_rounded,
      ),
    ),
  ],
  // S-19: календарь месяца (ветка today/calendar) встаёт сегментом
  // «Тренировки» внутри ProgressScreen (зона program) — либо ProgressScreen
  // оборачивается здесь экраном с сегментами «Тренировки / Здоровье».
  ShellTab.progress => [
    GoRoute(
      path: RouteNames.progress,
      builder: (context, state) => const ProgressScreen(),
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
      builder: (context, state) => BlocProvider(
        create: (_) => GetIt.I<AccountDeletionCubit>(),
        child: ProfileScreen(showHealth: flags.health),
      ),
      routes: [
        GoRoute(
          path: 'settings',
          builder: (context, state) => const SettingsScreen(),
        ),
        // S-27 «Уведомления»: заменить заглушку на NotificationsScreen (ветка
        // today/reminders).
        GoRoute(
          path: 'notifications',
          builder: (context, state) => FeaturePlaceholderScreen(
            title: AppLocalizations.of(context).profileNotifications,
            icon: Icons.notifications_rounded,
          ),
        ),
        // S-26 «Доступ тренеров к Health» (F4) — заглушка.
        GoRoute(
          path: 'sharing',
          builder: (context, state) => FeaturePlaceholderScreen(
            title: AppLocalizations.of(context).profileHealthSharing,
            icon: Icons.shield_rounded,
          ),
        ),
        // S-28 «Health» (F5) — заглушка.
        GoRoute(
          path: 'health',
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
