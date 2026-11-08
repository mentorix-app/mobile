import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/router/onboarding_flow.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/core/router/workout_routes.dart';
import 'package:mentorix_app/features/auth/domain/entities/app_mode.dart';
import 'package:mentorix_app/features/auth/domain/entities/user_profile.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/account_deletion_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/invite_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/login_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/name_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_state.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/telegram_link_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/screens/invite_screen.dart';
import 'package:mentorix_app/features/auth/presentation/screens/login_screen.dart';
import 'package:mentorix_app/features/auth/presentation/screens/name_screen.dart';
import 'package:mentorix_app/features/auth/presentation/screens/splash_screen.dart';
import 'package:mentorix_app/features/auth/presentation/screens/telegram_code_screen.dart';
import 'package:mentorix_app/features/auth/presentation/screens/telegram_offer_screen.dart';
import 'package:mentorix_app/features/auth/presentation/session_refresh_listenable.dart';
import 'package:mentorix_app/features/home/presentation/screens/home_screen.dart';
import 'package:mentorix_app/features/mode/presentation/cubit/dashboard_link_cubit.dart';
import 'package:mentorix_app/features/mode/presentation/screens/admin_web_only_screen.dart';
import 'package:mentorix_app/features/mode/presentation/screens/trainer_web_only_screen.dart';
import 'package:mentorix_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:mentorix_app/features/shell/presentation/screens/main_shell.dart';
import 'package:mentorix_app/features/settings/presentation/screens/settings_screen.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/trainers_cubit.dart';
import 'package:mentorix_app/features/workout/presentation/screens/progress_screen.dart';
import 'package:mentorix_app/features/workout/presentation/screens/stats_screen.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/stats_scope.dart';

/// Роутер зависит от сессии: куда можно попасть, решает [SessionCubit],
/// а порядок экранов после входа — [OnboardingFlow].
GoRouter createAppRouter({
  required SessionCubit session,
  required OnboardingFlow flow,
}) {
  String? redirect(BuildContext context, GoRouterState state) {
    final location = state.matchedLocation;

    return switch (session.state) {
      SessionUnknown() =>
        location == RouteNames.splash ? null : RouteNames.splash,
      SessionUnauthenticated() =>
        location == RouteNames.login ? null : RouteNames.login,
      SessionAuthenticated(:final profile, :final hasTrainer) =>
        _authenticatedRedirect(location, profile, hasTrainer, flow),
    };
  }

  final rootNavigatorKey = GlobalKey<NavigatorState>();

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: RouteNames.home,
    refreshListenable: SessionRefreshListenable(session),
    redirect: redirect,
    routes: [
      GoRoute(
        path: RouteNames.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: RouteNames.login,
        builder: (context, state) => BlocProvider(
          create: (_) => GetIt.I<LoginCubit>(),
          child: const LoginScreen(),
        ),
      ),
      // Один TelegramLinkCubit на предложение и ввод кода.
      ShellRoute(
        builder: (context, state, child) => BlocProvider(
          create: (_) => GetIt.I<TelegramLinkCubit>(),
          child: child,
        ),
        routes: [
          GoRoute(
            path: RouteNames.telegramOffer,
            builder: (context, state) => const TelegramOfferScreen(),
          ),
          GoRoute(
            path: RouteNames.telegramCode,
            builder: (context, state) => const TelegramCodeScreen(),
          ),
        ],
      ),
      // «Как вас зовут?» после входа с пустым именем (все роли).
      GoRoute(
        path: RouteNames.onboardingName,
        builder: (context, state) => _nameScreen(editing: false),
      ),
      GoRoute(
        path: RouteNames.invite,
        builder: (context, state) => BlocProvider(
          create: (_) => GetIt.I<InviteCubit>(),
          child: const InviteScreen(),
        ),
      ),
      // Оболочка клиента: три вкладки, у каждой свой стек и прокрутка.
      StatefulShellRoute.indexedStack(
        // Список тренеров общий для вкладок «Тренировки» и «Прогресс».
        builder: (context, state, navigationShell) => BlocProvider(
          create: (_) => GetIt.I<TrainersCubit>()..load(),
          child: MainShell(navigationShell: navigationShell),
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.home,
                builder: (context, state) => const HomeScreen(),
              ),
              ...workoutRoutes(),
            ],
          ),
          StatefulShellBranch(
            routes: [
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
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.profile,
                builder: (context, state) => BlocProvider(
                  create: (_) => GetIt.I<AccountDeletionCubit>(),
                  child: const ProfileScreen(),
                ),
                routes: [
                  GoRoute(
                    path: 'settings',
                    builder: (context, state) => const SettingsScreen(),
                  ),
                  // Привязка Telegram: клавиатура, поэтому поверх оболочки, без
                  // панели. Свой TelegramLinkCubit и тот же экран ввода кода;
                  // после успеха — назад в профиль (профиль к тому времени уже
                  // обновлён через /auth/me).
                  // Изменение имени: тоже поле ввода, поэтому поверх оболочки.
                  GoRoute(
                    path: 'name',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => _nameScreen(editing: true),
                  ),
                  GoRoute(
                    path: 'telegram',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) =>
                        _telegramLinkScreen(context, RouteNames.profile),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: RouteNames.trainerWebOnly,
        builder: (context, state) => BlocProvider(
          create: (_) => GetIt.I<DashboardLinkCubit>(),
          child: const TrainerWebOnlyScreen(),
        ),
      ),
      GoRoute(
        path: RouteNames.adminWebOnly,
        builder: (context, state) => const AdminWebOnlyScreen(),
      ),
      // Отметка дня поверх оболочки, без панели.
      completeDayRoute(),
      // Профиль и настройки тренера и администратора — вне оболочки, без панели.
      GoRoute(
        path: RouteNames.accountProfile,
        builder: (context, state) => BlocProvider(
          create: (_) => GetIt.I<AccountDeletionCubit>(),
          child: const ProfileScreen(account: true),
        ),
      ),
      GoRoute(
        path: RouteNames.accountSettings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: RouteNames.accountName,
        builder: (context, state) => _nameScreen(editing: true),
      ),
      GoRoute(
        path: RouteNames.accountTelegram,
        builder: (context, state) =>
            _telegramLinkScreen(context, RouteNames.accountProfile),
      ),
    ],
  );
}

