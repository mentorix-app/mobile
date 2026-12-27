import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/activity/client_activity_cubit.dart';
import 'package:mentorix_app/features/arena/domain/repositories/arena_repository.dart';
import 'package:mentorix_app/core/config/feature_flags.dart';
import 'package:mentorix_app/core/router/arena_routes.dart';
import 'package:mentorix_app/core/router/day_integration.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/core/router/workout_routes.dart';
import 'package:mentorix_app/core/theme/app_theme.dart';
import 'package:mentorix_app/features/arena/arena_feature.dart';
import 'package:mentorix_app/features/arena/data/datasources/arena_data_source.dart';
import 'package:mentorix_app/features/arena/data/datasources/fake_arena_data_source.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_score.dart';
import 'package:mentorix_app/features/arena/domain/entities/score_type.dart';
import 'package:mentorix_app/features/arena/domain/entities/submit_result_outcome.dart';
import 'package:mentorix_app/features/arena/domain/failures/arena_failure.dart';
import 'package:mentorix_app/features/arena/presentation/screens/arena_result_sheet.dart';
import 'package:mentorix_app/features/workout/domain/entities/block_leaderboard.dart';
import 'package:mentorix_app/features/workout/domain/entities/block_type.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_block.dart';
import 'package:mentorix_app/features/workout/domain/usecases/complete_workout_day.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/completion_cubit.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/program_cubit.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/workout_builders.dart';
import '../../helpers/workout_fakes.dart';

/// Первые [conflicts] отправок — 409 `program_changed`.
class _Source extends FakeArenaDataSource {
  _Source() : super(latency: Duration.zero);

  int conflicts = 0;
  final submitted = <ArenaScore>[];

  @override
  Future<SubmitResultOutcome> submitResult({
    required String leaderboardId,
    required ScoreType scoreType,
    required ArenaScore score,
    required String note,
    String? programVersionId,
  }) async {
    submitted.add(score);
    if (conflicts-- > 0) throw const ArenaProgramChangedFailure();
    return super.submitResult(
      leaderboardId: leaderboardId,
      scoreType: scoreType,
      score: score,
      note: note,
      programVersionId: programVersionId,
    );
  }
}

