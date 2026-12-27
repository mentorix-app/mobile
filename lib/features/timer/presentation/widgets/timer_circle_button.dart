import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Круглая матовая кнопка таймера с подписью под ней («Пауза»,
/// «Финиш»). Главная — с заливкой `primary`.
class TimerCircleButton extends StatelessWidget {
  const TimerCircleButton({
    super.key,
    required this.child,
    required this.caption,
    required this.onPressed,
    this.emphasized = false,
    this.semanticLabel,
  });

  final Widget child;
  final String caption;
  final VoidCallback onPressed;
  final bool emphasized;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ext = context.themeExt;
    final textTheme = Theme.of(context).textTheme;
    final foreground = emphasized ? ext.primaryForeground : ext.foreground;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          label: semanticLabel ?? caption,
          excludeSemantics: true,
          onTap: onPressed,
          child: Material(
            color: emphasized ? ext.primary : ext.secondary,
            shape: CircleBorder(side: BorderSide(color: ext.border)),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              child: SizedBox.square(
                dimension: AppDimens.timerButton,
                child: Center(
                  child: IconTheme(
                    data: IconThemeData(
                      color: foreground,
                      size: AppDimens.iconXl,
                    ),
                    child: DefaultTextStyle(
                      style: (textTheme.titleMedium ?? const TextStyle())
                          .copyWith(color: foreground),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        child: FittedBox(child: child),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        ExcludeSemantics(
          child: Text(
            caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelSmall?.copyWith(color: ext.mutedForeground),
          ),
        ),
      ],
    );
  }
}
