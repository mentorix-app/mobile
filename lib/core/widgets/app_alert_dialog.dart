import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_dialog_action.dart';
import 'package:mentorix_app/core/widgets/app_dialog_actions.dart';

export 'package:mentorix_app/core/widgets/app_dialog_action.dart';

/// Матовый диалог приложения (подход Addicted Gym): заголовок, пояснение, при
/// необходимости [content] (поле ввода) и кнопки [AppDialogActions]. Поверхность —
/// `DialogTheme` Mentorix. На маленьком экране с крупным шрифтом прокручивается
/// текст, а кнопки остаются на месте; клавиатуру `Dialog` обходит сам.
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
    final dialogTheme = DialogTheme.of(context);
    final muted = context.themeExt.mutedForeground;

    return Dialog(
      insetPadding: const EdgeInsets.all(AppSpacing.xl),
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: title,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppDimens.dialogMaxWidth),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: dialogTheme.titleTextStyle,
                        ),
                        if (message case final message?) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            message,
                            textAlign: TextAlign.center,
                            style: dialogTheme.contentTextStyle?.copyWith(
                              color: muted,
                            ),
                          ),
                        ],
                        if (content case final content?) ...[
                          const SizedBox(height: AppSpacing.lg),
                          content,
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppDialogActions(actions: actions),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
