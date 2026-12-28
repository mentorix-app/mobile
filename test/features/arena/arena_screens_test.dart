import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/core/theme/app_theme.dart';
import 'package:mentorix_app/features/arena/arena_entry.dart';
import 'package:mentorix_app/features/arena/data/datasources/fake_arena_data_source.dart';
import 'package:mentorix_app/features/arena/data/repositories/arena_repository_impl.dart';
import 'package:mentorix_app/features/arena/data/storage/arena_seen_storage.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_notify_offer.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_score.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/arena_list_cubit.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/leaderboard_cubit.dart';
import 'package:mentorix_app/features/arena/presentation/screens/arena_screen.dart';
import 'package:mentorix_app/features/arena/presentation/screens/leaderboard_screen.dart';
import 'package:mentorix_app/features/arena/presentation/screens/rank_reveal_screen.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/leaderboard_locked_view.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late ArenaRepositoryImpl repository;
  late ArenaSeenStorage seen;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    seen = ArenaSeenStorage(await SharedPreferences.getInstance());
    repository = ArenaRepositoryImpl(FakeArenaDataSource(latency: Duration.zero));
  });

  Future<void> pump(WidgetTester tester, Widget child) async {
    tester.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        locale: const Locale('ru'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('S-15: карточки табло и ссылка в день у закрытой', (tester) async {
    String? openedDay;
    await pump(
      tester,
      BlocProvider(
        create: (_) => ArenaListCubit(repository, seen)..load(),
        child: ArenaScreen(
          onOpenLeaderboard: (_) {},
          onOpenDay: (day) => openedDay = day.dayKey,
        ),
      ),
    );
    expect(find.text('Гребля 2 км'), findsOneWidget);
    expect(find.text('#5 из 9'), findsOneWidget);
    expect(find.text('Fran'), findsOneWidget);
    await tester.tap(find.text('Открыть Неделю 2 · День 3 →'));
    expect(openedDay, 'p-strength-w2-d3');
  });

  testWidgets('S-16: закрытый рейтинг ведёт в день', (tester) async {
    await pump(
      tester,
      BlocProvider(
        create: (_) =>
            LeaderboardCubit(repository, seen, leaderboardId: 'lb-fran')..load(),
        child: LeaderboardScreen(onOpenDay: (_) {}),
      ),
    );
    expect(find.text('9 из 12 уже закрыли'), findsOneWidget);
    expect(find.text('Открыть Неделю 2 · День 3'), findsOneWidget);
  });

  testWidgets('S-16: снят тренером — баннер с причиной', (tester) async {
    await pump(
      tester,
      BlocProvider(
        create: (_) =>
            LeaderboardCubit(repository, seen, leaderboardId: 'lb-grace')..load(),
        child: LeaderboardScreen(onOpenDay: (_) {}),
      ),
    );
    expect(find.text('Ваш результат снят тренером'), findsOneWidget);
  });

  testWidgets('S-16: снят тренером, других результатов нет — баннер с причиной', (
    tester,
  ) async {
    final grace = await repository.leaderboard('lb-grace');
    final empty = Leaderboard(
      leaderboardId: grace.leaderboardId,
      title: grace.title,
      scoreType: grace.scoreType,
      day: grace.day,
      block: grace.block,
      participantsCount: grace.participantsCount,
      submittedCount: 0,
      notSubmittedCount: grace.participantsCount,
      locked: false,
      teaserAvatars: const [],
      myResult: grace.myResult,
      entries: const [],
    );
    await pump(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: LeaderboardLockedView(leaderboard: empty, onOpenDay: () {}),
        ),
      ),
    );
    expect(find.text('Ваш результат снят тренером'), findsOneWidget);
    expect(
      find.textContaining('Причина: «не тот вес на трастерах».'),
      findsOneWidget,
    );
  });

  testWidgets('S-18: место, до следующего и лидер', (tester) async {
    final outcome = await repository.submitResult(
      leaderboardId: 'lb-fran',
      scoreType: ScoreType.time,
      score: const ArenaScore.time(468),
      note: '',
    );
    await pump(
      tester,
      RankRevealScreen(
        args: ArenaRevealArgs(leaderboard: outcome.leaderboard),
        onOpenLeaderboard: () {},
        onDone: () {},
      ),
    );
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('До 2-го места (Анна К.)'), findsOneWidget);
    expect(find.text('−0:41'), findsOneWidget);
    expect(find.text('Лидер (Дмитрий П.)'), findsOneWidget);
  });

  for (final width in [320.0, 402.0]) {
    testWidgets('S-31: предложение уведомлений уходит после согласия, $width', (
      tester,
    ) async {
      final outcome = await repository.submitResult(
        leaderboardId: 'lb-fran',
        scoreType: ScoreType.time,
        score: const ArenaScore.time(468),
        note: '',
      );
      ArenaNotifyOffer? offer = ArenaNotifyOffer.push;
      await pump(
        tester,
        RankRevealScreen(
          args: ArenaRevealArgs(leaderboard: outcome.leaderboard),
          onOpenLeaderboard: () {},
          onDone: () {},
          notifyOffer: () async => offer,
          onEnableNotifications: (_) async => offer = null,
        ),
      );
      tester.view.physicalSize = Size(width, 640);
      await tester.pump(const Duration(seconds: 3));
      final enable = find.text('Включить');
      await tester.ensureVisible(enable);
      await tester.pump();
      await tester.tap(enable);
      await tester.pump();
      await tester.pump();
      expect(find.text('Сообщить, если вас обгонят?'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
