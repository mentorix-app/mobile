import 'dart:io' show Platform;

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/activity/client_activity_cubit.dart';
import 'package:mentorix_app/features/calendar/domain/repositories/completions_repository.dart';
import 'package:mentorix_app/features/stickers/domain/repositories/stickers_repository.dart';
import 'package:mentorix_app/features/arena/domain/repositories/arena_repository.dart';
import 'package:mentorix_app/core/storage/storage_keys.dart';
import 'package:mentorix_app/core/network/dio_factory.dart';
import 'package:mentorix_app/core/network/session_expired_notifier.dart';
import 'package:mentorix_app/core/notifications/local_notifications.dart';
import 'package:mentorix_app/core/platform/app_info.dart';
import 'package:mentorix_app/core/platform/external_link_launcher.dart';
import 'package:mentorix_app/core/router/app_router.dart';
import 'package:mentorix_app/core/router/onboarding_flow.dart';
import 'package:mentorix_app/core/storage/token_storage.dart';
import 'package:mentorix_app/features/arena/arena_feature.dart';
import 'package:mentorix_app/features/health/health_feature.dart';
import 'package:mentorix_app/features/push/presentation/push_registration_service.dart';
import 'package:mentorix_app/features/push/push_feature.dart';
import 'package:mentorix_app/features/reminders/domain/repositories/push_permission_prompt.dart';
import 'package:mentorix_app/features/timer/timer_feature.dart';
import 'package:mentorix_app/features/today/today_feature.dart';
import 'package:mentorix_app/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:mentorix_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:mentorix_app/features/auth/data/social/apple_auth_provider.dart';
import 'package:mentorix_app/features/auth/data/social/google_auth_provider.dart';
import 'package:mentorix_app/features/auth/data/storage/pending_apple_name_storage.dart';
import 'package:mentorix_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/account_deletion_cubit.dart';
import 'package:mentorix_app/features/profile/data/avatar_photo_picker_impl.dart';
import 'package:mentorix_app/features/profile/domain/repositories/avatar_photo_picker.dart';
import 'package:mentorix_app/features/profile/presentation/cubit/avatar_cubit.dart';
import 'package:mentorix_app/features/profile/presentation/cubit/health_sharing_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/invite_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/name_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/login_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/telegram_link_cubit.dart';
import 'package:mentorix_app/features/mode/presentation/cubit/dashboard_link_cubit.dart';
import 'package:mentorix_app/features/locale/data/repositories/locale_repository_impl.dart';
import 'package:mentorix_app/features/locale/domain/repositories/locale_repository.dart';
import 'package:mentorix_app/features/locale/presentation/cubit/locale_cubit.dart';
import 'package:mentorix_app/features/theme/data/repositories/theme_repository_impl.dart';
import 'package:mentorix_app/features/theme/domain/repositories/theme_repository.dart';
import 'package:mentorix_app/features/theme/presentation/cubit/theme_cubit.dart';
import 'package:mentorix_app/features/workout/data/datasources/workout_remote_datasource.dart';
import 'package:mentorix_app/features/workout/data/repositories/stats_repository_impl.dart';
import 'package:mentorix_app/features/workout/data/repositories/workout_repository_impl.dart';
import 'package:mentorix_app/features/workout/domain/repositories/stats_repository.dart';
import 'package:mentorix_app/features/workout/domain/repositories/workout_repository.dart';
import 'package:mentorix_app/features/workout/domain/usecases/complete_workout_day.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/analytics_cubit.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/completion_cubit.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/program_cubit.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/trainers_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mentorix_app/core/config/feature_flags.dart';
import 'package:mentorix_app/features/app_config/data/datasources/app_config_remote_data_source.dart';
import 'package:mentorix_app/features/app_config/data/repositories/app_config_repository_impl.dart';
import 'package:mentorix_app/features/app_config/domain/repositories/app_config_repository.dart';
import 'package:mentorix_app/features/app_config/presentation/cubit/app_config_cubit.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:mentorix_app/features/trainers/data/datasources/trainer_summaries_datasource.dart';
import 'package:mentorix_app/features/trainers/data/datasources/trainer_summaries_remote_datasource.dart';
import 'package:mentorix_app/features/trainers/data/repositories/trainer_summaries_repository_impl.dart';
import 'package:mentorix_app/features/trainers/domain/repositories/trainer_summaries_repository.dart';
import 'package:mentorix_app/features/trainers/presentation/cubit/trainer_summaries_cubit.dart';

/// Имена экземпляров `Dio` в `get_it`.
abstract final class DioNames {
  /// Без перехватчиков: только refresh и повтор запросов внутри `AuthInterceptor`.
  static const plain = 'plain';

  /// С `AuthInterceptor`: все запросы приложения; публичные помечены `skipAuth`.
  static const api = 'api';
}