/// «Как вас зовут?» со своим `NameCubit`: [editing] — изменение из профиля.
Widget _nameScreen({required bool editing}) => BlocProvider(
  create: (_) => GetIt.I<NameCubit>(),
  child: NameScreen(editing: editing),
);

/// Ввод кода привязки Telegram из профиля со своим кубитом. [profileLocation] —
/// куда вернуться, если под экраном нет страницы (открыт по ссылке).
Widget _telegramLinkScreen(BuildContext context, String profileLocation) {
  final router = GoRouter.of(context);

  return BlocProvider(
    create: (_) => GetIt.I<TelegramLinkCubit>(),
    child: TelegramCodeScreen(
      onLinked: () =>
          router.canPop() ? router.pop() : router.go(profileLocation),
    ),
  );
}

String? _authenticatedRedirect(
  String location,
  UserProfile profile,
  bool hasTrainer,
  OnboardingFlow flow,
) {
  final next = flow.nextRoute(profile, hasTrainer: hasTrainer);

  // Вход и заставка: сразу на следующий шаг.
  if (location == RouteNames.splash || location == RouteNames.login) {
    return next;
  }

  // Имя уже есть: экран «Как вас зовут?» больше не нужен.
  if (location == RouteNames.onboardingName &&
      profile.name.trim().isNotEmpty) {
    return next;
  }

  // Режим задан ролями из /auth/me. Тренер и администратор видят только свой
  // экран и профиль (выход, удаление); онбординг и главный экран — не для них.
  if (profile.mode != AppMode.client) {
    return location == next || RouteNames.isAccountLocation(location)
        ? null
        : next;
  }

  // Клиенту экраны тренера и администратора недоступны.
  if (location == RouteNames.trainerWebOnly ||
      location == RouteNames.adminWebOnly ||
      RouteNames.isAccountLocation(location)) {
    return next;
  }
  // Главный экран и экраны тренировок недоступны, пока не пройден порядок
  // «Telegram → приглашение».
  if ((location == RouteNames.home || RouteNames.isWorkoutLocation(location)) &&
      next != RouteNames.home) {
    return next;
  }
  return null;
}
