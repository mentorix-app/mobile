import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/theme/app_theme.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_button.dart';
import 'package:mentorix_app/features/auth/domain/entities/linked_trainer.dart';
import '../../helpers/empty_arena_changes_source.dart';
import '../../helpers/fake_notification_settings_repository.dart';
import '../../helpers/fake_external_link_launcher.dart';
import '../../helpers/fake_completions_data_source.dart';
import 'package:mentorix_app/features/calendar/data/repositories/completions_repository_impl.dart';
import 'package:mentorix_app/features/reminders/data/repositories/reminders_repository_impl.dart';
import 'package:mentorix_app/features/reminders/presentation/cubit/notification_settings_cubit.dart';
import 'package:mentorix_app/features/reminders/presentation/screens/notifications_screen.dart';
import '../../helpers/fake_stickers_data_source.dart';
import 'package:mentorix_app/features/stickers/data/repositories/stickers_repository_impl.dart';
import 'package:mentorix_app/features/stickers/presentation/cubit/sticker_editor_cubit.dart';
import 'package:mentorix_app/features/stickers/presentation/widgets/sticker_editor_sheet.dart';
import 'package:mentorix_app/features/today/data/datasources/summaries_next_workout_source.dart';
import 'package:mentorix_app/features/trainers/domain/entities/program_summary.dart';
import 'package:mentorix_app/features/trainers/domain/entities/trainer_summary.dart';
import 'package:mentorix_app/features/today/presentation/cubit/arena_changes_cubit.dart';
import 'package:mentorix_app/features/today/presentation/cubit/last_reply_cubit.dart';
import 'package:mentorix_app/features/today/presentation/cubit/next_workout_cubit.dart';
import 'package:mentorix_app/features/today/presentation/cubit/week_strip_cubit.dart';
import 'package:mentorix_app/features/today/presentation/screens/today_screen.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/trainer_summaries_fakes.dart';
import '../../helpers/workout_fakes.dart';
import '../reminders/reminders_test.dart' show FakeScheduler;

/// S-08, S-27 и S-22 в светлой и тёмной теме на ru: узкий экран 320 pt и
/// крупный шрифт без переполнений (CLAUDE.md, 7).
void main() {
  final now = DateTime.now();

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    required ThemeData theme,
  }) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp.router(
        theme: theme,
        locale: const Locale('ru'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, _) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: const TextScaler.linear(1.3),
                ),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final (name, theme) in [('светлая', AppTheme.light), ('тёмная', AppTheme.dark)]) {
    testWidgets('S-08 «Сегодня», $name', (tester) async {
      final completions = CompletionsRepositoryImpl(
        dataSource: FakeCompletionsDataSource(now: () => now, latency: Duration.zero),
      );
      final stickers = StickersRepositoryImpl(
        dataSource: FakeStickersDataSource(now: () => now, latency: Duration.zero),
      );
      final workout = FakeWorkoutRepository()
        ..trainersResult = const [
          LinkedTrainer(trainerId: 'aziz', trainerDisplayName: 'Азиз Гейдар'),
        ];
      final summaries = FakeTrainerSummariesRepository()
        ..result = const {
          'aziz': TrainerSummary(
            trainerId: 'aziz',
            status: ProgramSummaryStatus.available,
            program: ProgramSummary(
              programId: 'p1',
              name: 'Strength',
              nameRu: 'Сила',
              totalTrainingDays: 3,
              completedDays: 0,
              nextDay: NextProgramDay(weekNumber: 1, dayNumber: 1, dayKey: 'k1'),
            ),
          ),
        };

      await pump(
        tester,
        MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) => WeekStripCubit(
                completions: completions,
                stickers: stickers,
                now: () => now,
              )..load(),
            ),
            BlocProvider(
              create: (_) => NextWorkoutCubit(
                source: SummariesNextWorkoutSource(
                  repository: workout,
                  summaries: summaries,
                ),
              )..load(),
            ),
            BlocProvider(
              create: (_) => ArenaChangesCubit(
                source: const EmptyArenaChangesSource(),
              )..load(),
            ),
            BlocProvider(
              create: (_) => LastReplyCubit(
                completions: completions,
                now: () => now,
              )..load(),
            ),
          ],
          child: const TodayScreen(),
        ),
        theme: theme,
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Сегодня'), findsWidgets);
      final action = find.text('Открыть тренировку');
      expect(action, findsOneWidget);
      final tokens = theme.extension<AppThemeExtension>()!;
      expect(tester.widget<Text>(action).style?.color, tokens.brand.onMedal);
      final button = find.widgetWithText(AppButton, 'Открыть тренировку');
      final ink = tester.widget<Ink>(
        find.descendant(of: button, matching: find.byType(Ink)),
      );
      // Светлая в обеих темах: карточка под ней всегда тёмно-синяя.
      expect((ink.decoration! as BoxDecoration).color, tokens.brand.onBrand);
      expect(find.text('Мой стикер · сегодня'), findsOneWidget);
    });

    testWidgets('S-27 «Уведомления», $name', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final scheduler = FakeScheduler();
      final cubit = NotificationSettingsCubit(
        repository: RemindersRepositoryImpl(prefs: prefs, scheduler: scheduler),
        settings: FakeNotificationSettingsRepository(),
        scheduler: scheduler,
        permission: scheduler,
        isIos: true,
        telegramLinked: false,
        launcher: FakeExternalLinkLauncher(),
      );
      await pump(
        tester,
        BlocProvider.value(value: cubit..load(), child: const NotificationsScreen()),
        theme: theme,
      );
      expect(find.text('Push-уведомления'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Напоминать о тренировке'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Напоминать о тренировке'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Напоминать о тренировке'));
      await tester.pumpAndSettle();
      expect(cubit.state.reminder.enabled, isTrue);
      await tester.scrollUntilVisible(
        find.text('Время'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Время'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await cubit.close();
    });

    testWidgets('S-22 редактор стикера, $name', (tester) async {
      final stickers = StickersRepositoryImpl(
        dataSource: FakeStickersDataSource(
          initial: const {},
          now: () => now,
          latency: Duration.zero,
        ),
      );
      final cubit = StickerEditorCubit(repository: stickers, date: now);
      await pump(
        tester,
        Scaffold(
          body: SingleChildScrollView(
            child: BlocProvider.value(
              value: cubit,
              child: const StickerEditorSheet(initialText: ''),
            ),
          ),
        ),
        theme: theme,
      );
      expect(find.text('0 / 200'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Бег 8 км с клубом');
      await tester.pump();
      expect(find.text('17 / 200'), findsOneWidget);
      await tester.tap(find.text('Готово'));
      await tester.pumpAndSettle();
      expect(cubit.state.status.name, 'saved');
      expect(tester.takeException(), isNull);
      await cubit.close();
    });
  }
}
