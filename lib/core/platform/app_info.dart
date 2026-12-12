import 'package:flutter/foundation.dart';

/// Версия и номер сборки приложения (из `package_info_plus`, регистрируется
/// в `get_it` при старте).
@immutable
class AppInfo {
  const AppInfo({required this.version, required this.buildNumber});

  /// Нет данных (тесты, превью): строка версии пустая.
  static const unknown = AppInfo(version: '', buildNumber: '');

  final String version;
  final String buildNumber;

  /// «1.0.0 (3)»; без номера сборки — только версия.
  String get label {
    if (version.isEmpty) return '—';
    return buildNumber.isEmpty ? version : '$version ($buildNumber)';
  }
}
