import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/di/service_locator.dart';
import 'package:mentorix_app/core/logging/app_logger.dart';
import 'package:mentorix_app/core/platform/app_info.dart';
import 'package:mentorix_app/core/router/onboarding_flow.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_cubit.dart';
import 'package:mentorix_app/features/calendar/presentation/widgets/day_sheet.dart';
import 'package:mentorix_app/features/locale/domain/repositories/locale_repository.dart';
import 'package:mentorix_app/features/push/data/apns_push_messaging.dart';
import 'package:mentorix_app/features/push/data/datasources/push_devices_remote_data_source.dart';
import 'package:mentorix_app/features/push/data/installation_id_storage.dart';
import 'package:mentorix_app/features/push/data/repositories/push_devices_repository_impl.dart';
import 'package:mentorix_app/features/push/domain/repositories/push_devices_repository.dart';
import 'package:mentorix_app/features/push/domain/repositories/push_messaging.dart';
import 'package:mentorix_app/features/push/presentation/push_navigator.dart';
import 'package:mentorix_app/features/push/presentation/push_registration_service.dart';
import 'package:mentorix_app/features/reminders/domain/repositories/push_permission_prompt.dart';
import 'package:mentorix_app/features/reminders/domain/repositories/push_permission_source.dart';
import 'package:mentorix_app/features/reminders/domain/repositories/reminder_scheduler.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Push через APNs. Вызывается только на iOS: на Android push нет, серверные
/// уведомления идут в Telegram.
void registerPushFeature(GetIt getIt) {
  getIt.registerLazySingleton<PushMessaging>(ApnsPushMessaging.new);
  getIt.registerLazySingleton<PushDevicesRepository>(
    () => PushDevicesRepositoryImpl(
      remote: PushDevicesRemoteDataSource(
        apiDio: getIt<Dio>(instanceName: DioNames.api),
      ),
      installationId: InstallationIdStorage(getIt<FlutterSecureStorage>()),
      prefs: getIt<SharedPreferences>(),
    ),
  );
  getIt.registerLazySingleton<PushRegistrationService>(
    () => PushRegistrationService(
      session: getIt<SessionCubit>(),
      devices: getIt<PushDevicesRepository>(),
      messaging: getIt<PushMessaging>(),
      permission: getIt<PushPermissionSource>(),
      scheduler: getIt<ReminderScheduler>(),
      appVersion: getIt<AppInfo>().version,
      // «Системный» язык выбирается так же, как его выбирает само приложение.
      languageCode: () {
        final locale =
            getIt<LocaleRepository>().load() ??
            basicLocaleListResolution(
              WidgetsBinding.instance.platformDispatcher.locales,
              AppLocalizations.supportedLocales,
            );
        return locale.languageCode;
      },
    ),
  );
  getIt.registerLazySingleton<PushPermissionPrompt>(
    () => getIt<PushRegistrationService>(),
  );
  getIt.registerLazySingleton<PushNavigator>(
    () => PushNavigator(
      session: getIt<SessionCubit>(),
      flow: getIt<OnboardingFlow>(),
      messaging: getIt<PushMessaging>(),
      router: () => getIt<GoRouter>(),
      openCompletion: (context, completionId) =>
          showDaySheet(context, completionId: completionId),
    ),
  );
}

/// Один раз до `runApp` и до `SessionCubit.start`. На Android ничего не делает.
Future<void> startPushFeature(GetIt getIt) async {
  if (!getIt.isRegistered<PushMessaging>()) return;
  getIt<PushRegistrationService>().start();
  getIt<PushNavigator>().start();
  try {
    await getIt<PushMessaging>().attach();
  } on Object catch (e, st) {
    AppLogger.error('Push channel is not available', e, st);
  }
}