/// Регистрирует зависимости приложения. Вызывается один раз из `main()`.
///
/// Репозитории и клиенты — `registerLazySingleton`, кубиты — `registerFactory`.
/// Исключение — [SessionCubit]: сессия одна на всё приложение, на неё смотрят
/// и роутер, и экраны.
Future<void> configureDependencies() async {
  final getIt = GetIt.I;

  // --- хранилища -------------------------------------------------------------
  getIt.registerSingleton<SharedPreferences>(
    await SharedPreferences.getInstance(),
  );
  getIt.registerSingleton<FlutterSecureStorage>(
    TokenStorage.secureStorageOptions,
  );
  // Флаги фич (C-11): пока из сборки, позже — из GET /app/config (BE-8.1).
  getIt.registerSingleton<FeatureFlags>(FeatureFlags.fromEnvironment);
  getIt.registerLazySingleton<TokenStorage>(
    () => TokenStorage(
      getIt<FlutterSecureStorage>(),
      getIt<SharedPreferences>(),
    ),
  );

  // --- сеть ------------------------------------------------------------------
  getIt.registerLazySingleton<SessionExpiredNotifier>(SessionExpiredNotifier.new);
  getIt.registerLazySingleton<Dio>(createPlainDio, instanceName: DioNames.plain);
  getIt.registerLazySingleton<Dio>(
    () => createApiDio(
      plainDio: getIt<Dio>(instanceName: DioNames.plain),
      tokens: getIt<TokenStorage>(),
      sessionExpired: getIt<SessionExpiredNotifier>(),
    ),
    instanceName: DioNames.api,
  );

  // --- авторизация -----------------------------------------------------------
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remote: AuthRemoteDataSource(
        apiDio: getIt<Dio>(instanceName: DioNames.api),
      ),
      tokens: getIt<TokenStorage>(),
      sessionExpired: getIt<SessionExpiredNotifier>(),
      pendingAppleName: PendingAppleNameStorage(getIt<FlutterSecureStorage>()),
      google: GoogleAuthProvider(),
      apple: AppleAuthProvider(),
    ),
  );
  getIt.registerLazySingleton<OnboardingFlow>(
    () => OnboardingFlow(
      getIt<SharedPreferences>(),
      healthEnabled: () => getIt<FeatureFlags>()
          .withConfig(getIt<AppConfigCubit>().state.config)
          .health,
    ),
  );
  getIt.registerLazySingleton<SessionCubit>(
    () => SessionCubit(
      getIt<AuthRepository>(),
      getIt<SessionExpiredNotifier>(),
      beforeLogout: Platform.isIOS
          ? () => getIt<PushRegistrationService>().beforeLogout()
          : null,
      // Данные прежнего аккаунта не должны показаться следующему.
      onAccountChanged: () {
        getIt<CompletionsRepository>().clearCache();
        getIt<StickersRepository>().clearCache();
        getIt<SharedPreferences>().remove(StorageKeys.arenaLastSeen);
      },
    ),
  );
  getIt.registerFactory<LoginCubit>(
    () => LoginCubit(getIt<AuthRepository>(), getIt<SessionCubit>()),
  );
  getIt.registerLazySingleton<ExternalLinkLauncher>(
    () => const UrlLauncherExternalLinkLauncher(),
  );
  getIt.registerFactory<TelegramLinkCubit>(
    () => TelegramLinkCubit(
      getIt<AuthRepository>(),
      getIt<SessionCubit>(),
      getIt<OnboardingFlow>(),
      getIt<ExternalLinkLauncher>(),
    ),
  );
  getIt.registerFactory<DashboardLinkCubit>(
    () => DashboardLinkCubit(getIt<ExternalLinkLauncher>()),
  );
  getIt.registerLazySingleton<AvatarPhotoPicker>(AvatarPhotoPickerImpl.new);
  getIt.registerFactory<HealthSharingCubit>(
    () => HealthSharingCubit(getIt<AuthRepository>()),
  );
  getIt.registerFactory<AvatarCubit>(
    () => AvatarCubit(getIt<AvatarPhotoPicker>(), getIt<SessionCubit>()),
  );
  getIt.registerFactory<AccountDeletionCubit>(
    () => AccountDeletionCubit(
      getIt<AuthRepository>(),
      getIt<SessionCubit>(),
      getIt<OnboardingFlow>(),
    ),
  );
  getIt.registerFactory<NameCubit>(() => NameCubit(getIt<SessionCubit>()));
  getIt.registerFactory<InviteCubit>(
    () => InviteCubit(
      getIt<AuthRepository>(),
      getIt<SessionCubit>(),
      getIt<OnboardingFlow>(),
    ),
  );

  // --- тренировки ------------------------------------------------------------
  getIt.registerLazySingleton<WorkoutRemoteDataSource>(
    () => WorkoutRemoteDataSource(
      apiDio: getIt<Dio>(instanceName: DioNames.api),
    ),
  );
  getIt.registerLazySingleton<WorkoutRepository>(
    () => WorkoutRepositoryImpl(remote: getIt<WorkoutRemoteDataSource>()),
  );
  getIt.registerFactory<ClientActivityCubit>(
    () => ClientActivityCubit(
      sources: [
        getIt<WorkoutRepository>().changes,
        getIt<ArenaRepository>().changes,
      ],
      dropCaches: getIt<CompletionsRepository>().clearCache,
    ),
  );
  getIt.registerFactory<TrainersCubit>(
    () => TrainersCubit(getIt<WorkoutRepository>()),
  );
  getIt.registerFactoryParam<ProgramCubit, String, void>(
    (trainerId, _) => ProgramCubit(trainerId, getIt<WorkoutRepository>()),
  );
  getIt.registerLazySingleton<StatsRepository>(
    () => StatsRepositoryImpl(remote: getIt<WorkoutRemoteDataSource>()),
  );
  getIt.registerFactoryParam<AnalyticsCubit, String, void>(
    (trainerId, _) => AnalyticsCubit(trainerId, getIt<StatsRepository>()),
  );
  getIt.registerLazySingleton<CompleteWorkoutDay>(
    () => CompleteWorkoutDay(getIt<WorkoutRepository>()),
  );
  getIt.registerFactoryParam<CompletionCubit, ProgramCubit, String>(
    (program, dayKey) => CompletionCubit(
      program: program,
      dayKey: dayKey,
      completeDay: getIt<CompleteWorkoutDay>(),
      // Дальше ждут ответа тренера: здесь уведомления и нужны.
      onCompleted: Platform.isIOS
          ? () => getIt<PushPermissionPrompt>().askIfPossible()
          : null,
    ),
  );

  // --- конфигурация приложения (F8): один экземпляр на приложение ---------------
  final packageInfo = await PackageInfo.fromPlatform();
  getIt.registerSingleton<AppInfo>(
    AppInfo(version: packageInfo.version, buildNumber: packageInfo.buildNumber),
  );
  getIt.registerLazySingleton<AppConfigRepository>(
    () => AppConfigRepositoryImpl(
      dataSource: AppConfigRemoteDataSource(
        apiDio: getIt<Dio>(instanceName: DioNames.api),
      ),
      prefs: getIt<SharedPreferences>(),
    ),
  );
  getIt.registerLazySingleton<AppConfigCubit>(
    () => AppConfigCubit(
      repository: getIt<AppConfigRepository>(),
      currentVersion: packageInfo.version,
      isIos: Platform.isIOS,
    ),
  );

  // --- v1.0: таймер (F2), Арена (F1), «Сегодня»/календарь/стикеры/напоминания
  // (F6, F7, F10) — настоящий API. Фейк Арены для разработки — флаг ARENA_FAKE.
  // Плагин локальных уведомлений один на таймер и напоминания.
  getIt.registerLazySingleton<LocalNotifications>(LocalNotifications.new);
  registerTimerFeature(getIt);
  registerArenaFeature(getIt);
  registerTodayFeature(getIt);
  registerHealthFeature(getIt);
  if (Platform.isIOS) registerPushFeature(getIt);

  // --- тренеры (S-09): сводки программ ---------------------------------------
  getIt.registerLazySingleton<TrainerSummariesDataSource>(
    () => TrainerSummariesRemoteDataSource(
      apiDio: getIt<Dio>(instanceName: DioNames.api),
    ),
  );
  getIt.registerLazySingleton<TrainerSummariesRepository>(
    () => TrainerSummariesRepositoryImpl(getIt<TrainerSummariesDataSource>()),
  );
  getIt.registerFactory<TrainerSummariesCubit>(
    () => TrainerSummariesCubit(getIt<TrainerSummariesRepository>()),
  );

  // --- тема ------------------------------------------------------------------
  getIt.registerLazySingleton<ThemeRepository>(
    () => ThemeRepositoryImpl(getIt<SharedPreferences>()),
  );
  getIt.registerFactory<ThemeCubit>(() => ThemeCubit(getIt<ThemeRepository>()));
  getIt.registerLazySingleton<LocaleRepository>(
    () => LocaleRepositoryImpl(getIt<SharedPreferences>()),
  );
  getIt.registerFactory<LocaleCubit>(() => LocaleCubit(getIt<LocaleRepository>()));

  // --- роутер ----------------------------------------------------------------
  getIt.registerLazySingleton<GoRouter>(
    () => createAppRouter(
      session: getIt<SessionCubit>(),
      flow: getIt<OnboardingFlow>(),
      flags: getIt<FeatureFlags>().withConfig(getIt<AppConfigCubit>().state.config),
      currentFlags: () => getIt<FeatureFlags>().withConfig(
        getIt<AppConfigCubit>().state.config,
      ),
    ),
  );
}
