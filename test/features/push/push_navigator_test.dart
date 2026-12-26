import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/network/session_expired_notifier.dart';
import 'package:mentorix_app/core/router/onboarding_flow.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/features/auth/domain/entities/user_profile.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_state.dart';
import 'package:mentorix_app/features/auth/presentation/session_refresh_listenable.dart';
import 'package:mentorix_app/features/push/presentation/push_navigator.dart';
import 'package:mentorix_app/features/workout/presentation/program_refresh_request.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/auth_fakes.dart';
import '../../helpers/push_fakes.dart';

void main() {
  const id = '0b8f7a52-3c1d-4e6f-9a70-1b2c3d4e5f60';

  late FakeAuthRepository repository;
  late SessionCubit session;
  late FakePushMessaging messaging;
  late GoRouter router;
  late PushNavigator navigator;
  late List<String> opened;
  Object? programExtra;

  /// Роутер с теми же правилами заставки и входа, что в приложении.
  Future<void> pump(WidgetTester tester, {bool arena = true}) async {
    SharedPreferences.setMockInitialValues({});
    final flow = OnboardingFlow(await SharedPreferences.getInstance());
    repository = FakeAuthRepository()
      ..hasSession = true
      ..trainers = [testTrainer];
    session = SessionCubit(repository, SessionExpiredNotifier());
    messaging = FakePushMessaging();
    opened = [];
    programExtra = null;
    Widget page(String name) => Scaffold(body: Text(name));
    router = GoRouter(
      refreshListenable: SessionRefreshListenable(session),
      redirect: (context, state) => switch (session.state) {
        SessionUnknown() => RouteNames.splash,
        SessionUnauthenticated() => RouteNames.login,
        SessionAuthenticated() =>
          state.matchedLocation == RouteNames.splash ||
                  state.matchedLocation == RouteNames.login
              ? RouteNames.home
              : null,
      },
      routes: [
        GoRoute(path: RouteNames.splash, builder: (_, _) => page('splash')),
        GoRoute(path: RouteNames.login, builder: (_, _) => page('login')),
        GoRoute(path: RouteNames.home, builder: (_, _) => page('home')),
        if (arena)
          GoRoute(
            path: RouteNames.arenaLeaderboard,
            builder: (_, state) =>
                page('arena ${state.pathParameters['leaderboardId']}'),
          ),
        GoRoute(
          path: RouteNames.trainerProgram,
          builder: (_, state) {
            programExtra = state.extra;
            return page('program ${state.pathParameters['trainerId']}');
          },
        ),
      ],
    );
    navigator = PushNavigator(
      session: session,
      flow: flow,
      messaging: messaging,
      router: () => router,
      openCompletion: (context, completionId) {
        opened.add('$completionId over ${router.state.matchedLocation}');
      },
    )..start();
    addTearDown(navigator.dispose);
    addTearDown(session.close);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
  }

  testWidgets('закрытое приложение: программа — после восстановления сессии', (tester) async {
    await pump(tester);
    messaging.tap('/trainers/$id');
    await tester.pumpAndSettle();
    expect(find.text('splash'), findsOneWidget);

    await session.start();
    await tester.pumpAndSettle();
    expect(find.text('program $id'), findsOneWidget);
    expect(programExtra, isA<ProgramRefreshRequest>());
  });

  testWidgets('закрытое приложение: лист отметки — уже не над заставкой', (tester) async {
    await pump(tester);
    messaging.tap('/completions/$id');
    await session.start();
    await tester.pumpAndSettle();
    expect(opened, ['$id over ${RouteNames.home}']);
  });

  testWidgets('открытое приложение: лист поверх текущего экрана', (tester) async {
    await pump(tester);
    await session.start();
    await tester.pumpAndSettle();
    router.go('/trainers/$id');
    await tester.pumpAndSettle();

    messaging.tap('/completions/$id');
    await tester.pumpAndSettle();
    expect(opened, ['$id over /trainers/$id']);
    expect(find.text('program $id'), findsOneWidget);
  });

  testWidgets('Арена: рейтинг; выключена — остаёмся на месте', (tester) async {
    await pump(tester);
    await session.start();
    messaging.tap('/arena/$id');
    await tester.pumpAndSettle();
    expect(find.text('arena $id'), findsOneWidget);

    await pump(tester, arena: false);
    await session.start();
    await tester.pumpAndSettle();
    messaging.tap('/arena/$id');
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('чужой маршрут, тренер, онбординг и выход — ничего не открывают', (tester) async {
    await pump(tester);
    messaging.tap('/trainers/$id');
    repository.hasSession = false;
    await session.start();
    await tester.pumpAndSettle();
    expect(find.text('login'), findsOneWidget);

    // Цель прошлой сессии после входа не всплывает.
    repository.hasSession = true;
    await session.start();
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);

    messaging.tap('/profile/settings');
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);

    repository.profile = const UserProfile(
      userId: 'user-1',
      email: 'user@example.com',
      name: 'Coach',
      telegramLinked: true,
      roles: ['trainer'],
    );
    await session.authenticate();
    messaging.tap('/trainers/$id');
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);

    repository.profile = unlinkedProfile;
    await session.authenticate();
    messaging.tap('/completions/$id');
    await tester.pumpAndSettle();
    expect(opened, isEmpty);
  });
}
