import 'package:flutter/foundation.dart';
import 'package:mentorix_app/features/app_config/domain/entities/app_config.dart';

@immutable
class AppConfigState {
  const AppConfigState({required this.config, required this.updateRequired});

  final AppConfig config;

  /// Версия сборки ниже `min_supported_version` своей платформы (S-30).
  final bool updateRequired;

  @override
  bool operator ==(Object other) =>
      other is AppConfigState &&
      other.config == config &&
      other.updateRequired == updateRequired;

  @override
  int get hashCode => Object.hash(config, updateRequired);
}
