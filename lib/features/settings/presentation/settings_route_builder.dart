import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:mentorix_app/core/platform/app_info.dart';
import 'package:mentorix_app/core/platform/external_link_launcher.dart';
import 'package:mentorix_app/features/settings/presentation/screens/settings_screen.dart';

/// `builder` маршрутов настроек: версию сборки и открыватель ссылок берёт из
/// `get_it`. Не зарегистрированы (тесты) — «—» и системный открыватель.
Widget buildSettingsScreen() {
  final getIt = GetIt.I;

  return SettingsScreen(
    info: getIt.isRegistered<AppInfo>() ? getIt<AppInfo>() : AppInfo.unknown,
    launcher: getIt.isRegistered<ExternalLinkLauncher>()
        ? getIt<ExternalLinkLauncher>()
        : const UrlLauncherExternalLinkLauncher(),
  );
}
