import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_button.dart';

/// Действие матового диалога; обработчик и результат задаёт вызывающий код.
class AppDialogAction {
  const AppDialogAction({
    required this.label,
    required this.onPressed,
    this.isPrimary = false,
    this.isDestructive = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isPrimary;
  final bool isDestructive;
}

/// Общая матовая поверхность: стандартный DialogTheme Mentorix, прокручиваемый
/// контент и адаптивный OverflowBar действий (узкие экраны, крупный шрифт).
class AppAlertDialog extends StatelessWidget {
  const AppAlertDialog({
    super.key,
    required this.title,
    this.message,
    this.content,
    required this.actions,
  });

  final String title;
  final String? message;
  final Widget? content;
  final List<AppDialogAction> actions;

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeExt;
    final message = this.message;
    final content = this.content;
    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.all(AppSpacing.lg),
      title: Text(title, textAlign: TextAlign.center),
      content: message == null && content == null
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (message != null)
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: tokens.mutedForeground,
                    ),
                  ),
                if (message != null && content != null)
                  const SizedBox(height: AppSpacing.md),
                ?content,
              ],
            ),
      actionsAlignment: MainAxisAlignment.center,
      actionsOverflowAlignment: OverflowBarAlignment.center,
      actionsOverflowButtonSpacing: AppSpacing.sm,
      actions: [
        for (final action in actions)
          AppButton(
            label: action.label,
            onPressed: action.onPressed,
            height: AppDimens.buttonHeightCompact,
            expand: false,
            variant: action.isPrimary
                ? AppButtonVariant.primary
                : AppButtonVariant.glass,
            foregroundColor: action.isDestructive ? tokens.destructive : null,
          ),
      ],
    );
  }
}
