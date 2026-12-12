import 'package:dio/dio.dart';
import 'package:mentorix_app/core/logging/debug_log.dart';
import 'package:mentorix_app/core/storage/storage_keys.dart';
import 'package:mentorix_app/features/app_config/data/datasources/app_config_remote_data_source.dart';
import 'package:mentorix_app/features/app_config/data/models/app_config_model.dart';
import 'package:mentorix_app/features/app_config/domain/entities/app_config.dart';
import 'package:mentorix_app/features/app_config/domain/repositories/app_config_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppConfigRepositoryImpl implements AppConfigRepository {
  AppConfigRepositoryImpl({
    required AppConfigRemoteDataSource dataSource,
    required SharedPreferences prefs,
  }) : _dataSource = dataSource,
       _prefs = prefs;

  final AppConfigRemoteDataSource _dataSource;
  final SharedPreferences _prefs;

  @override
  AppConfig cached() =>
      AppConfigModel.decode(_prefs.getString(StorageKeys.appConfig)) ??
      AppConfig.defaults;

  @override
  Future<AppConfig> fetch() async {
    try {
      final config = AppConfigModel.fromJson(await _dataSource.fetch());
      await _prefs.setString(StorageKeys.appConfig, AppConfigModel.encode(config));
      return config;
    } on DioException catch (e) {
      DebugLog.write('mentorix.config', 'app config failed status=${e.response?.statusCode}');
      return cached();
    } on FormatException {
      DebugLog.write('mentorix.config', 'app config: bad body');
      return cached();
    }
  }
}
