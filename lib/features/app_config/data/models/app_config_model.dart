import 'dart:convert';

import 'package:mentorix_app/features/app_config/domain/entities/app_config.dart';
import 'package:mentorix_app/features/workout/data/models/json_reading.dart';

/// JSON `GET /app/config`. Терпимый разбор: нет ключа — значение по умолчанию
/// (версия `0.0.0`, флаг включён), как договорено с бэкендом.
abstract final class AppConfigModel {
  static AppConfig fromJson(Map<String, dynamic> json) {
    final min = JsonReading.object(json, 'min_supported_version');
    final flags = JsonReading.object(json, 'flags');

    String version(String key) =>
        (min == null ? null : JsonReading.optionalString(min, key)) ?? '0.0.0';
    bool flag(String key) => flags?[key] is bool ? flags![key] as bool : true;

    return AppConfig(
      minVersionIos: version('ios'),
      minVersionAndroid: version('android'),
      arenaEnabled: flag('arena_enabled'),
      healthEnabled: flag('health_enabled'),
      timersEnabled: flag('timers_enabled'),
      stickersEnabled: flag('stickers_enabled'),
    );
  }

  static String encode(AppConfig config) => jsonEncode({
    'min_supported_version': {
      'ios': config.minVersionIos,
      'android': config.minVersionAndroid,
    },
    'flags': {
      'arena_enabled': config.arenaEnabled,
      'health_enabled': config.healthEnabled,
      'timers_enabled': config.timersEnabled,
      'stickers_enabled': config.stickersEnabled,
    },
  });

  /// Сохранённая строка или `null`, если её нет или она битая.
  static AppConfig? decode(String? raw) {
    if (raw == null) return null;
    try {
      final data = jsonDecode(raw);
      return data is Map<String, dynamic> ? fromJson(data) : null;
    } on FormatException {
      return null;
    }
  }
}
