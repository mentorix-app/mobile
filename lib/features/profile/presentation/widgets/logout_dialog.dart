import 'package:flutter/widgets.dart';
import 'package:mentorix_app/core/widgets/app_confirm_dialog.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Подтверждение выхода: «Выйти» стоит рядом с нижней панелью, и случайное
/// касание не должно заканчивать сессию. Шаг — из Addicted Gym
/// (`ProfileSignOutItem`).
abstract final class LogoutDialog {
  /// `true` — пользователь подтвердил выход.
  static Future<bool> show(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await AppConfirmDialog.show(
      context,
      title: l10n.logoutDialogTitle,
      content: l10n.logoutDialogBody,
      confirmLabel: l10n.logoutAction,
      destructive: true,
    );
    return confirmed ?? false;
  }
}
