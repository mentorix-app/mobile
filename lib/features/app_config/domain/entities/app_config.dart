import 'package:flutter/foundation.dart';

/// Конфигурация приложения из `GET /app/config` (F8): минимальная версия по
/// платформам и переключатели фич.
@immutable
class AppConfig {
  const AppConfig({
    this.minVersionIos = '0.0.0',
    this.minVersionAndroid = '0.0.0',
    this.arenaEnabled = true,
    this.healthEnabled = true,
    this.timersEnabled = true,
    this.stickersEnabled = true,
  });

  /// Нет сети и нет сохранённого ответа: всё включено, версия не блокируется.
  static const defaults = AppConfig();

  final String minVersionIos;
  final String minVersionAndroid;
  final bool arenaEnabled;
  final bool healthEnabled;
  final bool timersEnabled;
  final bool stickersEnabled;

  @override
  bool operator ==(Object other) =>
      other is AppConfig &&
      other.minVersionIos == minVersionIos &&
      other.minVersionAndroid == minVersionAndroid &&
      other.arenaEnabled == arenaEnabled &&
      other.healthEnabled == healthEnabled &&
      other.timersEnabled == timersEnabled &&
      other.stickersEnabled == stickersEnabled;

  @override
  int get hashCode => Object.hash(
    minVersionIos,
    minVersionAndroid,
    arenaEnabled,
    healthEnabled,
    timersEnabled,
    stickersEnabled,
  );
}
