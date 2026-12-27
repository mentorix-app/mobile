import 'package:mentorix_app/core/router/client_scope.dart';
import 'package:mentorix_app/core/router/client_detail_routes.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_cubit.dart';
import 'package:mentorix_app/features/health/presentation/screens/health_onboarding_screen.dart';
import 'package:mentorix_app/features/settings/presentation/settings_route_builder.dart';
import 'package:mentorix_app/features/shell/presentation/widgets/shell_branch_container.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/config/feature_flags.dart';
import 'package:mentorix_app/core/router/onboarding_flow.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/core/router/tab_routes.dart';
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
import 'package:mentorix_app/features/mode/presentation/cubit/dashboard_link_cubit.dart';
import 'package:mentorix_app/features/mode/presentation/screens/admin_web_only_screen.dart';
import 'package:mentorix_app/features/mode/presentation/screens/trainer_web_only_screen.dart';
import 'package:mentorix_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:mentorix_app/features/shell/presentation/screens/main_shell.dart';
import 'package:mentorix_app/features/shell/presentation/shell_tab.dart';

/// Роутер зависит от сессии: куда можно попасть, решает [SessionCubit],
/// а порядок экранов после входа — [OnboardingFlow].
///
/// [flags] решают, какие вкладки есть в оболочке (C-11).
GoRouter createAppRouter({
  required SessionCubit session,
  required OnboardingFlow flow,
  FeatureFlags flags = FeatureFlags.fromEnvironment,
  FeatureFlags Function()? currentFlags,
}) {
  final tabs = ShellTab.enabled(flags);
  final liveFlags = currentFlags ?? () => flags;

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
      // S-06: Health, можно пропустить.
      GoRoute(
        path: RouteNames.onboardingHealth,
        builder: (context, state) => BlocProvider(
          create: (_) => GetIt.I<HealthCubit>(),
          child: HealthOnboardingScreen(
            onDone: () async {
              if (session.state case SessionAuthenticated(:final profile)) {
                await flow.completeHealth(profile.userId);
              }
              if (context.mounted) context.go(RouteNames.home);
            },
          ),
        ),
      ),
      // «Сегодня» выключена флагом: корень `/` ведёт на «Тренировки».
      if (!tabs.contains(ShellTab.today))
        GoRoute(
          path: RouteNames.home,
          redirect: (context, state) => RouteNames.trainers,
        ),
      // Все экраны клиента под общими данными (`ClientScope`): вкладки и то, что
      // открывается поверх них.
      ShellRoute(
        builder: (context, state, child) => ClientScope(
          hasArena: tabs.contains(ShellTab.arena),
          healthEnabled: () => liveFlags().health,
          child: child,
        ),
        routes: [
          // Оболочка с панелью (S-07): вкладки по флагам, у каждой свой стек и
          // прокрутка. Экраны вкладок — в `tab_routes.dart`.
          StatefulShellRoute(
            navigatorContainerBuilder: (context, shell, children) =>
                ShellBranchContainer(
                  currentIndex: shell.currentIndex,
                  children: children,
                ),
            builder: (context, state, navigationShell) =>
                MainShell(navigationShell: navigationShell, tabs: tabs),
            branches: [
              for (final tab in tabs)
                StatefulShellBranch(
                  routes: shellTabRoutes(
                    tab,
                    flags: flags,
                    currentFlags: liveFlags,
                    rootNavigatorKey: rootNavigatorKey,
                    nameScreen: _nameScreen,
                    telegramScreen: _telegramLinkScreen,
                  ),
                ),
            ],
          ),
          // Поверх вкладок, без панели: открываются `push` откуда угодно, одно
          // «Назад» возвращает на тот же экран.
          ...clientDetailRoutes(
            hasArena: tabs.contains(ShellTab.arena),
            currentFlags: liveFlags,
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
        builder: (context, state) => buildSettingsScreen(),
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
