import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/app.dart';
import 'package:mentorix_app/core/di/service_locator.dart';
import 'package:mentorix_app/core/notifications/local_notifications.dart';
import 'package:mentorix_app/core/startup/precache_splash_logos.dart';
import 'package:mentorix_app/core/theme/app_glass_theme.dart';
import 'package:mentorix_app/features/app_config/presentation/cubit/app_config_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_cubit.dart';
import 'package:mentorix_app/features/locale/presentation/cubit/locale_cubit.dart';
import 'package:mentorix_app/features/push/push_feature.dart';
import 'package:mentorix_app/features/theme/presentation/cubit/theme_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  // Часовой пояс и плагин локальных уведомлений (напоминания F3, таймер F2) —
  // один раз до runApp. Разрешение здесь не спрашивается.
  await GetIt.I<LocalNotifications>().ensureInitialized();
  await precacheSplashLogos();
  // Загружает и прогревает шейдеры стекла: у нижней панели нет пустого первого
  // кадра.
  await LiquidGlassWidgets.initialize();
  await startPushFeature(GetIt.I);
  final session = GetIt.I<SessionCubit>();
  unawaited(session.start());
  final appConfig = GetIt.I<AppConfigCubit>();
  unawaited(appConfig.load());
  runApp(
    LiquidGlassWidgets.wrap(
      // Выбор темы в приложении, а не только системная тема телефона.
      brightnessResolver: Theme.maybeBrightnessOf,
      // Видимый край стекла в светлой теме; см. AppGlassTheme.
      theme: AppGlassTheme.data,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeCubit>(create: (_) => GetIt.I<ThemeCubit>()),
          BlocProvider<LocaleCubit>(create: (_) => GetIt.I<LocaleCubit>()),
          BlocProvider<SessionCubit>.value(value: session),
          BlocProvider<AppConfigCubit>.value(value: appConfig),
        ],
        child: MentorixApp(router: GetIt.I<GoRouter>()),
      ),
    ),
  );
}
