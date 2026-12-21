import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_confirm_dialog.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Подтверждение перед отправкой: отметку отменить и исправить результат нельзя.
/// Общий [AppConfirmDialog] на стекле; под текстом — результат, который увидит
/// тренер (этот виджет). `true` только по «Отметить»; «Назад» — `false`.
class ConfirmCompletionDialog extends StatelessWidget {
  const ConfirmCompletionDialog({super.key, required this.text});

  /// Результат в том виде, в каком он уйдёт на сервер.
  final String text;

  static Future<bool> show(BuildContext context, {required String text}) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await AppConfirmDialog.show(
      context,
      title: l10n.completeConfirmTitle,
      content: l10n.completeConfirmBody,
      confirmLabel: l10n.completeConfirmAction,
      cancelLabel: l10n.completeBackAction,
      body: ConfirmCompletionDialog(text: text),
      // Касание вне окна — тоже «Назад»: отметка не уходит.
      barrierDismissible: true,
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeExt;

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tokens.secondary,
          borderRadius: BorderRadius.circular(AppRadii.component),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: tokens.secondaryForeground,
            ),
          ),
        ),
      ),
    );
  }
}
