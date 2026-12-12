import 'package:mentorix_app/features/app_config/domain/entities/app_config.dart';

abstract class AppConfigRepository {
  /// Последнее сохранённое значение или [AppConfig.defaults]. Синхронно.
  AppConfig cached();

  /// Свежее значение с сервера. Ошибка сети или разбора **не бросается**:
  /// возвращается [cached] — вход пользователя конфигом не блокируется.
  Future<AppConfig> fetch();
}
