import 'package:flutter/widgets.dart';
import 'package:mentorix_app/core/widgets/app_confirm_dialog.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Подтверждение удаления аккаунта: что удалится и что восстановить нельзя.
/// Диалог на стекле (`AppConfirmDialog`), действие красное.
abstract final class DeleteAccountDialog {
  /// `true` — пользователь подтвердил удаление.
  static Future<bool> show(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await AppConfirmDialog.show(
      context,
      title: l10n.deleteAccountDialogTitle,
      content: l10n.deleteAccountDialogBody,
      confirmLabel: l10n.deleteAccountConfirmAction,
      destructive: true,
    );
    return confirmed ?? false;
  }
}
