import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/platform/app_info.dart';
import 'package:mentorix_app/core/platform/external_link_launcher.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/widgets/app_back_button.dart';
import 'package:mentorix_app/core/widgets/large_title_sliver_app_bar.dart';
import 'package:mentorix_app/core/widgets/sliver_bottom_bar_inset.dart';
import 'package:mentorix_app/features/settings/presentation/widgets/about_section.dart';
import 'package:mentorix_app/features/settings/presentation/widgets/appearance_section.dart';
import 'package:mentorix_app/features/settings/presentation/widgets/language_section.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Настройки: крупный заголовок и секции «Оформление», «Язык», «О приложении».
/// Во вкладке «Профиль» клиента и отдельным экраном у тренера и администратора.
/// Тема и язык применяются сразу и запоминаются на устройстве.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    this.info = AppInfo.unknown,
    this.launcher = const UrlLauncherExternalLinkLauncher(),
  });

  /// Версия сборки для «О приложении».
  final AppInfo info;
  final ExternalLinkLauncher launcher;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        // Нижний отступ даёт `SliverBottomBarInset` (во вкладке «Профиль» под
        // панелью; вне оболочки — обычное нижнее поле).
        bottom: false,
        child: CustomScrollView(
          slivers: [
            LargeTitleSliverAppBar(
              title: l10n.settingsTitle,
              leading: const AppBackButton(fallbackLocation: RouteNames.profile),
            ),
            SliverToBoxAdapter(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: AppDimens.contentMaxWidth),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const AppearanceSection(),
                        const SizedBox(height: AppSpacing.xl),
                        const LanguageSection(),
                        const SizedBox(height: AppSpacing.xl),
                        AboutSection(info: info, launcher: launcher),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SliverBottomBarInset(),
          ],
        ),
      ),
    );
  }
}
