import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/widgets/app_dialog.dart';

/// Сообщение на стекле с одной кнопкой [okLabel].
abstract final class AppInfoDialog {
  static Future<void> show(
    BuildContext context, {
    required String title,
    required String content,
    required String okLabel,
  }) => showAppDialog<void>(
    context,
    builder: (dialogContext) => GlassDialog(
      title: title,
      message: content,
      actions: [
        GlassDialogAction(
          label: okLabel,
          isPrimary: true,
          onPressed: () => Navigator.pop(dialogContext),
        ),
      ],
    ),
  );
}
