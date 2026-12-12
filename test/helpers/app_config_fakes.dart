import 'package:mentorix_app/features/app_config/domain/entities/app_config.dart';
import 'package:mentorix_app/features/app_config/domain/repositories/app_config_repository.dart';
import 'package:mentorix_app/features/app_config/presentation/cubit/app_config_cubit.dart';

/// `GET /app/config` без сети: всегда одно и то же значение.
class FakeAppConfigRepository implements AppConfigRepository {
  FakeAppConfigRepository([this.config = AppConfig.defaults]);

  AppConfig config;

  @override
  AppConfig cached() => config;

  @override
  Future<AppConfig> fetch() async => config;
}

/// Кубит конфига для тестов, которые собирают `MentorixApp`.
AppConfigCubit testAppConfigCubit([AppConfig config = AppConfig.defaults]) =>
    AppConfigCubit(
      repository: FakeAppConfigRepository(config),
      currentVersion: '1.0.0',
      isIos: true,
    );
