import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_button.dart';
import 'package:mentorix_app/core/widgets/app_dialog_action.dart';

/// Кнопки [AppAlertDialog] (подход Addicted Gym): две рядом, «Отмена» слева, пока
/// обе подписи целиком помещаются в половину ширины. Длиннее подпись, крупный
/// шрифт или третья кнопка — столбиком: главная сверху, «Отмена» внизу, как в iOS.
class AppDialogActions extends StatelessWidget {
  const AppDialogActions({super.key, required this.actions});

  final List<AppDialogAction> actions;

  @override
  Widget build(BuildContext context) {
    final destructive = context.themeExt.destructive;
    final style = Theme.of(context).textTheme.titleLarge;
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final half = (constraints.maxWidth - AppSpacing.sm) / 2;
        bool fits(AppDialogAction action) {
          final painter = TextPainter(
            text: TextSpan(text: action.label, style: style),
            textScaler: scaler,
            textDirection: direction,
            maxLines: 1,
          )..layout();
          final width = painter.width + AppSpacing.md * 2;
          painter.dispose();
          return width <= half;
        }

        final inRow = actions.length == 2 && actions.every(fits);
        final ordered = inRow
            ? actions
            : [
                ...actions.where((a) => !a.isCancel),
                ...actions.where((a) => a.isCancel),
              ];
        final buttons = [
          for (final action in ordered)
            AppButton(
              label: action.label,
              onPressed: action.onPressed,
              height: AppDimens.buttonHeightMd,
              variant: action.isPrimary
                  ? AppButtonVariant.primary
                  : AppButtonVariant.neutral,
              foregroundColor: action.isDestructive ? destructive : null,
            ),
        ];

        return inRow
            ? Row(
                spacing: AppSpacing.sm,
                children: [for (final b in buttons) Expanded(child: b)],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.sm,
                children: buttons,
              );
      },
    );
  }
}
