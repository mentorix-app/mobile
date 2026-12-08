import 'package:get_it/get_it.dart';
import 'package:mentorix_app/core/notifications/local_notifications.dart';
import 'package:mentorix_app/features/timer/data/audio_timer_feedback.dart';
import 'package:mentorix_app/features/timer/data/local_timer_notifications.dart';
import 'package:mentorix_app/features/timer/data/shared_prefs_timer_store.dart';
import 'package:mentorix_app/features/timer/data/wakelock_screen_awake.dart';
import 'package:mentorix_app/features/timer/domain/timer_config.dart';
import 'package:mentorix_app/features/timer/domain/timer_effects.dart';
import 'package:mentorix_app/features/timer/domain/timer_store.dart';
import 'package:mentorix_app/features/timer/presentation/cubit/timer_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Регистрация фичи «Таймер» (F2) в `get_it`. Вызвать из
/// `setupServiceLocator` после регистрации `SharedPreferences` и
/// `LocalNotifications`.
void registerTimerFeature(GetIt getIt) {
  getIt
    ..registerLazySingleton<TimerStore>(
      () => SharedPrefsTimerStore(getIt<SharedPreferences>()),
    )
    ..registerLazySingleton<TimerFeedback>(AudioTimerFeedback.new)
    ..registerLazySingleton<ScreenAwake>(() => const WakelockScreenAwake())
    ..registerLazySingleton<TimerNotifications>(
      () => LocalTimerNotifications(getIt<LocalNotifications>()),
    )
    ..registerFactoryParam<TimerCubit, TimerConfig, void>(
      (config, _) => TimerCubit(
        config: config,
        store: getIt<TimerStore>(),
        feedback: getIt<TimerFeedback>(),
        screenAwake: getIt<ScreenAwake>(),
        notifications: getIt<TimerNotifications>(),
      ),
    );
}
