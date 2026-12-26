import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:mentorix_app/core/di/service_locator.dart';
import 'package:mentorix_app/features/arena/data/datasources/arena_data_source.dart';
import 'package:mentorix_app/features/arena/data/datasources/arena_remote_data_source.dart';
import 'package:mentorix_app/features/arena/data/datasources/fake_arena_data_source.dart';
import 'package:mentorix_app/features/arena/data/repositories/arena_repository_impl.dart';
import 'package:mentorix_app/features/arena/data/storage/arena_seen_storage.dart';
import 'package:mentorix_app/features/arena/domain/repositories/arena_repository.dart';
import 'package:mentorix_app/features/arena/domain/repositories/arena_seen_repository.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/arena_day_cubit.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/arena_list_cubit.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/leaderboard_cubit.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/leaderboard_result_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Флаг источника данных Арены: по умолчанию настоящий API. Фейк для разработки
/// без сервера — `--dart-define=ARENA_FAKE=true`.
abstract final class ArenaConfig {
  static const useFake = bool.fromEnvironment('ARENA_FAKE');
}

/// Регистрирует зависимости Арены. Вызывать из `configureDependencies()` после
/// регистрации `SharedPreferences` и `Dio` ([DioNames.api]):
/// `registerArenaFeature(getIt);`.
///
/// Репозитории — `registerLazySingleton`, кубиты — `registerFactory`
/// (`LeaderboardCubit` — `registerFactoryParam` по `leaderboardId`).
void registerArenaFeature(GetIt getIt, {bool useFake = ArenaConfig.useFake}) {
  getIt.registerLazySingleton<ArenaDataSource>(
    () => useFake
        ? FakeArenaDataSource()
        : ArenaRemoteDataSource(apiDio: getIt<Dio>(instanceName: DioNames.api)),
  );
  getIt.registerLazySingleton<ArenaRepository>(
    () => ArenaRepositoryImpl(getIt<ArenaDataSource>()),
  );
  getIt.registerLazySingleton<ArenaSeenRepository>(
    () => ArenaSeenStorage(getIt<SharedPreferences>()),
  );
  getIt.registerFactory<ArenaListCubit>(
    () => ArenaListCubit(getIt<ArenaRepository>(), getIt<ArenaSeenRepository>()),
  );
  getIt.registerFactoryParam<LeaderboardCubit, String, void>(
    (leaderboardId, _) => LeaderboardCubit(
      getIt<ArenaRepository>(),
      getIt<ArenaSeenRepository>(),
      leaderboardId: leaderboardId,
    ),
  );
  getIt.registerFactoryParam<ArenaDayCubit, String, void>(
    (leaderboardId, _) => ArenaDayCubit(
      getIt<ArenaRepository>(),
      getIt<ArenaSeenRepository>(),
      leaderboardId: leaderboardId,
    ),
  );
  getIt.registerFactory<LeaderboardResultCubit>(
    () => LeaderboardResultCubit(
      getIt<ArenaRepository>(),
      getIt<ArenaSeenRepository>(),
    ),
  );
}
