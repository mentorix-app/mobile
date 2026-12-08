import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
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
    this.onHealthSharing,
    this.onNotifications,
    this.onHealth,
    this.onLinkTelegram,
    this.onSettings,
  });

  final bool telegramLinked;
  final bool showHealth;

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

    return AppMenuGroup(
      children: [
        if (showHealth)
          AppMenuItem(
            icon: Icons.shield_rounded,
            accent: brand.navy,
            label: l10n.profileHealthSharing,
            value: l10n.profileValueSoon,
            onTap: onHealthSharing,
            showChevron: false,
          ),
        AppMenuItem(
          icon: Icons.notifications_rounded,
          accent: brand.medalBronze,
          label: l10n.profileNotifications,
          onTap: onNotifications,
          showChevron: false,
        ),
        if (showHealth)
          AppMenuItem(
            icon: Icons.favorite_rounded,
            accent: tokens.destructive,
            label: isIos ? l10n.profileHealthApple : l10n.profileHealthConnect,
            value: l10n.profileValueSoon,
            onTap: onHealth,
            showChevron: false,
          ),
        AppMenuItem(
          icon: Icons.send_rounded,
          accent: brand.skyDeep,
          label: l10n.profileTelegramLabel,
          value: telegramLinked ? l10n.profileTelegramLinked : null,
          subtitle: telegramLinked ? null : l10n.profileTelegramNotLinked,
          action: telegramLinked
              ? null
              : OutlinedButton(
                  onPressed: onLinkTelegram,
                  child: Text(l10n.profileTelegramLinkAction),
                ),
          showChevron: false,
        ),
        AppMenuItem(
          icon: Icons.settings_rounded,
          accent: tokens.chart3,
          label: l10n.settingsOpenAction,
          onTap: onSettings,
          showChevron: false,
        ),
      ],
    );
  }
}
