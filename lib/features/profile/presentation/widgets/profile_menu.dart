import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/widgets/app_menu_group.dart';
import 'package:mentorix_app/core/widgets/app_menu_item.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Сгруппированный список профиля клиента (S-25): доступ тренеров к Health,
/// уведомления, Apple Health / Health Connect, Telegram, настройки. Строки
/// Health скрыты, если фича выключена флагом. Колбэк `null` — строка неактивна
/// (идёт удаление аккаунта). Шевронов нет, как у «Настроек» с 2026-11
/// (решение пользователя, af3bd5b): вся строка нажимается.
class ProfileMenu extends StatelessWidget {
  const ProfileMenu({
    super.key,
    required this.telegramLinked,
    required this.showHealth,
    required this.isIos,
    this.healthConnected = false,
    this.onHealthSharing,
    this.onNotifications,
    this.onHealth,
    this.onLinkTelegram,
    this.onSettings,
  });

  final bool telegramLinked;
  final bool showHealth;
  final bool healthConnected;

  /// Apple Health на iOS, Health Connect на Android.
  final bool isIos;
  final VoidCallback? onHealthSharing;
  final VoidCallback? onNotifications;
  final VoidCallback? onHealth;

  /// Привязка Telegram; у привязанного строка не нажимается (отвязки нет).
  final VoidCallback? onLinkTelegram;
  final VoidCallback? onSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final brand = tokens.brand;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppMenuGroup(
          children: [
            if (showHealth)
              AppMenuItem(
                icon: Icons.shield_outlined,
                accent: brand.navy,
                label: l10n.profileHealthSharing,
                onTap: onHealthSharing,
                showChevron: false,
              ),
            AppMenuItem(
              icon: Icons.notifications_outlined,
              accent: brand.medalBronze,
              label: l10n.profileNotifications,
              onTap: onNotifications,
              showChevron: false,
            ),
            if (showHealth)
              AppMenuItem(
                icon: Icons.favorite_border_rounded,
                accent: tokens.destructive,
                label: isIos
                    ? l10n.profileHealthApple
                    : l10n.profileHealthConnect,
                subtitle: healthConnected
                    ? l10n.healthStatusConnected
                    : l10n.healthStatusNotConnected,
                onTap: onHealth,
                showChevron: false,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        AppMenuGroup(
          children: [
            AppMenuItem(
              icon: Icons.send_outlined,
              accent: brand.skyDeep,
              label: l10n.profileTelegramLabel,
              subtitle: telegramLinked
                  ? l10n.profileTelegramLinked
                  : l10n.profileTelegramNotLinked,
              action: telegramLinked
                  ? null
                  : Text(
                      l10n.profileTelegramLinkAction,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: brand.skyText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
              onTap: telegramLinked ? null : onLinkTelegram,
              showChevron: false,
            ),
            AppMenuItem(
              icon: Icons.settings_outlined,
              accent: tokens.chart3,
              label: l10n.settingsOpenAction,
              onTap: onSettings,
              showChevron: false,
            ),
          ],
        ),
      ],
    );
  }
}
