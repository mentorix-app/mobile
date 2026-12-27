import 'dart:async';

import 'dart:convert';
import 'dart:io';
import 'helpers/auth_fakes.dart';
import 'helpers/fake_external_link_launcher.dart';
import 'helpers/fake_health_repository.dart';
import 'helpers/stats_fakes.dart';
import 'helpers/talker_capture.dart';
import 'helpers/trainer_summaries_fakes.dart';
import 'helpers/workout_builders.dart';
import 'helpers/workout_fakes.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/widgets/app_switch.dart';
import 'package:mentorix_app/core/widgets/app_menu_item.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/widgets/app_menu_group.dart';
import 'package:mentorix_app/features/today/presentation/cubit/next_workout_cubit.dart';
import 'package:mentorix_app/features/today/domain/entities/next_workout.dart';
import 'package:mentorix_app/features/trainers/domain/entities/trainer_summary.dart';
import 'package:mentorix_app/features/trainers/domain/entities/program_summary.dart';
import 'package:mentorix_app/core/activity/client_activity_cubit.dart';
import 'package:mentorix_app/core/router/detail_navigation.dart';
import 'package:mentorix_app/features/calendar/presentation/calendar_navigation.dart';
import 'package:mentorix_app/core/widgets/app_segmented_control.dart';
import 'package:mentorix_app/app.dart';
import 'package:mentorix_app/core/config/feature_flags.dart';
import 'helpers/app_config_fakes.dart';
import 'helpers/fake_completions_data_source.dart';
import 'helpers/fake_stickers_data_source.dart';
import 'package:mentorix_app/features/calendar/data/datasources/completions_data_source.dart';
import 'package:mentorix_app/features/stickers/data/datasources/stickers_data_source.dart';
import 'package:mentorix_app/features/trainers/domain/repositories/trainer_summaries_repository.dart';
import 'package:mentorix_app/core/config/telegram_config.dart';
import 'package:mentorix_app/core/di/service_locator.dart';
import 'package:mentorix_app/core/logging/app_talker.dart';
import 'package:mentorix_app/core/logging/debug_log.dart';
import 'package:mentorix_app/core/network/api_error_details.dart';
import 'package:mentorix_app/core/network/session_expired_notifier.dart';
import 'package:mentorix_app/core/notifications/local_notifications.dart';
import 'package:mentorix_app/core/router/app_router.dart';
import 'package:mentorix_app/core/router/onboarding_flow.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/core/storage/storage_keys.dart';
import 'package:mentorix_app/core/widgets/app_button.dart';
import 'package:mentorix_app/core/widgets/brand_svg_icon.dart';
import 'package:mentorix_app/core/widgets/debug_logs_entry.dart';
import 'package:mentorix_app/features/arena/arena_feature.dart';
import 'package:mentorix_app/features/arena/presentation/screens/arena_screen.dart';
import 'package:mentorix_app/features/auth/domain/entities/linked_trainer.dart';
import 'package:mentorix_app/features/auth/domain/entities/user_profile.dart';
import 'package:mentorix_app/features/auth/domain/failures/auth_failure.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/account_deletion_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/invite_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/login_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/name_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/telegram_link_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/screens/invite_screen.dart';
import 'package:mentorix_app/features/auth/presentation/screens/login_screen.dart';
import 'package:mentorix_app/features/auth/presentation/screens/name_screen.dart';
import 'package:mentorix_app/features/auth/presentation/screens/splash_screen.dart';
import 'package:mentorix_app/features/auth/presentation/screens/telegram_code_screen.dart';
import 'package:mentorix_app/features/auth/presentation/screens/telegram_offer_screen.dart';
import 'package:mentorix_app/features/locale/data/repositories/locale_repository_impl.dart';
import 'package:mentorix_app/features/locale/presentation/cubit/locale_cubit.dart';
import 'package:mentorix_app/features/settings/presentation/widgets/language_section.dart';
import 'package:mentorix_app/features/mode/presentation/cubit/dashboard_link_cubit.dart';
import 'package:mentorix_app/features/mode/presentation/screens/admin_web_only_screen.dart';
import 'package:mentorix_app/features/mode/presentation/screens/trainer_web_only_screen.dart';
import 'package:mentorix_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:mentorix_app/features/profile/presentation/cubit/avatar_cubit.dart';
import 'package:mentorix_app/features/profile/data/avatar_photo_picker_impl.dart';
import 'package:mentorix_app/features/calendar/domain/calendar_date.dart';
import 'package:mentorix_app/features/health/domain/entities/health_day.dart';
import 'package:mentorix_app/features/health/domain/failures/health_failure.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_cubit.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_stats_cubit.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_stats_state.dart';
import 'package:mentorix_app/features/health/presentation/screens/health_onboarding_screen.dart';
import 'package:mentorix_app/features/health/presentation/widgets/health_progress_view.dart';
import 'package:mentorix_app/features/health/presentation/widgets/health_today_card.dart';
import 'package:mentorix_app/features/profile/presentation/cubit/health_sharing_cubit.dart';
import 'package:mentorix_app/features/profile/presentation/screens/health_sharing_screen.dart';
import 'package:mentorix_app/features/profile/presentation/widgets/profile_avatar.dart';
import 'package:mentorix_app/features/settings/presentation/screens/settings_screen.dart';
import 'package:mentorix_app/features/theme/data/repositories/theme_repository_impl.dart';
import 'package:mentorix_app/features/theme/presentation/cubit/theme_cubit.dart';
import 'package:mentorix_app/features/settings/presentation/widgets/appearance_section.dart';
import 'package:mentorix_app/features/today/presentation/screens/today_screen.dart';
import 'package:mentorix_app/features/today/today_feature.dart';
import 'package:mentorix_app/features/trainers/presentation/cubit/trainer_summaries_cubit.dart';
import 'package:mentorix_app/features/trainers/presentation/screens/trainers_screen.dart';
import 'package:mentorix_app/features/workout/domain/failures/workout_failure.dart';
import 'package:mentorix_app/features/workout/domain/repositories/workout_repository.dart';
import 'package:mentorix_app/features/workout/domain/usecases/complete_workout_day.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/analytics_cubit.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/completion_cubit.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/program_cubit.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/trainers_cubit.dart';
import 'package:mentorix_app/features/workout/presentation/screens/complete_day_screen.dart';
import 'package:mentorix_app/features/workout/presentation/screens/day_screen.dart';
import 'package:mentorix_app/features/workout/presentation/screens/program_screen.dart';
import 'package:mentorix_app/features/workout/presentation/screens/stats_screen.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/day_complete_bar.dart';
import 'package:mentorix_app/generated/assets.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker_flutter/talker_flutter.dart';

class _Harness {
  _Harness({
    required this.context,
    required this.prefs,
    required this.repository,
    required this.session,
    required this.launcher,
    required this.summaries,
  });

  final BuildContext context;
  final SharedPreferences prefs;
  final FakeAuthRepository repository;
  final SessionCubit session;
  final FakeExternalLinkLauncher launcher;

  /// Сводки программ: одни и те же на «Сегодня» и «Тренировках».
  final FakeTrainerSummariesRepository summaries;

  /// Строки на текущем языке: берутся сверху дерева, поэтому доступны на любом
  /// экране, даже если [context] первого экрана уже снят.
  AppLocalizations get l10n => AppLocalizations.of(
    find.byType(Scaffold, skipOffstage: false).evaluate().first,
  );

  GoRouter get router => GoRouter.of(
    find.byType(Scaffold, skipOffstage: false).evaluate().first,
  );
}

/// Тест сам сообщает «данные изменились», как репозиторий после отметки дня.
final workoutChanges = StreamController<void>.broadcast();

enum _Session { unknown, unauthenticated, authenticated }

