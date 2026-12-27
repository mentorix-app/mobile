import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/activity/client_activity_cubit.dart';
import 'package:mentorix_app/core/activity/client_activity_on_resume.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/core/router/workout_routes.dart';
import 'package:mentorix_app/core/theme/app_theme.dart';
import 'package:mentorix_app/features/workout/domain/usecases/complete_workout_day.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/analytics_cubit.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/completion_cubit.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/program_cubit.dart';
import 'package:mentorix_app/features/workout/presentation/screens/stats_screen.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/stats_scope.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

import 'stats_fakes.dart';
import 'workout_fakes.dart';

/// Роутер, `ProgramCubit` и реальные экраны программы и дня под тем же
/// `ShellRoute`, что и в приложении. Фейковый репозиторий подставляется в GetIt
/// на время теста.
class WorkoutAppHarness {
  WorkoutAppHarness(this.repository, {FakeStatsRepository? stats})
    : stats = stats ?? FakeStatsRepository() {
    GetIt.I.registerFactoryParam<ProgramCubit, String, void>(
      (trainerId, _) => ProgramCubit(trainerId, repository),
    );
    GetIt.I.registerFactoryParam<AnalyticsCubit, String, void>(
      (trainerId, _) => AnalyticsCubit(trainerId, this.stats),
    );
    GetIt.I.registerFactoryParam<CompletionCubit, ProgramCubit, String>(
      (program, dayKey) => CompletionCubit(
        program: program,
        dayKey: dayKey,
        completeDay: CompleteWorkoutDay(repository),
      ),
    );
  }

  final FakeWorkoutRepository repository;

  /// Статистика (`GET …/analytics`) — свой фейк, по умолчанию пустая.
  final FakeStatsRepository stats;

  late GoRouter router;

  /// Очистка GetIt: вызывать в `tearDown`.
  Future<void> dispose() => GetIt.I.reset();

  /// Запускает приложение. [initialPath] по умолчанию — программа [trainerId];
  /// [fromHome] — сначала «главный экран», потом `push`, как по нажатию на
  /// карточку тренера (так под экраном есть куда возвращаться).
  Future<AppLocalizations> pump(
    WidgetTester tester, {
    String trainerId = 'aziz',
    String? initialPath,
    bool fromHome = false,
    Locale locale = const Locale('en'),
    ThemeData? theme,
    Size size = const Size(402, 874),
    double textScale = 1,
    bool settle = true,
    TargetPlatform platform = TargetPlatform.android,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final path = initialPath ?? RouteNames.trainerProgramPath(trainerId);

    router = GoRouter(
      initialLocation: fromHome ? RouteNames.home : path,
      routes: [
        // Как оболочка клиента: внешний `Scaffold` показывает уведомления экранов,
        // у которых нет своего `ScaffoldMessenger`. Отметка дня — рядом, на
        // корневом навигаторе, вне этого `Scaffold`, как в приложении.
        ShellRoute(
          builder: (_, _, child) => BlocProvider(
            create: (_) => ClientActivityCubit(
              sources: [repository.changes],
              dropCaches: () {},
            ),
            child: ClientActivityOnResume(child: Scaffold(body: child)),
          ),
          routes: [
            GoRoute(
              path: RouteNames.home,
              builder: (_, _) => const Scaffold(body: Text('home-screen')),
            ),
            // Корень вкладки «Тренировки»: сюда «назад» ведёт по умолчанию
            // (`AppBackButton`), когда под экраном ничего нет.
            GoRoute(
              path: RouteNames.trainers,
              builder: (_, _) => const Scaffold(body: Text('home-screen')),
            ),
            ...workoutRoutes(),
            GoRoute(
              path: RouteNames.progressStats,
              builder: (_, state) {
                final trainerId = state.pathParameters['trainerId']!;

                return StatsScope(
                  trainerId: trainerId,
                  child: StatsScreen(trainerId: trainerId),
                );
              },
            ),
          ],
        ),
        completeDayRoute(),
      ],
    );

    await tester.pumpWidget(
      MaterialApp.router(
        theme: (theme ?? AppTheme.light).copyWith(platform: platform),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        ),
      ),
    );
    if (fromHome) {
      await tester.pumpAndSettle();
      router.push(path);
    }
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      // Навигация начинается на следующем кадре, переход — ещё на одном.
      await tester.pump();
      if (fromHome) await tester.pump(const Duration(milliseconds: 100));
    }
    return lookupAppLocalizations(locale);
  }
}
