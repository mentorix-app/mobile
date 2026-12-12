import 'package:flutter/material.dart';
import 'package:mentorix_app/core/config/dashboard_config.dart';
import 'package:mentorix_app/core/platform/app_info.dart';
import 'package:mentorix_app/core/platform/external_link_launcher.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_menu_group.dart';
import 'package:mentorix_app/core/widgets/app_menu_item.dart';
import 'package:mentorix_app/core/widgets/app_snack_bar.dart';
import 'package:mentorix_app/features/settings/presentation/widgets/settings_section.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// «О приложении»: версия и номер сборки, Privacy и Terms на сайте
/// (`{DASHBOARD_URL}/{ru|en}/privacy`, `/terms`).
class AboutSection extends StatelessWidget {
  const AboutSection({super.key, required this.info, required this.launcher});

  final AppInfo info;
  final ExternalLinkLauncher launcher;

  /// Адрес страницы для языка [languageCode]; не `ru` — английская. `null` —
  /// адрес сайта не задан в сборке.
  static Uri? legalUri(String page, String languageCode, {Uri? base}) {
    base ??= DashboardConfig.parse();
    if (base == null) return null;
    final lang = languageCode == 'ru' ? 'ru' : 'en';
    final root = base.toString().replaceAll(RegExp(r'/+$'), '');
    return Uri.parse('$root/$lang/$page');
  }

  Future<void> _open(BuildContext context, String page) async {
    final l10n = AppLocalizations.of(context);
    final uri = legalUri(page, l10n.localeName);
    final opened = uri != null && await launcher.open(uri);
    if (!opened && context.mounted) {
      AppSnackBar.showError(context, l10n.settingsLinkOpenFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;

    return SettingsSection(
      title: l10n.settingsSectionAbout,
      child: AppMenuGroup(
        children: [
          AppMenuItem(
            icon: Icons.info_rounded,
            accent: tokens.brand.navy,
            label: l10n.settingsAboutVersion,
            value: info.label,
          ),
          AppMenuItem(
            icon: Icons.lock_rounded,
            accent: tokens.brand.skyDeep,
            label: l10n.settingsAboutPrivacy,
            onTap: () => _open(context, 'privacy'),
          ),
          AppMenuItem(
            icon: Icons.description_rounded,
            accent: tokens.chart3,
            label: l10n.settingsAboutTerms,
            onTap: () => _open(context, 'terms'),
          ),
        ],
      ),
    );
  }
}