void main() {
  tearDown(() async {
    TestWidgetsFlutterBinding.instance.platformDispatcher.clearAllTestValues();
    await GetIt.I.reset();
  });

  /// Собирает приложение целиком (роутер, сессия, тема) на фейковом
  /// репозитории. По умолчанию — вошедший пользователь, прошедший онбординг.
  Future<_Harness> pumpApp(
    WidgetTester tester, {
    Brightness brightness = Brightness.light,
    Locale locale = const Locale('en'),
    Map<String, Object> stored = const {},
    _Session sessionState = _Session.authenticated,
    UserProfile profile = testProfile,
    bool inviteDone = true,
    String botName = 'mentorix_test_bot',
    String dashboardUrl = 'https://dashboard.test/trainer',
    bool appleAvailable = false,
    List<LinkedTrainer> trainers = const [],
    // Прежние сценарии написаны для трёх вкладок; пять вкладок — в
    // test/features/shell/main_shell_test.dart.
    FeatureFlags flags = const FeatureFlags(today: false, arena: false),
    FakeHealthRepository? healthRepository,
    bool healthOnboarding = false,
  }) async {
    final v1Features = flags.today || flags.arena;
    final health = healthRepository ?? FakeHealthRepository();
    // Экран телефона, если тест не задал свой: профиль S-25 выше прежнего и в
    // 800×600 «Выйти» и «Удалить аккаунт» уходят под панель.
    if (tester.view.physicalSize == const Size(2400, 1800)) {
      tester.view
        ..physicalSize = const Size(440, 956)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }
    SharedPreferences.setMockInitialValues({
      ...stored,
      if (inviteDone) StorageKeys.onboardingInviteDone(profile.userId): true,
    });
    final prefs = await SharedPreferences.getInstance();

    final repository = FakeAuthRepository()
      ..profile = profile
      ..appleAvailable = appleAvailable
      ..trainers = trainers;
    final launcher = FakeExternalLinkLauncher();
    final summaries = FakeTrainerSummariesRepository();
    final session = SessionCubit(repository, SessionExpiredNotifier());
    switch (sessionState) {
      case _Session.unknown:
        break;
      case _Session.unauthenticated:
        await session.logout();
      case _Session.authenticated:
        await session.authenticate();
    }

    final flow = OnboardingFlow(prefs, healthEnabled: () => healthOnboarding);
    GetIt.I
      ..registerFactory<LoginCubit>(() => LoginCubit(repository, session))
      ..registerFactory<TelegramLinkCubit>(
        () => TelegramLinkCubit(
          repository,
          session,
          flow,
          launcher,
          botName: botName,
        ),
      )
      ..registerFactory<InviteCubit>(
        () => InviteCubit(repository, session, flow),
      )
      ..registerFactory<NameCubit>(() => NameCubit(session))
      ..registerFactory<ClientActivityCubit>(
        () => ClientActivityCubit(
          sources: [workoutChanges.stream],
          dropCaches: () {},
        ),
      )
      ..registerFactory<TrainersCubit>(
        () => TrainersCubit(FakeWorkoutRepository()..trainersResult = trainers),
      )
      ..registerFactory<TrainerSummariesCubit>(
        () => TrainerSummariesCubit(summaries),
      )
      ..registerFactoryParam<ProgramCubit, String, void>(
        (trainerId, _) => ProgramCubit(trainerId, FakeWorkoutRepository()),
      )
      ..registerFactoryParam<AnalyticsCubit, String, void>(
        (trainerId, _) => AnalyticsCubit(trainerId, FakeStatsRepository()),
      )
      ..registerFactory<DashboardLinkCubit>(
        () => DashboardLinkCubit(launcher, url: dashboardUrl),
      )
      ..registerFactory<AvatarCubit>(() => AvatarCubit(AvatarPhotoPickerImpl(), session))
      ..registerFactory<HealthSharingCubit>(() => HealthSharingCubit(repository))
      ..registerFactory<HealthCubit>(() => HealthCubit(health))
      ..registerFactoryParam<HealthStatsCubit, HealthPeriod, void>(
        (period, _) => HealthStatsCubit(health, period: period),
      )
      ..registerFactory<AccountDeletionCubit>(
        () => AccountDeletionCubit(repository, session, flow),
      );
    // «Сегодня» и Арена v1.0 — на своих фейках, как в приложении до бэкенда.
    if (v1Features) {
      GetIt.I
        ..registerSingleton<SharedPreferences>(prefs)
        ..registerLazySingleton<Dio>(Dio.new, instanceName: DioNames.api)
        ..registerLazySingleton<LocalNotifications>(LocalNotifications.new)
        ..registerLazySingleton<WorkoutRepository>(
          () => FakeWorkoutRepository()..trainersResult = trainers,
        );
      registerTodayFeature(GetIt.I);
      // Сеть в тесте не нужна: источники отметок и стикеров — двойники.
      GetIt.I
        ..unregister<CompletionsDataSource>()
        ..registerLazySingleton<CompletionsDataSource>(
          FakeCompletionsDataSource.new,
        )
        ..unregister<StickersDataSource>()
        ..registerLazySingleton<StickersDataSource>(FakeStickersDataSource.new)
        ..registerLazySingleton<TrainerSummariesRepository>(
          () => summaries,
        );
      registerArenaFeature(GetIt.I, useFake: true);
    }

    tester.platformDispatcher.platformBrightnessTestValue = brightness;
    tester.platformDispatcher.localesTestValue = [locale];

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<ThemeCubit>(
            create: (_) => ThemeCubit(ThemeRepositoryImpl(prefs)),
          ),
          BlocProvider<LocaleCubit>(
            create: (_) => LocaleCubit(LocaleRepositoryImpl(prefs)),
          ),
          BlocProvider<SessionCubit>.value(value: session),
          BlocProvider(create: (_) => testAppConfigCubit()),
        ],
        child: MentorixApp(
          router: createAppRouter(session: session, flow: flow, flags: flags),
        ),
      ),
    );
    await tester.pumpAndSettle();

    addTearDown(session.close);

    final context = tester.element(find.byType(Scaffold).first);
    return _Harness(
      context: context,
      prefs: prefs,
      repository: repository,
      session: session,
      launcher: launcher,
      summaries: summaries,
    );
  }

  Brightness currentBrightness(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(Scaffold).first)).brightness;

  group('сборка приложения', () {
    for (final brightness in Brightness.values) {
      for (final locale in const [Locale('ru'), Locale('en')]) {
        testWidgets(
          'главный экран собирается: ${brightness.name}, ${locale.languageCode}',
          (tester) async {
            final app = await pumpApp(
              tester,
              brightness: brightness,
              locale: locale,
            );

            expect(find.byType(TrainersScreen), findsOneWidget);
            expect(Theme.of(app.context).brightness, brightness);
            expect(app.l10n.localeName, locale.languageCode);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  });

  group('тема и настройки', () {
    testWidgets('по умолчанию следует за системной', (tester) async {
      await pumpApp(tester, brightness: Brightness.dark);

      expect(currentBrightness(tester), Brightness.dark);
    });

    testWidgets('сохранённый выбор применяется с первого кадра', (
      tester,
    ) async {
      await pumpApp(
        tester,
        brightness: Brightness.light,
        stored: {StorageKeys.themeMode: 'dark'},
      );

      expect(currentBrightness(tester), Brightness.dark);
    });

    /// Вариант внутри блока «Тема»: в английском «System» есть и у языка.
    Finder themeOption(String label) =>
        find.descendant(of: find.byType(AppearanceSection), matching: find.text(label));

    Future<void> openSettings(WidgetTester tester, _Harness app) async {
      // Настройки клиента — строка во вкладке «Профиль».
      await tester.tap(find.byIcon(Icons.person_outline_rounded));
      await tester.pumpAndSettle();
      // На узком экране с крупным шрифтом строка может быть ниже экрана.
      await tester.ensureVisible(find.text(app.l10n.settingsOpenAction));
      await tester.pumpAndSettle();
      await tester.tap(find.text(app.l10n.settingsOpenAction));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);
    }

    testWidgets('значок настроек на главном экране открывает настройки; кнопки темы там нет', (
      tester,
    ) async {
      final app = await pumpApp(tester);

      expect(find.byIcon(Icons.brightness_auto_outlined), findsNothing);
      await openSettings(tester, app);

      expect(find.text(app.l10n.settingsSectionAppearance.toUpperCase()), findsOneWidget);
      expect(find.text(app.l10n.settingsSectionLanguage.toUpperCase()), findsOneWidget);
    });

    testWidgets('выбор темы применяется сразу и сохраняется', (tester) async {
      // Системная тема — тёмная, чтобы «система» и «светлая» различались.
      final app = await pumpApp(tester, brightness: Brightness.dark);
      await openSettings(tester, app);
      expect(currentBrightness(tester), Brightness.dark);

      await tester.tap(themeOption(app.l10n.themeOptionLight));
      await tester.pumpAndSettle();
      expect(currentBrightness(tester), Brightness.light);
      expect(app.prefs.getString(StorageKeys.themeMode), 'light');

      await tester.tap(themeOption(app.l10n.themeOptionDark));
      await tester.pumpAndSettle();
      expect(currentBrightness(tester), Brightness.dark);
      expect(app.prefs.getString(StorageKeys.themeMode), 'dark');

      await tester.tap(themeOption(app.l10n.themeOptionSystem));
      await tester.pumpAndSettle();
      expect(app.prefs.getString(StorageKeys.themeMode), 'system');
    });

    testWidgets('сохранённая тема отмечена галочкой', (tester) async {
      final app = await pumpApp(tester, stored: {StorageKeys.themeMode: 'light'});
      await openSettings(tester, app);

      final selected = tester
          .widget<AppSegmentedControl<ThemeMode>>(
            find.byType(AppSegmentedControl<ThemeMode>),
          )
          .selected;
      expect(selected, ThemeMode.light);
    });

    testWidgets('смена языка в настройках перерисовывает экран без перезапуска', (tester) async {
      final app = await pumpApp(tester);
      await openSettings(tester, app);

      await tester.tap(find.text('Русский'));
      await tester.pumpAndSettle();

      expect(find.text('Настройки'), findsWidgets);
      expect(find.text('ОФОРМЛЕНИЕ'), findsOneWidget);
      expect(find.text('ЯЗЫК'), findsOneWidget);
      expect(app.prefs.getString(StorageKeys.localeMode), 'ru');
    });

    testWidgets('русский: «Системная / Светлая / Тёмная»', (tester) async {
      final app = await pumpApp(tester, locale: const Locale('ru'));
      await openSettings(tester, app);

      for (final label in ['Системная', 'Светлая', 'Тёмная']) {
        expect(themeOption(label), findsOneWidget, reason: label);
      }
    });

    testWidgets('назад из настроек — на вкладку «Профиль»', (tester) async {
      final app = await pumpApp(tester);
      await openSettings(tester, app);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.byType(SettingsScreen), findsNothing);
    });

    testWidgets('320 px, шрифт ×2, ru: без переполнения', (tester) async {
      tester.view
        ..physicalSize = const Size(320, 568)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final app = await pumpApp(tester, locale: const Locale('ru'));

      await openSettings(tester, app);

      expect(tester.takeException(), isNull);
    });
  });

  group('маршруты по состоянию сессии', () {
    testWidgets('сессия неизвестна → заставка', (tester) async {
      await pumpApp(tester, sessionState: _Session.unknown);

      expect(find.byType(SplashScreen), findsOneWidget);
    });

    testWidgets('нет сессии → вход', (tester) async {
      await pumpApp(tester, sessionState: _Session.unauthenticated);

      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('Telegram не привязан → предложение привязать', (
      tester,
    ) async {
      await pumpApp(tester, profile: unlinkedProfile, inviteDone: false);

      expect(find.byType(TelegramOfferScreen), findsOneWidget);
    });

    testWidgets('Telegram привязан, приглашения нет → приглашение', (
      tester,
    ) async {
      await pumpApp(tester, inviteDone: false);

      expect(find.byType(InviteScreen), findsOneWidget);
    });

    testWidgets('GET /client/trainers: пустой items → приглашение', (
      tester,
    ) async {
      await pumpApp(tester, inviteDone: false, trainers: const []);

      expect(find.byType(InviteScreen), findsOneWidget);
    });

    testWidgets('GET /client/trainers: тренер есть → приглашение пропущено', (
      tester,
    ) async {
      await pumpApp(
        tester,
        inviteDone: false,
        trainers: const [
          // Имя может прийти пустой строкой — на маршрут это не влияет.
          LinkedTrainer(trainerId: 'trainer-1', trainerDisplayName: ''),
        ],
      );

      expect(find.byType(InviteScreen), findsNothing);
      expect(find.byType(TrainersScreen), findsOneWidget);
    });

    testWidgets('тренер есть, но Telegram не привязан → сначала Telegram', (
      tester,
    ) async {
      await pumpApp(
        tester,
        profile: unlinkedProfile,
        inviteDone: false,
        trainers: const [testTrainer],
      );

      expect(find.byType(TelegramOfferScreen), findsOneWidget);
    });

    testWidgets('всё пройдено → главный экран', (tester) async {
      await pumpApp(tester);

      expect(find.byType(TrainersScreen), findsOneWidget);
    });

    testWidgets('сессия закончилась на главном → вход', (tester) async {
      final app = await pumpApp(tester);
      expect(find.byType(TrainersScreen), findsOneWidget);

      // Выход — в профиле, с главного экрана туда ведёт отдельная кнопка.
      await tester.tap(find.byIcon(Icons.person_outline_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(ProfileScreen), findsOneWidget);

      await tester.tap(find.text(app.l10n.logoutAction));
      await tester.pumpAndSettle();
      await tester.tap(find.text(app.l10n.logoutAction).last);
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(app.repository.logoutCalls, 1);
    });
  });

  testWidgets('«Выйти» спрашивает; «Отмена» оставляет сессию', (tester) async {
    final app = await pumpApp(tester);
    GoRouter.of(app.context).go(RouteNames.profile);
    await tester.pumpAndSettle();

    await tester.tap(find.text(app.l10n.logoutAction));
    await tester.pumpAndSettle();
    expect(find.text(app.l10n.logoutDialogTitle), findsOneWidget);

    await tester.tap(find.text(app.l10n.cancelAction));
    await tester.pumpAndSettle();

    expect(app.repository.logoutCalls, 0);
    expect(find.byType(ProfileScreen), findsOneWidget);
  });

  testWidgets('шапка профиля: при прокрутке аватар уходит, имя остаётся в полосе', (tester) async {
    tester.view
      ..physicalSize = const Size(440, 956)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = await pumpApp(tester);
    GoRouter.of(app.context).go(RouteNames.profile);
    await tester.pumpAndSettle();

    double avatarOpacity() => tester
        .widget<Opacity>(
          find.ancestor(of: find.byType(ProfileAvatar), matching: find.byType(Opacity)).first,
        )
        .opacity;
    final name = find.text(testProfile.name);
    final openTop = tester.getRect(name).top;
    expect(avatarOpacity(), 1);
    // Карточки — на обычных полях экрана, без лишней полосы по бокам.
    expect(tester.getRect(find.byType(AppMenuGroup).first).left, AppSpacing.lg);

    await tester.drag(find.byType(CustomScrollView).last, const Offset(0, -400));
    await tester.pumpAndSettle();

    expect(avatarOpacity(), 0);
    expect(tester.getRect(name).top, lessThan(openTop));
    expect(tester.getRect(name).bottom, lessThanOrEqualTo(kToolbarHeight));
    expect(tester.takeException(), isNull);
  });

  testWidgets('F4: аватар без фото открывает галерею и камеру без удаления', (tester) async {
    final app = await pumpApp(tester);
    GoRouter.of(app.context).go(RouteNames.profile);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ProfileAvatar));
    await tester.pumpAndSettle();
    expect(find.text(app.l10n.profileAvatarGallery), findsOneWidget);
    expect(find.text(app.l10n.profileAvatarCamera), findsOneWidget);
    expect(find.text(app.l10n.profileAvatarRemove), findsNothing);
  });

  testWidgets('S-26: выключенный Health скрывает строку и перенаправляет прямую ссылку', (tester) async {
    final app = await pumpApp(tester,
      flags: const FeatureFlags(today: false, arena: false, health: false),
    );
    app.router.go(RouteNames.profileSharing);
    await tester.pumpAndSettle();
    expect(GoRouter.of(app.context).state.matchedLocation, RouteNames.profile);
    expect(find.text(app.l10n.profileHealthSharing), findsNothing);
    expect(find.byType(HealthSharingScreen), findsNothing);
  });

  group('Health (F5)', () {
    final month = [
      HealthDay(
        date: CalendarDate.dateOnly(DateTime.now()),
        steps: 6412,
        activeEnergyKcal: 380,
        sleepMinutes: 432,
        restingHeartRate: 58,
        weightKg: 78.4,
      ),
    ];

    testWidgets('онбординг S-06: «Позже» ведёт на главный и больше не спрашивает', (tester) async {
      final app = await pumpApp(tester, healthOnboarding: true);
      expect(find.byType(HealthOnboardingScreen), findsOneWidget);
      await tester.tap(find.text(app.l10n.healthLaterAction));
      await tester.pumpAndSettle();
      expect(find.byType(HealthOnboardingScreen), findsNothing);
      expect(app.prefs.getBool(StorageKeys.onboardingHealthDone('user-1')), isTrue);
    });

    testWidgets('онбординг S-06: отказ — сообщение, экран на месте', (tester) async {
      final app = await pumpApp(
        tester,
        healthOnboarding: true,
        healthRepository: FakeHealthRepository()
          ..connectFailure = const HealthAccessDeniedFailure(),
      );
      await tester.tap(find.text(app.l10n.healthConnectAction));
      await tester.pumpAndSettle();
      expect(find.text(app.l10n.healthErrorDenied), findsOneWidget);
      expect(find.byType(HealthOnboardingScreen), findsOneWidget);
    });

    for (final brightness in Brightness.values) {
      testWidgets('«Сегодня» → «Здоровье» → S-28, 320 pt, ${brightness.name}', (tester) async {
        tester.view
          ..physicalSize = const Size(320, 900)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final repository = FakeHealthRepository()
          ..connected = true
          ..days = month;
        final app = await pumpApp(
          tester,
          brightness: brightness,
          locale: const Locale('ru'),
          trainers: [testTrainer],
          healthRepository: repository,
          flags: const FeatureFlags(arena: false),
        );
        expect(repository.syncCalls, 1);
        await tester.scrollUntilVisible(find.byType(HealthTodayCard), 200,
          scrollable: find.byType(Scrollable).first);
        await tester.pumpAndSettle();
        expect(find.text('7 ч 12 мин'), findsOneWidget);
        await tester.tap(find.byType(HealthTodayCard));
        await tester.pumpAndSettle();
        expect(find.byType(HealthProgressView), findsOneWidget);
        expect(find.text('58 уд/мин'), findsOneWidget);
        expect(find.text(app.l10n.healthVisibleToNobody), findsOneWidget);
        await tester.tap(find.text(app.l10n.healthPeriodMonth));
        await tester.pumpAndSettle();
        // «Тренировки» есть и в нижней панели.
        await tester.tap(
          find.descendant(
            of: find.byType(AppSegmentedControl<bool>),
            matching: find.text(app.l10n.healthSegmentWorkouts),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(HealthProgressView), findsNothing);

        app.router.go(RouteNames.profileHealth);
        await tester.pumpAndSettle();
        expect(find.text(app.l10n.healthStatusConnected), findsWidgets);
        final delete = find.text(app.l10n.healthDeleteAction);
        await tester.scrollUntilVisible(delete, 200,
          scrollable: find.byType(Scrollable).last);
        await tester.pumpAndSettle();
        await tester.tap(delete);
        await tester.pumpAndSettle();
        await tester.tap(find.text(app.l10n.healthDeleteConfirm));
        await tester.pumpAndSettle();
        expect(repository.deleteCalls, 1);
        expect(find.text(app.l10n.healthDeleted), findsOneWidget);
        expect(find.text(app.l10n.healthConnectAction), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  testWidgets('S-26: Health включён, переключатели читают shares_health', (tester) async {
    final app = await pumpApp(tester, trainers: [testTrainer]);
    app.router.go(RouteNames.profileSharing);
    await tester.pumpAndSettle();
    // Крупный заголовок и он же в свёрнутой шапке.
    expect(find.text(app.l10n.healthSharingTitle), findsWidgets);
    expect(find.byType(HealthSharingScreen), findsOneWidget);
    final tile = find.byType(AppSwitch);
    expect(tester.widget<AppSwitch>(tile).value, isFalse);
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(tester.widget<AppSwitch>(tile).value, isTrue);
  });

  group('Telegram в профиле', () {
    GoRouter routerOf(WidgetTester tester) =>
        GoRouter.of(tester.element(find.byType(Scaffold).first));

    Future<_Harness> openProfile(
      WidgetTester tester, {
      UserProfile profile = unlinkedProfile,
      Locale locale = const Locale('en'),
    }) async {
      // Предложение привязать Telegram при входе пропущено («Нет, пропустить»):
      // иначе клиент без Telegram до главного экрана не дошёл бы.
      final app = await pumpApp(
        tester,
        profile: profile,
        locale: locale,
        stored: {StorageKeys.onboardingTelegramOfferDone(profile.userId): true},
      );
      await tester.tap(find.byIcon(Icons.person_outline_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(ProfileScreen), findsOneWidget);
      return app;
    }

    Finder linkButton(_Harness app) =>
        find.text(app.l10n.profileTelegramLinkAction);

    Future<void> submitCode(WidgetTester tester, _Harness app) async {
      await tester.enterText(find.byType(TextField), 'ABCD1234');
      await tester.pump();
      await tester.tap(find.text(app.l10n.continueAction));
      await tester.pumpAndSettle();
    }

    testWidgets('в профиле выбора языка нет — он в настройках', (tester) async {
      await openProfile(tester, profile: testProfile);

      expect(find.byType(LanguageSection), findsNothing);
    });

    testWidgets('привязан: «Привязан» без кнопки', (tester) async {
      final app = await openProfile(tester, profile: testProfile);

      expect(find.text(app.l10n.profileTelegramLabel), findsOneWidget);
      expect(find.text(app.l10n.profileTelegramLinked), findsOneWidget);
      expect(find.text(app.l10n.profileTelegramNotLinked), findsNothing);
      expect(linkButton(app), findsNothing);
    });

    testWidgets('не привязан: «Не привязан» и кнопка «Привязать»', (tester) async {
      final app = await openProfile(tester);

      expect(find.text(app.l10n.profileTelegramNotLinked), findsOneWidget);
      expect(find.text(app.l10n.profileTelegramLinked), findsNothing);
      expect(linkButton(app), findsOneWidget);
    });

    testWidgets('русский: «Привязан» / «Не привязан» / «Привязать»', (tester) async {
      final app = await openProfile(tester, locale: const Locale('ru'));

      expect(find.text('Telegram'), findsOneWidget);
      expect(find.text('Не привязан'), findsOneWidget);
      expect(find.text('Привязать'), findsOneWidget);
      expect(app.l10n.profileTelegramLinked, 'Привязан');
    });

    testWidgets('отвязки в интерфейсе нет: ни у привязанного, ни у нет', (tester) async {
      final app = await openProfile(tester, profile: testProfile);

      expect(find.textContaining('Unlink'), findsNothing);
      expect(find.textContaining('Отвяз'), findsNothing);
      expect(
        find.descendant(
          of: find.byType(ProfileScreen),
          matching: find.text(app.l10n.profileTelegramLinkAction),
        ),
        findsNothing,
      );
    });

    testWidgets('«Привязать» открывает тот же ввод кода, что и онбординг', (tester) async {
      final app = await openProfile(tester);

      await tester.tap(linkButton(app));
      await tester.pumpAndSettle();

      expect(find.byType(TelegramCodeScreen), findsOneWidget);
      expect(find.byType(TelegramOfferScreen), findsNothing);
      expect(routerOf(tester).state.matchedLocation, RouteNames.profileTelegram);
      // Те же три шага и кнопка «Открыть бота».
      expect(find.text(app.l10n.telegramStep1), findsOneWidget);
      expect(find.text(app.l10n.telegramOpenBotAction), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('успех: возврат в профиль, /auth/me обновлён, строка «Привязан»', (
      tester,
    ) async {
      final app = await openProfile(tester);
      final callsBefore = app.repository.profileCalls;

      await tester.tap(linkButton(app));
      await tester.pumpAndSettle();
      await submitCode(tester, app);

      expect(app.repository.linkedCodes, ['ABCD1234']);
      expect(app.repository.profileCalls, greaterThan(callsBefore));
      expect(find.byType(TelegramCodeScreen), findsNothing);
      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(routerOf(tester).state.matchedLocation, RouteNames.profile);
      expect(find.text(app.l10n.profileTelegramLinked), findsOneWidget);
      expect(linkButton(app), findsNothing);
    });

    testWidgets('после привязки из профиля приглашение не открывается', (tester) async {
      final app = await openProfile(tester);

      await tester.tap(linkButton(app));
      await tester.pumpAndSettle();
      await submitCode(tester, app);

      expect(find.byType(InviteScreen), findsNothing);
      expect(find.byType(TelegramOfferScreen), findsNothing);
    });

    testWidgets('после привязки остаёмся на вкладке «Профиль»: панель на месте', (tester) async {
      final app = await openProfile(tester);
      await tester.tap(linkButton(app));
      await tester.pumpAndSettle();
      // Ввод кода открыт поверх оболочки: панели под клавиатурой нет.
      expect(find.byType(GlassTabBar), findsNothing);
      await submitCode(tester, app);

      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.byType(TelegramCodeScreen), findsNothing);
      expect(find.byType(GlassTabBar), findsOneWidget);
    });

    testWidgets('код потрачен: остаёмся на вводе, профиль не менялся', (tester) async {
      final app = await openProfile(tester);
      app.repository.linkFailure = const TelegramCodeInvalidFailure();
      final callsBefore = app.repository.profileCalls;

      await tester.tap(linkButton(app));
      await tester.pumpAndSettle();
      await submitCode(tester, app);

      expect(find.byType(TelegramCodeScreen), findsOneWidget);
      expect(find.text(app.l10n.telegramCodeSpentHint), findsOneWidget);
      expect(app.repository.profileCalls, callsBefore);

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.text(app.l10n.profileTelegramNotLinked), findsOneWidget);
      expect(linkButton(app), findsOneWidget);
    });

    testWidgets('429: поле остаётся, снекбар, привязки нет', (tester) async {
      final app = await openProfile(tester);
      app.repository.linkFailure = const TooManyRequestsFailure();

      await tester.tap(linkButton(app));
      await tester.pumpAndSettle();
      await submitCode(tester, app);

      expect(find.text(app.l10n.errorTooManyRequests), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'ABCD1234',
      );
    });

    testWidgets('вернулись без ввода кода: запросов нет, строка прежняя', (tester) async {
      final app = await openProfile(tester);

      await tester.tap(linkButton(app));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(app.repository.linkedCodes, isEmpty);
      expect(find.text(app.l10n.profileTelegramNotLinked), findsOneWidget);
    });

    testWidgets('«Открыть бота» открывает https://t.me/<бот>?start=link', (tester) async {
      final app = await openProfile(tester);
      await tester.tap(linkButton(app));
      await tester.pumpAndSettle();

      await tester.tap(find.text(app.l10n.telegramOpenBotAction));
      await tester.pumpAndSettle();

      expect(app.launcher.opened.single.toString(), 'https://t.me/mentorix_test_bot?start=link');
    });

    testWidgets('аккаунт тренера: строка и привязка тоже работают', (tester) async {
      final app = await pumpApp(tester, profile: unlinkedProfileWithRoles(['trainer']));
      expect(find.byType(TrainerWebOnlyScreen), findsOneWidget);
      await tester.tap(find.text(app.l10n.profileOpenAction));
      await tester.pumpAndSettle();

      expect(find.text(app.l10n.profileTelegramNotLinked), findsOneWidget);

      await tester.tap(linkButton(app));
      await tester.pumpAndSettle();

      expect(find.byType(TelegramCodeScreen), findsOneWidget);
      expect(find.byType(TrainerWebOnlyScreen), findsNothing);
    });

    testWidgets('профиль не обрезается: 320 px, шрифт ×2, русский', (tester) async {
      tester.view
        ..physicalSize = const Size(320, 568)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      await openProfile(tester, locale: const Locale('ru'));

      expect(tester.takeException(), isNull);
      // Все кнопки достижимы прокруткой.
      await tester.dragUntilVisible(
        find.text('Удалить аккаунт'),
        find.byType(CustomScrollView),
        const Offset(0, -100),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('прямая ссылка /profile/telegram без сессии ведёт на вход', (tester) async {
      await pumpApp(tester, sessionState: _Session.unauthenticated);

      routerOf(tester).go(RouteNames.profileTelegram);
      await tester.pumpAndSettle();

      expect(find.byType(TelegramCodeScreen), findsNothing);
      expect(find.byType(LoginScreen), findsOneWidget);
    });
  });

  group('профиль и удаление аккаунта', () {
    Future<_Harness> openProfile(WidgetTester tester) async {
      final app = await pumpApp(tester);
      await tester.tap(find.byIcon(Icons.person_outline_rounded));
      await tester.pumpAndSettle();
      return app;
    }

    Future<void> tapDelete(WidgetTester tester, _Harness app) async {
      await tester.tap(find.text(app.l10n.deleteAccountAction));
      await tester.pumpAndSettle();
    }

    Future<void> confirmDelete(WidgetTester tester, _Harness app) async {
      await tester.tap(find.text(app.l10n.deleteAccountConfirmAction));
      await tester.pumpAndSettle();
    }

    testWidgets('профиль открывается с главного: имя и почта', (tester) async {
      final app = await openProfile(tester);

      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.text(testProfile.name), findsOneWidget);
      expect(find.text(testProfile.email), findsOneWidget);
      expect(find.text(app.l10n.logoutAction), findsOneWidget);
      expect(find.text(app.l10n.deleteAccountAction), findsOneWidget);
    });

    testWidgets('пустое имя — «Не указано», а не пустая строка', (tester) async {
      const nameless = UserProfile(
        userId: 'user-1',
        email: 'user@example.com',
        name: '',
        telegramLinked: true,
      );
      await pumpApp(tester, profile: nameless);
      // Имя пустое: вход ведёт на «Как вас зовут?»; профиль открыт по ссылке.
      expect(find.byType(NameScreen), findsOneWidget);
      GoRouter.of(tester.element(find.byType(Scaffold).first)).go(RouteNames.profile);
      await tester.pumpAndSettle();

      expect(
        find.text(lookupAppLocalizations(const Locale('en')).profileValueEmpty),
        findsOneWidget,
      );
    });

    testWidgets('диалог: что удалится и что восстановить нельзя', (tester) async {
      final app = await openProfile(tester);

      await tapDelete(tester, app);

      expect(find.text(app.l10n.deleteAccountDialogTitle), findsOneWidget);
      expect(find.text(app.l10n.deleteAccountDialogBody), findsOneWidget);
      expect(
        app.l10n.deleteAccountDialogBody,
        contains('cannot be restored'),
      );
      expect(app.repository.deleteCalls, isEmpty, reason: 'ещё не подтверждено');
    });

    testWidgets('«Отмена»: ничего не удалено, остаёмся в профиле', (
      tester,
    ) async {
      final app = await openProfile(tester);
      await tapDelete(tester, app);

      await tester.tap(find.text(app.l10n.cancelAction));
      await tester.pumpAndSettle();

      expect(app.repository.deleteCalls, isEmpty);
      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
    });

    testWidgets('подтверждение → удаление → экран входа', (tester) async {
      final app = await openProfile(tester);
      await tapDelete(tester, app);

      await confirmDelete(tester, app);

      expect(app.repository.deleteCalls, [false]);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(ProfileScreen), findsNothing);
    });

    // Тексты по ответам бэкенда (docs/auth_api.md, часть 3).
    final failures = <String, (AuthFailure, String Function(AppLocalizations))>{
      '401/400 отказ Apple': (
        const AppleProofRejectedFailure(),
        (l) => l.errorAppleConfirmationRetry,
      ),
      '403 другой Apple ID': (
        const AppleAccountMismatchFailure(),
        (l) => l.errorAppleAccountMismatch,
      ),
      '409 в поддержку': (
        const AccountDeletionUnavailableFailure(),
        (l) => l.errorAccountDeletionUnavailable,
      ),
      '502/503 позже': (
        const AccountDeletionFailedFailure(),
        (l) => l.errorAccountDeletionFailed,
      ),
    };

    for (final entry in failures.entries) {
      testWidgets('${entry.key}: сообщение, аккаунт не удалён', (tester) async {
        final app = await openProfile(tester);
        app.repository.deleteFailure = entry.value.$1;

        await tapDelete(tester, app);
        await confirmDelete(tester, app);

        expect(find.text(entry.value.$2(app.l10n)), findsOneWidget);
        expect(find.byType(ProfileScreen), findsOneWidget);
        expect(find.byType(LoginScreen), findsNothing);
      });
    }

    testWidgets('отказ Apple: «Повторить» снова открывает окно Apple', (
      tester,
    ) async {
      final app = await openProfile(tester);
      app.repository.deleteFailure = const AppleProofRejectedFailure();
      await tapDelete(tester, app);
      await confirmDelete(tester, app);

      app.repository.deleteFailure = null;
      // Сообщение с «Повторить» ниже выбора языка и кнопок: на малом экране его надо прокрутить.
      await tester.ensureVisible(find.text(app.l10n.retryAction));
      await tester.pumpAndSettle();
      await tester.tap(find.text(app.l10n.retryAction));
      await tester.pumpAndSettle();

      expect(app.repository.deleteCalls, [false, true]);
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('debug: на экране рядом с текстом статус и code', (tester) async {
      final app = await openProfile(tester);
      app.repository.deleteFailure = const AccountDeletionFailedFailure(
        details: ApiErrorDetails(status: 503, code: 'provider_not_configured'),
      );

      await tapDelete(tester, app);
      await confirmDelete(tester, app);

      expect(
        find.text(
          '${app.l10n.errorAccountDeletionFailed} '
          '(503 provider_not_configured)',
        ),
        findsOneWidget,
      );
    });

    testWidgets('release: на экране только обычный текст', (tester) async {
      DebugLog.debugModeOverride = false;
      addTearDown(() => DebugLog.debugModeOverride = null);

      final app = await openProfile(tester);
      app.repository.deleteFailure = const AccountDeletionFailedFailure(
        details: ApiErrorDetails(status: 503, code: 'provider_not_configured'),
      );

      await tapDelete(tester, app);
      await confirmDelete(tester, app);

      expect(find.text(app.l10n.errorAccountDeletionFailed), findsOneWidget);
      expect(find.textContaining('provider_not_configured'), findsNothing);
      expect(find.textContaining('503'), findsNothing);
    });

    testWidgets('debug: долгое нажатие на заголовок открывает логи', (
      tester,
    ) async {
      resetTalker();
      await openProfile(tester);
      expect(find.byType(TalkerScreen), findsNothing);

      await tester.longPress(find.descendant(of: find.byType(DebugLogsEntry), matching: find.text(testProfile.name)));
      await tester.pumpAndSettle();

      expect(find.byType(TalkerScreen), findsOneWidget);
    });

    testWidgets('обычное нажатие на заголовок логи не открывает', (
      tester,
    ) async {
      resetTalker();
      await openProfile(tester);

      await tester.tap(find.descendant(of: find.byType(DebugLogsEntry), matching: find.text(testProfile.name)));
      await tester.pumpAndSettle();

      expect(find.byType(TalkerScreen), findsNothing);
    });

    testWidgets('release: долгое нажатие ничего не открывает, Talker нет', (
      tester,
    ) async {
      resetTalker();
      DebugLog.debugModeOverride = false;
      addTearDown(() => DebugLog.debugModeOverride = null);

      await openProfile(tester);
      expect(find.byType(DebugLogsEntry), findsOneWidget);
      expect(find.byType(GestureDetector).evaluate().where((e) {
        final w = e.widget as GestureDetector;
        return w.onLongPress != null;
      }), isEmpty);
      await tester.longPress(find.descendant(of: find.byType(DebugLogsEntry), matching: find.text(testProfile.name)));
      await tester.pumpAndSettle();

      expect(find.byType(TalkerScreen), findsNothing);
      expect(AppTalker.isCreated, isFalse);
    });

    testWidgets('«Повторить» есть только у отказов Apple', (tester) async {
      final app = await openProfile(tester);
      app.repository.deleteFailure = const AccountDeletionUnavailableFailure();

      await tapDelete(tester, app);
      await confirmDelete(tester, app);

      expect(find.text(app.l10n.retryAction), findsNothing);
    });

    testWidgets('окно Apple закрыто: сообщения об ошибке нет', (tester) async {
      final app = await openProfile(tester);
      app.repository.deleteFailure = const SocialSignInCancelledFailure();

      await tapDelete(tester, app);
      await confirmDelete(tester, app);

      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.text(app.l10n.errorUnknown), findsNothing);
      expect(find.text(app.l10n.errorAppleConfirmationRetry), findsNothing);
    });

    testWidgets('сообщение об ошибке появляется над «Выйти» и «Удалить аккаунт»', (tester) async {
      final app = await openProfile(tester);
      app.repository.deleteFailure = const AccountDeletionFailedFailure();
      await tapDelete(tester, app);
      await confirmDelete(tester, app);

      expect(
        tester.getBottomLeft(find.text(app.l10n.errorAccountDeletionFailed)).dy,
        lessThan(tester.getTopLeft(find.text(app.l10n.logoutAction)).dy),
      );
    });

    testWidgets('последняя строка прокручивается выше панели', (tester) async {
      tester.view
        ..physicalSize = const Size(320, 568)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final app = await openProfile(tester);
      await tester.drag(find.byType(CustomScrollView).last, const Offset(0, -2000));
      await tester.pumpAndSettle();

      expect(
        tester.getBottomLeft(find.widgetWithText(AppMenuItem, app.l10n.deleteAccountAction)).dy,
        lessThanOrEqualTo(tester.getTopLeft(find.byType(GlassTabBar)).dy),
      );
    });

    testWidgets('у строки «Настройки» нет стрелки', (tester) async {
      await openProfile(tester);

      expect(find.byIcon(Icons.chevron_right), findsNothing);
      expect(find.byIcon(Icons.arrow_forward_ios), findsNothing);
    });
  });

  group('иконки брендов на кнопках', () {
    // Telegram — Font Awesome, Google и Apple — SVG из assets/icons.
    Finder brandIcon(FaIconData icon) => find.byWidgetPredicate(
      (widget) => widget is FaIcon && widget.icon == icon.data,
    );

    Finder svgIcon(String asset) => find.byWidgetPredicate(
      (widget) => widget is BrandSvgIcon && widget.asset == asset,
    );

    testWidgets('вход: Google и Apple рядом с названием', (tester) async {
      final app = await pumpApp(
        tester,
        sessionState: _Session.unauthenticated,
        appleAvailable: true,
      );

      expect(svgIcon(Assets.iconsGoogle), findsOneWidget);
      expect(svgIcon(Assets.iconsApple), findsOneWidget);
      expect(find.text(app.l10n.signInWithGoogle), findsOneWidget);
      expect(find.text(app.l10n.signInWithApple), findsOneWidget);
    });

    testWidgets('Google не настроен: в debug пользователь видит, как запустить', (
      tester,
    ) async {
      final app = await pumpApp(
        tester,
        sessionState: _Session.unauthenticated,
      );
      app.repository.signInFailure = const SocialSignInNotConfiguredFailure();

      await tester.tap(find.text(app.l10n.signInWithGoogle));
      await tester.pumpAndSettle();

      // kDebugMode в тестах включён: показывается подсказка запуска, а не
      // общее «способ недоступен».
      expect(find.text(app.l10n.errorGoogleNotConfigured), findsOneWidget);
      expect(find.text(app.l10n.errorSocialUnavailable), findsNothing);
    });

    testWidgets('Google — цветной логотип без перекраски, Apple — в цвет кнопки', (
      tester,
    ) async {
      await pumpApp(
        tester,
        sessionState: _Session.unauthenticated,
        appleAvailable: true,
      );

      final google = tester.widget<BrandSvgIcon>(svgIcon(Assets.iconsGoogle));
      final apple = tester.widget<BrandSvgIcon>(svgIcon(Assets.iconsApple));

      expect(google.tinted, isFalse, reason: 'правила Google: только цветной G');
      expect(apple.tinted, isTrue, reason: 'в файле Apple белый, а кнопка светлая');
    });

    testWidgets('вход без Apple (Android): иконки Apple нет', (tester) async {
      await pumpApp(tester, sessionState: _Session.unauthenticated);

      expect(svgIcon(Assets.iconsGoogle), findsOneWidget);
      expect(svgIcon(Assets.iconsApple), findsNothing);
    });

    testWidgets('экран входа объясняет, как войти, если занимались в Telegram', (
      tester,
    ) async {
      final app = await pumpApp(
        tester,
        sessionState: _Session.unauthenticated,
      );

      // Входа через Telegram в API нет — вместо кнопки подсказка.
      expect(find.text(app.l10n.loginTelegramHint), findsOneWidget);
      expect(brandIcon(FontAwesomeIcons.telegram), findsNothing);
    });

    testWidgets('предложение привязать Telegram: иконка на кнопке', (
      tester,
    ) async {
      await pumpApp(tester, profile: unlinkedProfile, inviteDone: false);

      expect(brandIcon(FontAwesomeIcons.telegram), findsOneWidget);
    });

    testWidgets('ввод кода: иконка на кнопке «Открыть бота»', (tester) async {
      final app = await pumpApp(
        tester,
        profile: unlinkedProfile,
        inviteDone: false,
      );
      await tester.tap(find.text(app.l10n.telegramLinkAction));
      await tester.pumpAndSettle();

      expect(brandIcon(FontAwesomeIcons.telegram), findsOneWidget);
    });
  });

  group('режим по ролям из /auth/me', () {
    // Профиль, который онбординг отправил бы на Telegram и приглашение: тренер
    // и администратор его проходить не должны.
    UserProfile unfinished(List<String> roles) =>
        unlinkedProfileWithRoles(roles);

    GoRouter routerOf(WidgetTester tester) =>
        GoRouter.of(tester.element(find.byType(Scaffold).first));

    /// У клиента профиль — вкладка нижней панели, на экранах тренера и
    /// администратора — кнопка с текстом.
    Future<void> openProfileFrom(WidgetTester tester, _Harness app) async {
      final tab = find.byIcon(Icons.person_outline_rounded);
      await tester.tap(
        tab.evaluate().isNotEmpty ? tab : find.text(app.l10n.profileOpenAction),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tryDeleteAccount(WidgetTester tester, _Harness app) async {
      app.repository.deleteFailure = const AccountDeletionUnavailableFailure();
      await tester.tap(find.text(app.l10n.deleteAccountAction));
      await tester.pumpAndSettle();
      await tester.tap(find.text(app.l10n.deleteAccountConfirmAction));
      await tester.pumpAndSettle();
    }

    group('client', () {
      testWidgets('клиентский поток: онбординг, затем главный экран', (
        tester,
      ) async {
        await pumpApp(
          tester,
          profile: unfinished(['client']),
          inviteDone: false,
        );

        expect(find.byType(TelegramOfferScreen), findsOneWidget);
        expect(find.byType(TrainerWebOnlyScreen), findsNothing);
        expect(find.byType(AdminWebOnlyScreen), findsNothing);
      });

      testWidgets('онбординг пройден → главный экран', (tester) async {
        await pumpApp(tester, profile: profileWithRoles(['client']));

        expect(find.byType(TrainersScreen), findsOneWidget);
      });

      testWidgets('экраны тренера и администратора клиенту недоступны', (
        tester,
      ) async {
        await pumpApp(tester, profile: profileWithRoles(['client']));

        routerOf(tester).go(RouteNames.trainerWebOnly);
        await tester.pumpAndSettle();
        expect(find.byType(TrainersScreen), findsOneWidget);

        routerOf(tester).go(RouteNames.adminWebOnly);
        await tester.pumpAndSettle();
        expect(find.byType(TrainersScreen), findsOneWidget);
      });

      testWidgets('роли в ответе нет → тоже клиентский поток', (tester) async {
        await pumpApp(tester, profile: testProfile);

        expect(find.byType(TrainersScreen), findsOneWidget);
      });
    });

    group('экраны тренировок: доступ по режиму и онбордингу', () {
      final programPath = RouteNames.trainerProgramPath('trainer-1');

      testWidgets('клиент после онбординга: список → программа тренера', (
        tester,
      ) async {
        await pumpApp(
          tester,
          profile: profileWithRoles(['client']),
          trainers: const [
            LinkedTrainer(trainerId: 'trainer-1', trainerDisplayName: 'Aziz'),
          ],
        );

        await tester.tap(find.text('Aziz'));
        await tester.pumpAndSettle();

        expect(find.byType(ProgramScreen), findsOneWidget);
        expect(routerOf(tester).state.matchedLocation, programPath);

        // Назад — на список.
        routerOf(tester).pop();
        await tester.pumpAndSettle();
        expect(find.byType(TrainersScreen), findsOneWidget);
      });

      testWidgets('клиент напрямую по пути: экран программы открывается', (
        tester,
      ) async {
        await pumpApp(tester, profile: profileWithRoles(['client']));

        routerOf(tester).go(programPath);
        await tester.pumpAndSettle();

        expect(find.byType(ProgramScreen), findsOneWidget);
      });

      testWidgets('онбординг не пройден → путь программы ведёт на следующий шаг', (
        tester,
      ) async {
        await pumpApp(
          tester,
          profile: unfinished(['client']),
          inviteDone: false,
        );
        expect(find.byType(TelegramOfferScreen), findsOneWidget);

        routerOf(tester).go(programPath);
        await tester.pumpAndSettle();

        expect(find.byType(ProgramScreen), findsNothing);
        expect(find.byType(TelegramOfferScreen), findsOneWidget);
      });

      testWidgets('тренер на экран программы не попадает', (tester) async {
        await pumpApp(tester, profile: unfinished(['trainer']));

        routerOf(tester).go(programPath);
        await tester.pumpAndSettle();

        expect(find.byType(ProgramScreen), findsNothing);
        expect(find.byType(TrainerWebOnlyScreen), findsOneWidget);
      });

      testWidgets('администратор на экран программы не попадает', (tester) async {
        await pumpApp(tester, profile: unfinished(['admin']));

        routerOf(tester).go(programPath);
        await tester.pumpAndSettle();

        expect(find.byType(ProgramScreen), findsNothing);
        expect(find.byType(AdminWebOnlyScreen), findsOneWidget);
      });

      testWidgets('клиент: экран отметки без `ProgramCubit` в extra (восстановление, ссылка) ведёт на день', (
        tester,
      ) async {
        await pumpApp(tester, profile: profileWithRoles(['client']));

        routerOf(tester).go(RouteNames.completeDayPath('trainer-1', 'day-1'));
        await tester.pumpAndSettle();

        expect(find.byType(CompleteDayScreen), findsNothing);
        expect(
          routerOf(tester).state.matchedLocation,
          RouteNames.workoutDayPath('trainer-1', 'day-1'),
        );
      });

      testWidgets('тренер и администратор на экран отметки не попадают', (tester) async {
        await pumpApp(tester, profile: unfinished(['trainer']));

        routerOf(tester).go(RouteNames.completeDayPath('trainer-1', 'day-1'));
        await tester.pumpAndSettle();

        expect(find.byType(CompleteDayScreen), findsNothing);
        expect(find.byType(TrainerWebOnlyScreen), findsOneWidget);
      });

      testWidgets('онбординг не пройден → экран отметки ведёт на следующий шаг', (
        tester,
      ) async {
        await pumpApp(tester, profile: unfinished(['client']), inviteDone: false);

        routerOf(tester).go(RouteNames.completeDayPath('trainer-1', 'day-1'));
        await tester.pumpAndSettle();

        expect(find.byType(CompleteDayScreen), findsNothing);
        expect(find.byType(TelegramOfferScreen), findsOneWidget);
      });

      testWidgets('клиент: статистика открывается по пути', (tester) async {
        await pumpApp(tester, profile: profileWithRoles(['client']));

        routerOf(tester).go(RouteNames.progressStatsPath('trainer-1'));
        await tester.pumpAndSettle();

        expect(find.byType(StatsScreen), findsOneWidget);
      });

      testWidgets('тренер и администратор на статистику не попадают', (tester) async {
        await pumpApp(tester, profile: unfinished(['trainer']));

        routerOf(tester).go(RouteNames.progressStatsPath('trainer-1'));
        await tester.pumpAndSettle();

        expect(find.byType(StatsScreen), findsNothing);
        expect(find.byType(TrainerWebOnlyScreen), findsOneWidget);
      });

      testWidgets('онбординг не пройден → статистика ведёт на следующий шаг', (tester) async {
        await pumpApp(tester, profile: unfinished(['client']), inviteDone: false);

        routerOf(tester).go(RouteNames.progressStatsPath('trainer-1'));
        await tester.pumpAndSettle();

        expect(find.byType(StatsScreen), findsNothing);
        expect(find.byType(TelegramOfferScreen), findsOneWidget);
      });

      testWidgets('без сессии настройки ведут на вход', (tester) async {
        await pumpApp(tester, sessionState: _Session.unauthenticated);

        routerOf(tester).go(RouteNames.settings);
        await tester.pumpAndSettle();

        expect(find.byType(SettingsScreen), findsNothing);
        expect(find.byType(LoginScreen), findsOneWidget);
      });

      testWidgets('без сессии статистика ведёт на вход', (tester) async {
        await pumpApp(tester, sessionState: _Session.unauthenticated);

        routerOf(tester).go(RouteNames.progressStatsPath('trainer-1'));
        await tester.pumpAndSettle();

        expect(find.byType(StatsScreen), findsNothing);
        expect(find.byType(LoginScreen), findsOneWidget);
      });

      testWidgets('без сессии путь программы ведёт на вход', (tester) async {
        await pumpApp(tester, sessionState: _Session.unauthenticated);

        routerOf(tester).go(programPath);
        await tester.pumpAndSettle();

        expect(find.byType(ProgramScreen), findsNothing);
        expect(find.byType(LoginScreen), findsOneWidget);
      });
    });

    group('client + trainer', () {
      testWidgets('пока клиентский поток, экрана тренера нет', (tester) async {
        final app = await pumpApp(
          tester,
          profile: unfinished(['client', 'trainer']),
          inviteDone: false,
        );

        expect(find.byType(TelegramOfferScreen), findsOneWidget);
        expect(find.byType(TrainerWebOnlyScreen), findsNothing);
        expect(app.repository.trainersCalls, 1);
      });

      testWidgets('главный экран клиента, переключателя режимов нет', (
        tester,
      ) async {
        final app = await pumpApp(
          tester,
          profile: profileWithRoles(['client', 'trainer']),
        );

        expect(find.byType(TrainersScreen), findsOneWidget);
        expect(find.text(app.l10n.trainerOpenDashboardAction), findsNothing);
      });
    });

    group('trainer', () {
      testWidgets('настройки доступны: значок на экране и прямой путь, назад — на экран роли', (
        tester,
      ) async {
        final app = await pumpApp(tester, profile: profileWithRoles(['trainer']));

        await tester.tap(find.byTooltip(app.l10n.settingsOpenAction));
        await tester.pumpAndSettle();
        expect(find.byType(SettingsScreen), findsOneWidget);

        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(find.byType(TrainerWebOnlyScreen), findsOneWidget);

        routerOf(tester).go(RouteNames.accountSettings);
        await tester.pumpAndSettle();
        expect(find.byType(SettingsScreen), findsOneWidget);
      });

      testWidgets('экран «пока в веб-кабинете» вместо онбординга', (
        tester,
      ) async {
        final app = await pumpApp(
          tester,
          profile: unfinished(['trainer']),
          inviteDone: false,
        );

        expect(find.byType(TrainerWebOnlyScreen), findsOneWidget);
        expect(find.text(app.l10n.trainerWebOnlyTitle), findsOneWidget);
        expect(find.byType(TelegramOfferScreen), findsNothing);
        expect(find.byType(InviteScreen), findsNothing);
        expect(find.byType(TrainersScreen), findsNothing);
        expect(app.repository.trainersCalls, 0);
      });

      testWidgets('русский текст экрана', (tester) async {
        final app = await pumpApp(
          tester,
          locale: const Locale('ru'),
          profile: profileWithRoles(['trainer']),
        );

        expect(
          find.text('Тренерские инструменты пока в веб-кабинете'),
          findsOneWidget,
        );
        expect(app.l10n.trainerOpenDashboardAction, 'Открыть дашборд');
      });

      testWidgets('главный и чужие экраны ведут обратно на экран тренера', (
        tester,
      ) async {
        await pumpApp(tester, profile: profileWithRoles(['trainer']));

        for (final route in [
          RouteNames.home,
          RouteNames.telegramOffer,
          RouteNames.invite,
          RouteNames.adminWebOnly,
        ]) {
          routerOf(tester).go(route);
          await tester.pumpAndSettle();
          expect(
            find.byType(TrainerWebOnlyScreen),
            findsOneWidget,
            reason: route,
          );
        }
      });

      testWidgets('«Открыть дашборд» открывает адрес из конфига', (
        tester,
      ) async {
        final app = await pumpApp(
          tester,
          profile: profileWithRoles(['trainer']),
        );

        await tester.tap(find.text(app.l10n.trainerOpenDashboardAction));
        await tester.pumpAndSettle();

        expect(app.launcher.opened, [Uri.parse('https://dashboard.test/trainer')]);
      });

      testWidgets('адрес из config/stage.json: кнопка активна и открывает его', (
        tester,
      ) async {
        final stage =
            jsonDecode(File('config/stage.json').readAsStringSync())
                as Map<String, dynamic>;
        final url = stage['DASHBOARD_URL'] as String;
        final app = await pumpApp(
          tester,
          profile: profileWithRoles(['trainer']),
          dashboardUrl: url,
        );

        final button = tester.widget<AppButton>(
          find.widgetWithText(AppButton, app.l10n.trainerOpenDashboardAction),
        );
        expect(button.onPressed, isNotNull);

        await tester.tap(find.text(app.l10n.trainerOpenDashboardAction));
        await tester.pumpAndSettle();
        expect(app.launcher.opened, [Uri.parse(url)]);
      });

      testWidgets('браузер не открылся — сообщение об ошибке', (tester) async {
        final app = await pumpApp(
          tester,
          profile: profileWithRoles(['trainer']),
        );
        app.launcher.result = false;

        await tester.tap(find.text(app.l10n.trainerOpenDashboardAction));
        await tester.pumpAndSettle();

        expect(find.text(app.l10n.errorOpenDashboard), findsOneWidget);
      });

      testWidgets('адрес — плейсхолдер: кнопка неактивна, ничего не открывается', (
        tester,
      ) async {
        final app = await pumpApp(
          tester,
          profile: profileWithRoles(['trainer']),
          dashboardUrl: 'YOUR_DASHBOARD_URL',
        );

        final button = tester.widget<AppButton>(
          find.widgetWithText(AppButton, app.l10n.trainerOpenDashboardAction),
        );
        expect(button.onPressed, isNull);
        expect(app.launcher.opened, isEmpty);
      });

      testWidgets('профиль с выходом', (tester) async {
        final app = await pumpApp(
          tester,
          profile: profileWithRoles(['trainer']),
        );
        await openProfileFrom(tester, app);

        expect(find.byType(ProfileScreen), findsOneWidget);
        await tester.tap(find.text(app.l10n.logoutAction));
        await tester.pumpAndSettle();
        await tester.tap(find.text(app.l10n.logoutAction).last);
        await tester.pumpAndSettle();

        expect(app.repository.logoutCalls, 1);
        expect(find.byType(LoginScreen), findsOneWidget);
      });

      testWidgets('удаление: 409 → «обратитесь в поддержку», сессия цела', (
        tester,
      ) async {
        final app = await pumpApp(
          tester,
          profile: profileWithRoles(['trainer']),
        );
        await openProfileFrom(tester, app);

        await tryDeleteAccount(tester, app);

        expect(app.repository.deleteCalls, [false]);
        expect(find.text(app.l10n.errorAccountDeletionUnavailable), findsOneWidget);
        expect(app.l10n.errorAccountDeletionUnavailable, contains('contact support'));
        expect(find.byType(ProfileScreen), findsOneWidget);
        expect(find.byType(LoginScreen), findsNothing);
      });

      testWidgets('русский текст отказа в удалении', (tester) async {
        final app = await pumpApp(
          tester,
          locale: const Locale('ru'),
          profile: profileWithRoles(['trainer']),
        );
        await openProfileFrom(tester, app);

        await tryDeleteAccount(tester, app);

        expect(find.textContaining('Обратитесь в поддержку'), findsOneWidget);
      });
    });

    group('admin', () {
      testWidgets('настройки доступны: значок на экране и прямой путь, назад — на экран роли', (
        tester,
      ) async {
        final app = await pumpApp(tester, profile: profileWithRoles(['admin']));

        await tester.tap(find.byTooltip(app.l10n.settingsOpenAction));
        await tester.pumpAndSettle();
        expect(find.byType(SettingsScreen), findsOneWidget);

        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(find.byType(AdminWebOnlyScreen), findsOneWidget);

        routerOf(tester).go(RouteNames.accountSettings);
        await tester.pumpAndSettle();
        expect(find.byType(SettingsScreen), findsOneWidget);
      });

      testWidgets('экран «только в веб-кабинете» вместо онбординга', (
        tester,
      ) async {
        final app = await pumpApp(
          tester,
          profile: unfinished(['admin']),
          inviteDone: false,
        );

        expect(find.byType(AdminWebOnlyScreen), findsOneWidget);
        expect(find.text(app.l10n.adminWebOnlyTitle), findsOneWidget);
        expect(find.byType(TelegramOfferScreen), findsNothing);
        expect(find.byType(InviteScreen), findsNothing);
        expect(find.byType(TrainersScreen), findsNothing);
        expect(app.repository.trainersCalls, 0);
      });

      testWidgets('русский текст экрана', (tester) async {
        await pumpApp(
          tester,
          locale: const Locale('ru'),
          profile: profileWithRoles(['admin']),
        );

        expect(
          find.text('Администрирование доступно только в веб-кабинете'),
          findsOneWidget,
        );
      });

      testWidgets('кнопки дашборда у администратора нет', (tester) async {
        final app = await pumpApp(
          tester,
          profile: profileWithRoles(['admin']),
        );

        expect(find.text(app.l10n.trainerOpenDashboardAction), findsNothing);
      });

      testWidgets('другие экраны ведут обратно на экран администратора', (
        tester,
      ) async {
        await pumpApp(tester, profile: profileWithRoles(['admin']));

        for (final route in [
          RouteNames.home,
          RouteNames.invite,
          RouteNames.trainerWebOnly,
        ]) {
          routerOf(tester).go(route);
          await tester.pumpAndSettle();
          expect(
            find.byType(AdminWebOnlyScreen),
            findsOneWidget,
            reason: route,
          );
        }
      });

      testWidgets('«Выйти» на самом экране', (tester) async {
        final app = await pumpApp(
          tester,
          profile: profileWithRoles(['admin']),
        );

        await tester.tap(find.text(app.l10n.logoutAction));
        await tester.pumpAndSettle();

        expect(app.repository.logoutCalls, 1);
        expect(find.byType(LoginScreen), findsOneWidget);
      });

      testWidgets('удаление: 409 → «обратитесь в поддержку»', (tester) async {
        final app = await pumpApp(
          tester,
          profile: profileWithRoles(['admin']),
        );
        await openProfileFrom(tester, app);

        await tryDeleteAccount(tester, app);

        expect(find.text(app.l10n.errorAccountDeletionUnavailable), findsOneWidget);
        expect(find.byType(ProfileScreen), findsOneWidget);
      });
    });

    testWidgets('вход тренера: режим берётся из ролей, а не из входа', (
      tester,
    ) async {
      final app = await pumpApp(
        tester,
        sessionState: _Session.unauthenticated,
        profile: unfinished(['trainer']),
        inviteDone: false,
      );
      expect(find.byType(LoginScreen), findsOneWidget);

      await tester.tap(find.text(app.l10n.signInWithGoogle));
      await tester.pumpAndSettle();

      expect(find.byType(TrainerWebOnlyScreen), findsOneWidget);
      expect(find.byType(TelegramOfferScreen), findsNothing);
    });
  });

  group('порядок после входа: Telegram → приглашение', () {
    testWidgets('пропуск Telegram ведёт к приглашению', (tester) async {
      final app = await pumpApp(
        tester,
        profile: unlinkedProfile,
        inviteDone: false,
      );

      await tester.tap(find.text(app.l10n.telegramSkipAction));
      await tester.pumpAndSettle();

      expect(find.byType(InviteScreen), findsOneWidget);
    });

    testWidgets('код Telegram: привязка → профиль заново → приглашение', (
      tester,
    ) async {
      final app = await pumpApp(
        tester,
        profile: unlinkedProfile,
        inviteDone: false,
      );

      await tester.tap(find.text(app.l10n.telegramLinkAction));
      await tester.pumpAndSettle();
      expect(find.byType(TelegramCodeScreen), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'ABCD1234');
      await tester.pump();
      await tester.tap(find.text(app.l10n.continueAction));
      await tester.pumpAndSettle();

      expect(app.repository.linkedCodes, ['ABCD1234']);
      expect(find.byType(InviteScreen), findsOneWidget);
    });

    testWidgets('приглашение принято → главный экран', (tester) async {
      final app = await pumpApp(tester, inviteDone: false);

      await tester.enterText(find.byType(TextField), 'inv_abc123');
      await tester.pump();
      await tester.tap(find.text(app.l10n.inviteAcceptAction));
      await tester.pumpAndSettle();

      expect(app.repository.acceptedInvites, ['inv_abc123']);
      expect(find.byType(TrainersScreen), findsOneWidget);
    });

    testWidgets('приглашение можно отложить', (tester) async {
      final app = await pumpApp(tester, inviteDone: false);

      await tester.tap(find.text(app.l10n.inviteSkipAction));
      await tester.pumpAndSettle();

      expect(find.byType(TrainersScreen), findsOneWidget);
    });
  });

  group('код Telegram одноразовый', () {
    /// Открывает экран ввода кода (профиль без Telegram → предложение → код).
    Future<_Harness> openCodeScreen(
      WidgetTester tester, {
      String botName = 'mentorix_test_bot',
    }) async {
      final app = await pumpApp(
        tester,
        profile: unlinkedProfile,
        inviteDone: false,
        botName: botName,
      );
      await tester.tap(find.text(app.l10n.telegramLinkAction));
      await tester.pumpAndSettle();
      expect(find.byType(TelegramCodeScreen), findsOneWidget);
      return app;
    }

    Future<void> submitCode(WidgetTester tester, _Harness app) async {
      await tester.enterText(find.byType(TextField), 'ABCD1234');
      await tester.pump();
      await tester.tap(find.text(app.l10n.continueAction));
      await tester.pumpAndSettle();
    }

    String fieldText(WidgetTester tester) =>
        tester.widget<TextField>(find.byType(TextField)).controller!.text;

    // Сервер ответил на код — он потрачен: поле очищается, подсказка + кнопка.
    final spent = <String, AuthFailure>{
      '400 — неверный, просрочен или использован':
          const TelegramCodeInvalidFailure(),
      '404 — учётной записи больше нет': const AccountNotFoundFailure(),
      '409 — нельзя объединить': const TelegramLinkConflictFailure(),
      '409 — уже привязан другой Telegram': const TelegramAlreadyLinkedFailure(),
      '503 — привязка недоступна': const ServerUnavailableFailure(),
      '5xx — прочая ошибка сервера': const UnknownFailure(),
    };

    for (final entry in spent.entries) {
      testWidgets('${entry.key}: поле очищено, подсказка и кнопка', (
        tester,
      ) async {
        final app = await openCodeScreen(tester);
        app.repository.linkFailure = entry.value;

        await submitCode(tester, app);

        expect(app.repository.linkedCodes, ['ABCD1234']);
        expect(fieldText(tester), isEmpty, reason: 'код потрачен');
        expect(find.text(app.l10n.telegramCodeSpentHint), findsOneWidget);
        expect(find.text(app.l10n.telegramOpenBotAction), findsOneWidget);
        expect(
          tester
              .widget<AppButton>(
                find.widgetWithText(
                  AppButton,
                  app.l10n.telegramOpenBotAction,
                ),
              )
              .onPressed,
          isNotNull,
        );
      });
    }

    // Два вида 409 различаются кодом, а не текстом, и у каждого свой
    // локализованный текст; текст бэкенда не показывается.
    testWidgets('409 telegram_link_conflict: свой текст и подсказка', (
      tester,
    ) async {
      final app = await openCodeScreen(tester);
      app.repository.linkFailure = const TelegramLinkConflictFailure();

      await submitCode(tester, app);

      expect(find.text(app.l10n.errorTelegramConflict), findsOneWidget);
      expect(find.text(app.l10n.errorTelegramAlreadyLinked), findsNothing);
      expect(find.text(app.l10n.telegramCodeSpentHint), findsOneWidget);
      expect(fieldText(tester), isEmpty);
    });

    testWidgets('409 telegram_already_linked: свой текст и подсказка', (
      tester,
    ) async {
      final app = await openCodeScreen(tester);
      app.repository.linkFailure = const TelegramAlreadyLinkedFailure();

      await submitCode(tester, app);

      expect(find.text(app.l10n.errorTelegramAlreadyLinked), findsOneWidget);
      expect(find.text(app.l10n.errorTelegramConflict), findsNothing);
      expect(find.text(app.l10n.telegramCodeSpentHint), findsOneWidget);
    });

    // Код ещё действует: поле остаётся, подсказки «получите новый» нет.
    final alive = <String, AuthFailure>{
      '429 — слишком много попыток': const TooManyRequestsFailure(),
      '401 — сессия закончилась': const SessionExpiredFailure(),
      'нет связи — ответа сервера не было': const NetworkFailure(),
    };

    for (final entry in alive.entries) {
      testWidgets('${entry.key}: поле не очищается', (tester) async {
        final app = await openCodeScreen(tester);
        app.repository.linkFailure = entry.value;

        await submitCode(tester, app);

        expect(fieldText(tester), 'ABCD1234', reason: 'код ещё действует');
        expect(find.text(app.l10n.telegramCodeSpentHint), findsNothing);
      });
    }

    testWidgets('429: ошибка в снекбаре, повтор не отправляется сам', (
      tester,
    ) async {
      final app = await openCodeScreen(tester);
      app.repository.linkFailure = const TooManyRequestsFailure();

      await submitCode(tester, app);

      expect(find.text(app.l10n.errorTooManyRequests), findsOneWidget);
      expect(app.repository.linkedCodes, hasLength(1));
    });

    testWidgets('подсказка исчезает, когда вводят новый код', (tester) async {
      final app = await openCodeScreen(tester);
      app.repository.linkFailure = const TelegramCodeInvalidFailure();
      await submitCode(tester, app);
      expect(find.text(app.l10n.telegramCodeSpentHint), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'N');
      await tester.pump();

      expect(find.text(app.l10n.telegramCodeSpentHint), findsNothing);
    });

    testWidgets('«Открыть бота» открывает https://t.me/<bot>?start=link', (
      tester,
    ) async {
      final app = await openCodeScreen(tester);

      await tester.tap(find.text(app.l10n.telegramOpenBotAction));
      await tester.pumpAndSettle();

      expect(app.launcher.opened.single.toString(),
          'https://t.me/mentorix_test_bot?start=link');
    });

    testWidgets('бот не открылся — сообщение об ошибке', (tester) async {
      final app = await openCodeScreen(tester);
      app.launcher.result = false;

      await tester.tap(find.text(app.l10n.telegramOpenBotAction));
      await tester.pumpAndSettle();

      expect(find.text(app.l10n.errorOpenTelegram), findsOneWidget);
    });

    testWidgets('имя бота — плейсхолдер: кнопка неактивна', (tester) async {
      final app = await openCodeScreen(
        tester,
        botName: TelegramConfig.botNamePlaceholder,
      );

      final button = tester.widget<AppButton>(
        find.widgetWithText(AppButton, app.l10n.telegramOpenBotAction),
      );

      expect(button.onPressed, isNull);
      expect(app.launcher.opened, isEmpty);
    });

    testWidgets('на экране три шага инструкции', (tester) async {
      final app = await openCodeScreen(tester);

      expect(find.text(app.l10n.telegramStep1), findsOneWidget);
      expect(find.text(app.l10n.telegramStep2), findsOneWidget);
      expect(find.text(app.l10n.telegramStep3), findsOneWidget);
    });
  });

  group('оболочка с нижней панелью', () {
    const secondTrainer = LinkedTrainer(
      trainerId: 'trainer-2',
      trainerDisplayName: 'Second Coach',
    );

    GoRouter routerOf(WidgetTester tester) =>
        GoRouter.of(tester.element(find.byType(Scaffold).first));

    // У выбранной вкладки пакет рисует иконку дважды (обычную и подсвеченную).
    Future<void> tapTab(WidgetTester tester, IconData icon) async {
      await tester.tap(find.byIcon(icon).first);
      await tester.pumpAndSettle();
    }

    final workouts = Icons.fitness_center_rounded;
    final progress = Icons.insights_rounded;
    final profileTab = Icons.person_outline_rounded;

    testWidgets('клиент: три вкладки, подписи для VoiceOver', (tester) async {
      final handle = tester.ensureSemantics();
      final app = await pumpApp(tester, trainers: const [testTrainer]);

      expect(find.byType(GlassTabBar), findsOneWidget);
      expect(find.byIcon(workouts), findsWidgets);
      expect(find.byIcon(progress), findsWidgets);
      expect(find.byIcon(profileTab), findsWidgets);
      expect(find.bySemanticsLabel(app.l10n.navWorkouts), findsWidgets);
      expect(find.bySemanticsLabel(app.l10n.navProgress), findsWidgets);
      expect(find.bySemanticsLabel(app.l10n.navProfile), findsWidgets);
      handle.dispose();
    });

    testWidgets('подписи вкладок по-русски', (tester) async {
      final app = await pumpApp(
        tester,
        locale: const Locale('ru'),
        trainers: const [testTrainer],
      );

      expect(app.l10n.navWorkouts, 'Тренировки');
      expect(app.l10n.navProgress, 'Прогресс');
      expect(app.l10n.navProfile, 'Профиль');
    });

    testWidgets('v1.0: пять вкладок с подписями, «Сегодня» — корень, Арена — табло', (tester) async {
      final app = await pumpApp(
        tester,
        trainers: const [testTrainer],
        flags: const FeatureFlags(),
      );

      expect(find.byType(TodayScreen), findsOneWidget);
      for (final label in [
        app.l10n.navToday,
        app.l10n.navWorkouts,
        app.l10n.navArena,
        app.l10n.navProgress,
        app.l10n.navProfile,
      ]) {
        expect(find.text(label), findsWidgets, reason: label);
      }

      await tapTab(tester, Icons.fitness_center_rounded);
      expect(find.byType(TrainersScreen), findsOneWidget);
      expect(find.text(app.l10n.trainersAddByCode), findsOneWidget);

      await tapTab(tester, Icons.emoji_events_outlined);
      expect(routerOf(tester).state.matchedLocation, RouteNames.arena);
      expect(find.byType(ArenaScreen), findsOneWidget);
    });

    testWidgets('тренер и администратор: панели нет', (tester) async {
      await pumpApp(tester, profile: unlinkedProfileWithRoles(['trainer']));
      expect(find.byType(GlassTabBar), findsNothing);
      expect(find.byType(TrainerWebOnlyScreen), findsOneWidget);
    });

    testWidgets('администратор: панели нет', (tester) async {
      await pumpApp(tester, profile: unlinkedProfileWithRoles(['admin']));
      expect(find.byType(GlassTabBar), findsNothing);
      expect(find.byType(AdminWebOnlyScreen), findsOneWidget);
    });

    testWidgets('профиль и настройки тренера — /account/..., без панели, с «назад»', (tester) async {
      await pumpApp(tester, profile: unlinkedProfileWithRoles(['trainer']));

      routerOf(tester).go(RouteNames.accountProfile);
      await tester.pumpAndSettle();
      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.byType(GlassTabBar), findsNothing);

      routerOf(tester).go(RouteNames.accountSettings);
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(find.byType(GlassTabBar), findsNothing);
    });

    testWidgets('клиенту /account/... недоступен', (tester) async {
      await pumpApp(tester, trainers: const [testTrainer]);

      routerOf(tester).go(RouteNames.accountProfile);
      await tester.pumpAndSettle();

      expect(find.byType(ProfileScreen), findsNothing);
      expect(find.byType(TrainersScreen), findsOneWidget);
    });

    testWidgets('вкладки переключают экраны: Прогресс (один тренер — сразу статистика), Профиль', (
      tester,
    ) async {
      await pumpApp(tester, trainers: const [testTrainer]);
      expect(find.byType(TrainersScreen), findsOneWidget);

      await tapTab(tester, progress);
      expect(find.byType(StatsScreen), findsOneWidget);
      // Корень вкладки: возвращаться некуда.
      expect(find.byType(BackButton), findsNothing);

      await tapTab(tester, profileTab);
      expect(find.byType(ProfileScreen), findsOneWidget);

      await tapTab(tester, workouts);
      expect(find.byType(TrainersScreen), findsOneWidget);
    });

    testWidgets('Прогресс при нескольких тренерах: список, статистика поверх него с «назад»', (
      tester,
    ) async {
      await pumpApp(tester, trainers: const [testTrainer, secondTrainer]);

      await tapTab(tester, progress);
      expect(find.byType(StatsScreen), findsNothing);
      expect(find.text(secondTrainer.trainerDisplayName), findsOneWidget);

      await tester.tap(find.text(secondTrainer.trainerDisplayName));
      await tester.pumpAndSettle();
      expect(find.byType(StatsScreen), findsOneWidget);
      expect(find.byType(BackButton), findsOneWidget);
      expect(find.byType(GlassTabBar), findsNothing);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(StatsScreen), findsNothing);
      expect(find.text(secondTrainer.trainerDisplayName), findsOneWidget);
    });

    testWidgets('Прогресс без тренеров: пояснение и приглашение', (tester) async {
      final app = await pumpApp(tester, inviteDone: true);

      await tapTab(tester, progress);

      expect(find.text(app.l10n.trainersEmptyTitle), findsOneWidget);
      expect(find.byType(StatsScreen), findsNothing);
    });

    testWidgets('программа — поверх вкладок: одно «Назад» возвращает на свою вкладку', (
      tester,
    ) async {
      await pumpApp(tester, trainers: const [testTrainer]);

      await tester.tap(find.text(testTrainer.trainerDisplayName));
      await tester.pumpAndSettle();
      expect(find.byType(ProgramScreen), findsOneWidget);
      expect(find.byType(GlassTabBar), findsNothing);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(TrainersScreen), findsOneWidget);
      expect(find.byType(GlassTabBar), findsOneWidget);
    });

    testWidgets('«Сегодня» → тренировка → «Назад» → снова «Сегодня»', (tester) async {
      await pumpApp(
        tester,
        trainers: const [testTrainer],
        flags: const FeatureFlags(),
      );
      final today = tester.element(find.byType(TodayScreen));

      CalendarNavigation.openWorkoutDay(
        today,
        trainerId: testTrainer.trainerId,
        dayKey: 'day-1',
      );
      await tester.pumpAndSettle();
      expect(find.byType(DayScreen), findsOneWidget);
      expect(find.byType(GlassTabBar), findsNothing);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(DayScreen), findsNothing);
      expect(find.byType(TodayScreen), findsOneWidget);
      expect(find.byType(TrainersScreen), findsNothing);
    });

    testWidgets('кольцо «день ↔ рейтинг» стек не копит', (tester) async {
      final app = await pumpApp(
        tester,
        trainers: const [testTrainer],
        flags: const FeatureFlags(),
      );
      final router = app.router;
      final day = RouteNames.workoutDayPath(testTrainer.trainerId, 'day-1');
      final board = RouteNames.arenaLeaderboardPath('board-1');

      for (final path in [day, board, day, board]) {
        router.openDetail(path);
        await tester.pumpAndSettle();
        expect(router.state.uri.path, path);
      }

      // Под рейтингом — день, под днём — «Сегодня», и больше ничего.
      router.pop();
      await tester.pumpAndSettle();
      expect(router.state.uri.path, day);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.byType(TodayScreen), findsOneWidget);
      expect(router.canPop(), isFalse);
    });

    testWidgets('повторное нажатие на текущую вкладку возвращает на её корень', (tester) async {
      final app = await pumpApp(tester, trainers: const [testTrainer]);
      await tapTab(tester, profileTab);
      await tester.tap(find.text(app.l10n.settingsOpenAction));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);

      await tapTab(tester, profileTab);

      expect(find.byType(SettingsScreen), findsNothing);
      expect(find.byType(ProfileScreen), findsOneWidget);
    });

    testWidgets('«Настройки» внутри вкладки «Профиль»: панель видна', (tester) async {
      final app = await pumpApp(tester, trainers: const [testTrainer]);
      await tapTab(tester, profileTab);

      await tester.tap(find.text(app.l10n.settingsOpenAction));
      await tester.pumpAndSettle();

      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(find.byType(GlassTabBar), findsOneWidget);
    });

    testWidgets('привязка Telegram — поверх оболочки, без панели', (tester) async {
      final app = await pumpApp(
        tester,
        profile: unlinkedProfile,
        trainers: const [testTrainer],
        stored: {StorageKeys.onboardingTelegramOfferDone(unlinkedProfile.userId): true},
      );
      await tapTab(tester, profileTab);

      await tester.tap(
        find.text(app.l10n.profileTelegramLinkAction),
      );
      await tester.pumpAndSettle();

      expect(find.byType(TelegramCodeScreen), findsOneWidget);
      expect(find.byType(GlassTabBar), findsNothing);
    });

    testWidgets(
      'день поверх вкладок: без панели, кнопка отметки внизу; «назад» из отметки — снова день',
      (tester) async {
        final workoutRepository = FakeWorkoutRepository()
          ..programResult = stageProgram();
        final app = await pumpApp(tester, trainers: const [testTrainer]);
        GetIt.I
          ..unregister<ProgramCubit>()
          ..registerFactoryParam<ProgramCubit, String, void>(
            (trainerId, _) => ProgramCubit(trainerId, workoutRepository),
          )
          ..registerFactoryParam<CompletionCubit, ProgramCubit, String>(
            (program, dayKey) => CompletionCubit(
              program: program,
              dayKey: dayKey,
              completeDay: CompleteWorkoutDay(workoutRepository),
            ),
          );

        routerOf(tester).go(RouteNames.workoutDayPath('aziz', 'day-1'));
        await tester.pumpAndSettle();

        expect(find.byType(DayScreen), findsOneWidget);
        expect(find.byType(GlassTabBar), findsNothing);
        final button = find.widgetWithText(AppButton, app.l10n.dayCompleteAction);

        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(find.byType(CompleteDayScreen), findsOneWidget);
        expect(find.byType(GlassTabBar), findsNothing);

        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(find.byType(CompleteDayScreen), findsNothing);
        expect(find.byType(DayScreen), findsOneWidget);
      },
    );

    group('уведомления на экране дня', () {
      Future<(_Harness, FakeWorkoutRepository)> openDay(
        WidgetTester tester, {
        Set<String> completed = const {},
      }) async {
        final workoutRepository = FakeWorkoutRepository()
          ..programResult = stageProgram(completed: completed);
        final app = await pumpApp(tester, trainers: const [testTrainer]);
        GetIt.I
          ..unregister<ProgramCubit>()
          ..registerFactoryParam<ProgramCubit, String, void>(
            (trainerId, _) => ProgramCubit(trainerId, workoutRepository),
          );
        routerOf(tester).go(RouteNames.workoutDayPath('aziz', 'day-1'));
        await tester.pumpAndSettle();
        return (app, workoutRepository);
      }

      /// Обновление не удалось → уведомление об ошибке.
      Future<void> failRefresh(WidgetTester tester, FakeWorkoutRepository repo) async {
        repo.programFailure = const WorkoutNetworkFailure();
        await tester.fling(find.byType(Scrollable).first, const Offset(0, 300), 1000);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();
      }

      testWidgets('с закреплённой кнопкой: уведомление над «Отметить выполненной»', (tester) async {
        final (app, repo) = await openDay(tester);
        final button = find.widgetWithText(AppButton, app.l10n.dayCompleteAction);
        expect(button, findsOneWidget);

        await failRefresh(tester, repo);

        // Текст уведомления — видимая часть: сам `SnackBar` включает внешний отступ.
        final message = find.text(app.l10n.errorNetwork);
        expect(find.byType(SnackBar), findsOneWidget);
        expect(message, findsOneWidget);
        expect(
          tester.getRect(message).bottom,
          lessThanOrEqualTo(tester.getRect(button).top),
          reason: 'уведомление не перекрывает кнопку',
        );
      });

      testWidgets('без кнопки (день выполнен): уведомление внизу экрана, видно целиком', (
        tester,
      ) async {
        final (app, repo) = await openDay(tester, completed: {'day-1'});
        expect(find.byType(DayCompleteBar), findsNothing);

        await failRefresh(tester, repo);

        final message = find.text(app.l10n.errorNetwork);
        expect(message, findsOneWidget);
        expect(
          tester.getRect(message).bottom,
          lessThanOrEqualTo(tester.view.physicalSize.height),
        );
      });
    });

    testWidgets('профиль не обрезается: 320 px, шрифт ×2, панель не перекрывает строки', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(320, 568)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      await pumpApp(tester, locale: const Locale('ru'), trainers: const [testTrainer]);

      await tapTab(tester, profileTab);
      await tester.dragUntilVisible(
        find.text('Удалить аккаунт'),
        find.byType(CustomScrollView),
        const Offset(0, -100),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      // Конец прокрутки: последняя кнопка выше панели.
      final bottom = tester.getRect(find.text('Удалить аккаунт')).bottom;
      expect(bottom, lessThanOrEqualTo(tester.getTopLeft(find.byType(GlassTabBar)).dy));
    });
  });

  group('данные обновляются сами', () {
    Map<String, TrainerSummary> summary({required int completed, required int day}) => {
      testTrainer.trainerId: TrainerSummary(
        trainerId: testTrainer.trainerId,
        status: ProgramSummaryStatus.available,
        program: ProgramSummary(
          programId: 'p1',
          name: 'Strength',
          nameRu: 'Сила',
          totalTrainingDays: 12,
          completedDays: completed,
          nextDay: NextProgramDay(weekNumber: 1, dayNumber: day, dayKey: 'day-$day'),
        ),
      ),
    };

    /// Тихое обновление ничего не анимирует: ждём ответа двойников сервера.
    Future<void> settleData(WidgetTester tester) async {
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
    }

    Future<_Harness> pumpToday(WidgetTester tester) async {
      final app = await pumpApp(
        tester,
        trainers: const [testTrainer],
        flags: const FeatureFlags(),
      );
      app.summaries.result = summary(completed: 0, day: 1);
      workoutChanges.add(null);
      await settleData(tester);
      return app;
    }

    NextWorkout nextOf(WidgetTester tester) => tester
        .element(find.byType(TodayScreen, skipOffstage: false))
        .read<NextWorkoutCubit>()
        .state
        .data!
        .single;

    testWidgets('день отметили поверх «Сегодня» — на ней сразу следующий', (tester) async {
      final app = await pumpToday(tester);
      expect(nextOf(tester).dayNumber, 1);

      app.router.openDetail(
        RouteNames.workoutDayPath(testTrainer.trainerId, 'day-1'),
      );
      await tester.pumpAndSettle();
      app.summaries.result = summary(completed: 1, day: 2);
      workoutChanges.add(null);
      await settleData(tester);
      app.router.pop();
      await tester.pumpAndSettle();

      expect(find.byType(TodayScreen), findsOneWidget);
      expect(nextOf(tester).dayNumber, 2);
      expect(nextOf(tester).completedDays, 1);
    });

    testWidgets('вернулись в приложение (отметили в боте) — «Сегодня» перечитана', (tester) async {
      final app = await pumpToday(tester);
      app.summaries.result = summary(completed: 1, day: 2);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await settleData(tester);

      expect(nextOf(tester).dayNumber, 2);
    });

    testWidgets('без сети само обновление молчит, а «потянуть» — сообщает', (tester) async {
      final app = await pumpToday(tester);
      app.summaries.failure = const WorkoutNetworkFailure();

      workoutChanges.add(null);
      await settleData(tester);
      expect(find.byType(SnackBar), findsNothing);
      expect(nextOf(tester).dayNumber, 1);

      await tester.fling(find.byType(CustomScrollView).first, const Offset(0, 400), 1000);
      await settleData(tester);
      expect(find.text(app.l10n.todayErrorNetwork), findsOneWidget);
      expect(nextOf(tester).dayNumber, 1, reason: 'прежние данные на месте');
    });

    testWidgets('«Тренировки»: прогресс перечитывается, хотя список тренеров тот же', (tester) async {
      final app = await pumpToday(tester);
      await tester.tap(find.byIcon(Icons.fitness_center_rounded).first);
      await tester.pumpAndSettle();
      TrainerSummary? shown() => tester
          .element(find.byType(TrainersScreen))
          .read<TrainerSummariesCubit>()
          .state
          .of(testTrainer.trainerId);
      expect(shown()?.program?.completedDays, 0);

      app.summaries.result = summary(completed: 5, day: 6);
      await tester.fling(
        find.descendant(
          of: find.byType(TrainersScreen),
          matching: find.byType(CustomScrollView),
        ),
        const Offset(0, 400),
        1000,
      );
      await settleData(tester);
      expect(shown()?.program?.completedDays, 5);

      app.summaries.result = summary(completed: 6, day: 7);
      workoutChanges.add(null);
      await settleData(tester);
      expect(shown()?.program?.completedDays, 6);
    });
  });

  group('имя: «Как вас зовут?»', () {
    UserProfile nameless({
      bool telegramLinked = true,
      List<String> roles = const [],
    }) => UserProfile(
      userId: 'user-1',
      email: 'user@example.com',
      name: '',
      telegramLinked: telegramLinked,
      roles: roles,
    );

    Finder field() => find.byType(TextField);
    Finder continueButton(_Harness app) =>
        find.widgetWithText(AppButton, app.l10n.continueAction);

    GoRouter routerOf(WidgetTester tester) =>
        GoRouter.of(tester.element(find.byType(Scaffold).first));

    testWidgets('клиент с пустым именем после входа: экран имени, «назад» нет', (tester) async {
      final app = await pumpApp(tester, profile: nameless(), trainers: const [testTrainer]);

      expect(find.byType(NameScreen), findsOneWidget);
      expect(find.text(app.l10n.nameTitle), findsOneWidget);
      expect(find.byType(BackButton), findsNothing);
      expect(find.byType(TrainersScreen), findsNothing);
    });

    testWidgets('по-русски: «Как вас зовут?»', (tester) async {
      await pumpApp(
        tester,
        locale: const Locale('ru'),
        profile: nameless(),
        trainers: const [testTrainer],
      );

      expect(find.text('Как вас зовут?'), findsOneWidget);
    });

    testWidgets('поле обязательное: пусто и пробелы — кнопка неактивна', (tester) async {
      final app = await pumpApp(tester, profile: nameless(), trainers: const [testTrainer]);

      expect(tester.widget<AppButton>(continueButton(app)).onPressed, isNull);

      await tester.enterText(field(), '   ');
      await tester.pump();
      expect(tester.widget<AppButton>(continueButton(app)).onPressed, isNull);

      await tester.enterText(field(), 'Анна');
      await tester.pump();
      expect(tester.widget<AppButton>(continueButton(app)).onPressed, isNotNull);
    });

    testWidgets('сохранение: PATCH с обрезанным именем и переход на главный', (tester) async {
      final app = await pumpApp(tester, profile: nameless(), trainers: const [testTrainer]);

      await tester.enterText(field(), '  Анна  ');
      await tester.pump();
      await tester.tap(continueButton(app));
      await tester.pumpAndSettle();

      expect(app.repository.updatedNames, ['Анна']);
      expect(find.byType(NameScreen), findsNothing);
      expect(find.byType(TrainersScreen), findsOneWidget);
    });

    testWidgets('длина поля ограничена 100 символами', (tester) async {
      await pumpApp(tester, profile: nameless(), trainers: const [testTrainer]);

      await tester.enterText(field(), 'я' * 150);

      expect(tester.widget<TextField>(field()).controller!.text.length, 100);
    });

    testWidgets('ошибка: сообщение, экран остаётся, текст на месте', (tester) async {
      final app = await pumpApp(tester, profile: nameless(), trainers: const [testTrainer]);
      app.repository.updateNameFailure = const NetworkFailure();

      await tester.enterText(field(), 'Анна');
      await tester.pump();
      await tester.tap(continueButton(app));
      await tester.pumpAndSettle();

      expect(find.text(app.l10n.errorNetwork), findsOneWidget);
      expect(find.byType(NameScreen), findsOneWidget);
      expect(tester.widget<TextField>(field()).controller!.text, 'Анна');
    });

    testWidgets('имя идёт раньше Telegram и приглашения', (tester) async {
      final app = await pumpApp(
        tester,
        profile: nameless(telegramLinked: false),
        inviteDone: false,
      );
      expect(find.byType(NameScreen), findsOneWidget);

      await tester.enterText(field(), 'Анна');
      await tester.pump();
      await tester.tap(continueButton(app));
      await tester.pumpAndSettle();

      expect(find.byType(TelegramOfferScreen), findsOneWidget);
    });

    testWidgets('тренер: имя, затем его экран', (tester) async {
      final app = await pumpApp(tester, profile: nameless(roles: ['trainer']));
      expect(find.byType(NameScreen), findsOneWidget);

      await tester.enterText(field(), 'Тренер');
      await tester.pump();
      await tester.tap(continueButton(app));
      await tester.pumpAndSettle();

      expect(find.byType(TrainerWebOnlyScreen), findsOneWidget);
      expect(find.byType(GlassTabBar), findsNothing);
    });

    testWidgets('администратор: имя, затем его экран', (tester) async {
      final app = await pumpApp(tester, profile: nameless(roles: ['admin']));
      expect(find.byType(NameScreen), findsOneWidget);

      await tester.enterText(field(), 'Админ');
      await tester.pump();
      await tester.tap(continueButton(app));
      await tester.pumpAndSettle();

      expect(find.byType(AdminWebOnlyScreen), findsOneWidget);
    });

    testWidgets('имя уже есть: /onboarding/name не показывается', (tester) async {
      await pumpApp(tester, trainers: const [testTrainer]);

      routerOf(tester).go(RouteNames.onboardingName);
      await tester.pumpAndSettle();

      expect(find.byType(NameScreen), findsNothing);
      expect(find.byType(TrainersScreen), findsOneWidget);
    });

    testWidgets('профиль: строка «Имя» нажимается, экран с текущим именем и «назад»', (
      tester,
    ) async {
      final app = await pumpApp(tester, trainers: const [testTrainer]);
      await tester.tap(find.byIcon(Icons.person_outline_rounded));
      await tester.pumpAndSettle();

      await tester.tap(find.text(testProfile.name));
      await tester.pumpAndSettle();

      expect(find.byType(NameScreen), findsOneWidget);
      expect(find.byType(BackButton), findsOneWidget);
      expect(find.byType(GlassTabBar), findsNothing, reason: 'клавиатура: поверх оболочки');
      expect(tester.widget<TextField>(field()).controller!.text, testProfile.name);
      expect(find.widgetWithText(AppButton, app.l10n.nameSaveAction), findsOneWidget);
    });

    testWidgets('профиль: изменённое имя сохраняется, экран закрывается, строка обновилась', (
      tester,
    ) async {
      final app = await pumpApp(tester, trainers: const [testTrainer]);
      await tester.tap(find.byIcon(Icons.person_outline_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text(testProfile.name));
      await tester.pumpAndSettle();

      await tester.enterText(field(), 'Новое Имя');
      await tester.pump();
      await tester.tap(find.widgetWithText(AppButton, app.l10n.nameSaveAction));
      await tester.pumpAndSettle();

      expect(app.repository.updatedNames, ['Новое Имя']);
      expect(find.byType(NameScreen), findsNothing);
      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.text('Новое Имя'), findsOneWidget);
      expect(find.byType(GlassTabBar), findsOneWidget);
    });

    testWidgets('тренер: «Имя» в профиле тоже меняется (/account/name)', (tester) async {
      final app = await pumpApp(tester, profile: unlinkedProfileWithRoles(['trainer']));
      await tester.tap(find.text(app.l10n.profileOpenAction));
      await tester.pumpAndSettle();

      await tester.tap(find.text(unlinkedProfile.name));
      await tester.pumpAndSettle();
      expect(find.byType(NameScreen), findsOneWidget);

      await tester.enterText(field(), 'Тренер Иван');
      await tester.pump();
      await tester.tap(find.widgetWithText(AppButton, app.l10n.nameSaveAction));
      await tester.pumpAndSettle();

      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.text('Тренер Иван'), findsOneWidget);
    });

    testWidgets('320 px, шрифт ×2, ru: без переполнения', (tester) async {
      tester.view
        ..physicalSize = const Size(320, 568)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      await pumpApp(
        tester,
        locale: const Locale('ru'),
        profile: nameless(),
        trainers: const [testTrainer],
      );

      expect(tester.takeException(), isNull);
    });
  });
}