/// День с комплексом Арены: статус, ввод и правка результата вместе с роутером.
void main() {
  late FakeWorkoutRepository workout;
  late _Source source;
  final l10n = lookupAppLocalizations(const Locale('ru'));

  ProgramBlock arenaBlock(String id, String scoreType, {String blockId = 'b'}) =>
      ProgramBlock(
        id: blockId,
        type: BlockType.amrap,
        exercises: [exercise('Pull-up')],
        leaderboard: BlockLeaderboard(
          leaderboardId: id,
          title: 'Комплекс',
          scoreType: scoreType,
        ),
      );

  void program(ProgramBlock block) => workout.programResult = trainerProgram([
    week(1, [
      trainingDay(1, key: 'day', blocks: [block]),
    ]),
  ]);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    workout = FakeWorkoutRepository();
    source = _Source();
    GetIt.I.registerSingleton<SharedPreferences>(
      await SharedPreferences.getInstance(),
    );
    registerArenaFeature(GetIt.I, useFake: true);
    GetIt.I
      ..unregister<ArenaDataSource>()
      ..registerSingleton<ArenaDataSource>(source)
      ..registerFactoryParam<ProgramCubit, String, void>(
        (trainerId, _) => ProgramCubit(trainerId, workout),
      )
      ..registerFactoryParam<CompletionCubit, ProgramCubit, String>(
        (program, dayKey) =>
            CompletionCubit(
              program: program,
              dayKey: dayKey,
              completeDay: CompleteWorkoutDay(workout),
            ),
      );
  });
  tearDown(() => GetIt.I.reset());

  Future<GoRouter> pump(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(402, 1400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const flags = FeatureFlags();
    final router = GoRouter(
      initialLocation: RouteNames.workoutDayPath('aziz', 'day'),
      routes: [
        ShellRoute(
          builder: (_, _, child) => BlocProvider(
            create: (_) => ClientActivityCubit(
              sources: [workout.changes, GetIt.I<ArenaRepository>().changes],
              dropCaches: () {},
            ),
            child: Scaffold(body: child),
          ),
          routes: [
            ...workoutRoutes(dayActions: () => buildDayScreenActions(flags)),
            GoRoute(
              path: RouteNames.arenaLeaderboard,
              builder: (_, state) =>
                  Text('board ${state.pathParameters['leaderboardId']}'),
            ),
          ],
        ),
        completeDayRoute(
          dayActions: () => buildDayScreenActions(flags, completing: true),
        ),
        arenaRevealRoute(),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.light,
        locale: const Locale('ru'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets('нет результата: сколько закрыли и «Внести результат»', (tester) async {
    program(arenaBlock('lb-fran', 'time'));
    await pump(tester);
    expect(find.text(l10n.dayArenaSubmittedCount(9, 12)), findsOneWidget);
    expect(find.text(l10n.dayArenaSubmitAction), findsOneWidget);

    await tester.tap(find.text(l10n.dayArenaSubmitAction));
    await tester.pumpAndSettle();
    expect(find.text(l10n.arenaDeleteAction), findsNothing);
  });

  testWidgets('результат есть: место ведёт в рейтинг, удаление закрывает его', (tester) async {
    program(arenaBlock('lb-cindy', 'rounds_reps'));
    await pump(tester);
    expect(find.text('18+7'), findsOneWidget);
    expect(find.text(l10n.dayArenaMyPlace(2, 8)), findsOneWidget);

    await tester.tap(find.text(l10n.dayArenaEditAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.arenaDeleteAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.arenaDeleteAction).last);
    await tester.pumpAndSettle();
    expect(find.text(l10n.arenaDeleted), findsOneWidget);
    expect(find.text(l10n.dayArenaSubmitAction), findsOneWidget);
    expect(find.text('18+7'), findsNothing);
  });

  testWidgets('тап по месту — рейтинг', (tester) async {
    program(arenaBlock('lb-cindy', 'rounds_reps'));
    await pump(tester);
    await tester.tap(find.text(l10n.dayArenaMyPlace(2, 8)));
    await tester.pumpAndSettle();
    expect(find.text('board lb-cindy'), findsOneWidget);
  });

  testWidgets('409 program_changed: программа перечитана, значение на месте', (tester) async {
    program(arenaBlock('lb-cindy', 'rounds_reps'));
    await pump(tester);
    source.conflicts = 1;
    final loads = workout.programCalls;
    // В новой версии у блока другой id: карточка дня пересоздаётся.
    program(arenaBlock('lb-cindy', 'rounds_reps', blockId: 'b2'));

    await tester.tap(find.text(l10n.dayArenaEditAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.arenaSubmitAction));
    await tester.pumpAndSettle();
    expect(workout.programCalls, loads + 1);
    expect(find.text(l10n.arenaErrorProgramChanged), findsOneWidget);

    await tester.tap(find.text(l10n.arenaSubmitAction));
    await tester.pumpAndSettle();
    expect(find.byType(ArenaResultSheet), findsNothing);
    expect(source.submitted, hasLength(2));
    expect(source.submitted.last, const ArenaScore(rounds: 18, reps: 7));
  });

  testWidgets('409 program_changed: комплекса в дне больше нет', (tester) async {
    program(arenaBlock('lb-cindy', 'rounds_reps'));
    await pump(tester);
    source.conflicts = 1;
    program(block(BlockType.single));
    await tester.tap(find.text(l10n.dayArenaEditAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.arenaSubmitAction));
    await tester.pumpAndSettle();
    expect(find.byType(ArenaResultSheet), findsNothing);
    expect(find.text(l10n.arenaErrorNotFound), findsOneWidget);
  });

  testWidgets('S-14: статус в отметке дня, без перехода в рейтинг', (tester) async {
    program(arenaBlock('lb-cindy', 'rounds_reps'));
    final router = await pump(tester);
    await tester.tap(find.text(l10n.dayCompleteAction));
    await tester.pumpAndSettle();
    expect(router.state.matchedLocation, RouteNames.completeDayPath('aziz', 'day'));
    expect(find.text('18+7'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Сделал');
    await tester.tap(find.text(l10n.dayArenaMyPlace(2, 8)));
    await tester.pumpAndSettle();
    expect(find.text('Сделал'), findsOneWidget);
  });
}
