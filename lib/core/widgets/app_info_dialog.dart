import 'package:flutter/material.dart';
import 'package:mentorix_app/core/widgets/app_alert_dialog.dart';
import 'package:mentorix_app/core/widgets/app_dialog.dart';

/// Матовое сообщение с одной кнопкой [okLabel].
abstract final class AppInfoDialog {
  static Future<void> show(
    BuildContext context, {
    required String title,
    required String content,
    required String okLabel,
  }) => showAppDialog<void>(
    context,
    builder: (dialogContext) => AppAlertDialog(
      title: title,
      message: content,
      actions: [
        AppDialogAction(
          label: okLabel,
          isPrimary: true,
          onPressed: () => Navigator.pop(dialogContext),
        ),
      ],
    ),
  );
}
