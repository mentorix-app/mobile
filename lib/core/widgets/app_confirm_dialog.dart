import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/widgets/app_dialog.dart';
import 'package:mentorix_app/core/widgets/app_dialog_scroll_body.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Подтверждение на стекле: «Отмена» и [confirmLabel]. [destructive] —
/// действие красное (удаление). Результат: `true` — подтвердили, `false` или
/// `null` — нет. [barrierDismissible] — касание вне окна закрывает его
/// (`null`). [body] — виджет под текстом (например, то, что уйдёт тренеру).
abstract final class AppConfirmDialog {
  static Future<bool?> show(
    BuildContext context, {
    required String title,
    required String content,
    required String confirmLabel,
    String? cancelLabel,
    bool destructive = false,
    Widget? body,
    bool barrierDismissible = false,
  }) {
    final l10n = AppLocalizations.of(context);

    return showAppDialog<bool>(
      context,
      barrierDismissible: barrierDismissible,
      builder: (dialogContext) => GlassDialog(
        title: title,
        // Текст и [body] прокручиваются внутри окна: у `GlassDialog` прокрутки
        // нет, и на узком экране с крупным шрифтом окно вылезало за экран.
        content: AppDialogScrollBody(message: content, body: body),
        actions: [
          GlassDialogAction(
            label: cancelLabel ?? l10n.cancelAction,
            onPressed: () => Navigator.pop(dialogContext, false),
          ),
          GlassDialogAction(
            label: confirmLabel,
            isPrimary: !destructive,
            isDestructive: destructive,
            onPressed: () => Navigator.pop(dialogContext, true),
          ),
        ],
      ),
    );
  }
}
