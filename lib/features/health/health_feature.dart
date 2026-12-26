import 'dart:io' show Platform;

import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:mentorix_app/core/di/service_locator.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_state.dart';
import 'package:mentorix_app/features/health/data/datasources/health_plugin_source.dart';
import 'package:mentorix_app/features/health/data/datasources/health_remote_data_source.dart';
import 'package:mentorix_app/features/health/data/repositories/health_repository_impl.dart';
import 'package:mentorix_app/features/health/domain/repositories/health_repository.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_cubit.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_stats_cubit.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_stats_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Регистрация Health (F5). После `SharedPreferences`, `Dio` и `SessionCubit`.
void registerHealthFeature(GetIt getIt) {
  getIt.registerLazySingleton<HealthRepository>(
    () => HealthRepositoryImpl(
      device: HealthPluginSource(isIos: Platform.isIOS),
      remote: HealthRemoteDataSource(
        apiDio: getIt<Dio>(instanceName: DioNames.api),
        source: Platform.isIOS
            ? HealthRemoteDataSource.iosSource
            : HealthRemoteDataSource.androidSource,
      ),
      prefs: getIt<SharedPreferences>(),
      userId: () => switch (getIt<SessionCubit>().state) {
        SessionAuthenticated(:final profile) => profile.userId,
        _ => null,
      },
    ),
  );
  getIt.registerFactory<HealthCubit>(
    () => HealthCubit(getIt<HealthRepository>()),
  );
  getIt.registerFactoryParam<HealthStatsCubit, HealthPeriod, void>(
    (period, _) => HealthStatsCubit(getIt<HealthRepository>(), period: period),
  );
}
