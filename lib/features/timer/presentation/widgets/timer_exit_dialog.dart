import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// «Остановить таймер?» на Liquid Glass (`GlassDialog`, подход
/// `AppConfirmDialog` Addicted Gym). `true` — остановить.
class TimerExitDialog extends StatelessWidget {
  const TimerExitDialog({super.key});

  static Future<bool> show(BuildContext context) async =>
      await showGeneralDialog<bool>(
        context: context,
        barrierDismissible: false,
        barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
        // Затемнение — токен фона темы, а не свой цвет.
        barrierColor: context.themeExt.background.withValues(alpha: 0.6),
        // Прозрачный Material под стеклом: стиль текста приложения.
        pageBuilder: (_, _, _) => const Material(
          type: MaterialType.transparency,
          child: TimerExitDialog(),
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GlassDialog(
      title: l10n.timerExitTitle,
      message: l10n.timerExitBody,
      actions: [
        GlassDialogAction(
          label: l10n.timerExitCancel,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        GlassDialogAction(
          label: l10n.timerExitConfirm,
          isDestructive: true,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}
