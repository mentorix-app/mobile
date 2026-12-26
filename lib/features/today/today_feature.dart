import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:mentorix_app/core/di/service_locator.dart';
import 'package:mentorix_app/core/notifications/local_notifications.dart';
import 'package:mentorix_app/core/platform/external_link_launcher.dart';
import 'package:mentorix_app/features/arena/domain/repositories/arena_repository.dart';
import 'package:mentorix_app/features/arena/domain/repositories/arena_seen_repository.dart';
import 'package:mentorix_app/features/calendar/data/datasources/completions_data_source.dart';
import 'package:mentorix_app/features/calendar/data/datasources/completions_remote_data_source.dart';
import 'package:mentorix_app/features/calendar/data/repositories/completions_repository_impl.dart';
import 'package:mentorix_app/features/calendar/domain/repositories/completions_repository.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/calendar_month_cubit.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/completion_details_cubit.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/day_sheet_cubit.dart';
import 'package:mentorix_app/features/reminders/data/datasources/notification_settings_remote_data_source.dart';
import 'package:mentorix_app/features/reminders/data/local_notifications_reminder_scheduler.dart';
import 'package:mentorix_app/features/reminders/data/repositories/notification_settings_repository_impl.dart';
import 'package:mentorix_app/features/reminders/data/repositories/reminders_repository_impl.dart';
import 'package:mentorix_app/features/reminders/domain/repositories/notification_settings_repository.dart';
import 'package:mentorix_app/features/reminders/domain/repositories/push_permission_prompt.dart';
import 'package:mentorix_app/features/reminders/domain/repositories/push_permission_source.dart';
import 'package:mentorix_app/features/reminders/domain/repositories/reminder_scheduler.dart';
import 'package:mentorix_app/features/reminders/domain/repositories/reminders_repository.dart';
import 'package:mentorix_app/features/reminders/presentation/cubit/notification_settings_cubit.dart';
import 'package:mentorix_app/features/stickers/data/datasources/stickers_data_source.dart';
import 'package:mentorix_app/features/stickers/data/datasources/stickers_remote_data_source.dart';
import 'package:mentorix_app/features/stickers/data/repositories/stickers_repository_impl.dart';
import 'package:mentorix_app/features/stickers/domain/entities/day_sticker.dart';
import 'package:mentorix_app/features/stickers/domain/repositories/stickers_repository.dart';
import 'package:mentorix_app/features/stickers/presentation/cubit/sticker_editor_cubit.dart';
import 'package:mentorix_app/features/today/data/cache/offline_read_cache_interceptor.dart';
import 'package:mentorix_app/features/today/data/datasources/arena_repository_changes_source.dart';
import 'package:mentorix_app/features/today/data/datasources/summaries_next_workout_source.dart';
import 'package:mentorix_app/features/trainers/domain/repositories/trainer_summaries_repository.dart';
import 'package:mentorix_app/features/today/domain/repositories/arena_changes_source.dart';
import 'package:mentorix_app/features/today/domain/repositories/next_workout_source.dart';
import 'package:mentorix_app/features/today/presentation/cubit/arena_changes_cubit.dart';
import 'package:mentorix_app/features/today/presentation/cubit/last_reply_cubit.dart';
import 'package:mentorix_app/features/today/presentation/cubit/next_workout_cubit.dart';
import 'package:mentorix_app/features/today/presentation/cubit/week_strip_cubit.dart';
import 'package:mentorix_app/features/workout/domain/repositories/workout_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Регистрация фич «Сегодня», календаря, стикеров и напоминаний. Вызывается из
/// `configureDependencies()` **после** регистрации `SharedPreferences`, `Dio`
/// (`DioNames.api`) и `WorkoutRepository`.
void registerTodayFeature(GetIt getIt) {
  Dio apiDio() => getIt<Dio>(instanceName: DioNames.api);

  // --- данные -----------------------------------------------------------------
  getIt.registerLazySingleton<CompletionsDataSource>(
    () => CompletionsRemoteDataSource(apiDio: apiDio()),
  );
  getIt.registerLazySingleton<CompletionsRepository>(
    () => CompletionsRepositoryImpl(dataSource: getIt<CompletionsDataSource>()),
  );
  getIt.registerLazySingleton<StickersDataSource>(
    () => StickersRemoteDataSource(apiDio: apiDio()),
  );
  getIt.registerLazySingleton<StickersRepository>(
    () => StickersRepositoryImpl(dataSource: getIt<StickersDataSource>()),
  );
  getIt.registerLazySingleton<NextWorkoutSource>(
    () => SummariesNextWorkoutSource(
      repository: getIt<WorkoutRepository>(),
      summaries: getIt<TrainerSummariesRepository>(),
    ),
  );
  getIt.registerLazySingleton<ArenaChangesSource>(
    () => ArenaRepositoryChangesSource(
      getIt<ArenaRepository>(),
      getIt<ArenaSeenRepository>(),
    ),
  );
  getIt.registerLazySingleton<OfflineReadCacheInterceptor>(
    () => OfflineReadCacheInterceptor(getIt<SharedPreferences>()),
  );

  // --- напоминания ------------------------------------------------------------
  getIt.registerLazySingleton<LocalNotificationsReminderScheduler>(
    () => LocalNotificationsReminderScheduler(getIt<LocalNotifications>()),
  );
  getIt.registerLazySingleton<ReminderScheduler>(
    () => getIt<LocalNotificationsReminderScheduler>(),
  );
  getIt.registerLazySingleton<PushPermissionSource>(
    () => getIt<LocalNotificationsReminderScheduler>(),
  );
  getIt.registerLazySingleton<NotificationSettingsRepository>(
    () => NotificationSettingsRepositoryImpl(
      NotificationSettingsRemoteDataSource(apiDio: apiDio()),
    ),
  );
  getIt.registerLazySingleton<RemindersRepository>(
    () => RemindersRepositoryImpl(
      prefs: getIt<SharedPreferences>(),
      scheduler: getIt<ReminderScheduler>(),
    ),
  );

  // --- кубиты -----------------------------------------------------------------
  getIt.registerFactory<WeekStripCubit>(
    () => WeekStripCubit(
      completions: getIt<CompletionsRepository>(),
      stickers: getIt<StickersRepository>(),
    ),
  );
  getIt.registerFactory<NextWorkoutCubit>(
    () => NextWorkoutCubit(
      source: getIt<NextWorkoutSource>(),
      onProgramsResolved: getIt<RemindersRepository>().syncWithPrograms,
    ),
  );
  getIt.registerFactory<LastReplyCubit>(
    () => LastReplyCubit(completions: getIt<CompletionsRepository>()),
  );
  getIt.registerFactory<ArenaChangesCubit>(
    () => ArenaChangesCubit(source: getIt<ArenaChangesSource>()),
  );
  getIt.registerFactory<CalendarMonthCubit>(
    () => CalendarMonthCubit(
      completions: getIt<CompletionsRepository>(),
      stickers: getIt<StickersRepository>(),
    ),
  );
  getIt.registerFactoryParam<CompletionDetailsCubit, String, void>(
    (completionId, _) => CompletionDetailsCubit(
      completions: getIt<CompletionsRepository>(),
      completionId: completionId,
    ),
  );
  getIt.registerFactory<DaySheetCubit>(
    () => DaySheetCubit(
      completions: getIt<CompletionsRepository>(),
      stickers: getIt<StickersRepository>(),
    ),
  );
  getIt.registerFactoryParam<StickerEditorCubit, DateTime, DaySticker?>(
    (date, existing) => StickerEditorCubit(
      repository: getIt<StickersRepository>(),
      date: date,
      existing: existing,
    ),
  );
  // Параметр — привязан ли Telegram (из `SessionCubit` в builder маршрута).
  getIt.registerFactoryParam<NotificationSettingsCubit, bool, void>(
    (telegramLinked, _) => NotificationSettingsCubit(
      repository: getIt<RemindersRepository>(),
      settings: getIt<NotificationSettingsRepository>(),
      scheduler: getIt<ReminderScheduler>(),
      permission: getIt<PushPermissionSource>(),
      isIos: defaultTargetPlatform == TargetPlatform.iOS,
      telegramLinked: telegramLinked,
      launcher: getIt<ExternalLinkLauncher>(),
      prompt: getIt.isRegistered<PushPermissionPrompt>()
          ? getIt<PushPermissionPrompt>()
          : null,
    ),
  );
}
