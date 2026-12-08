import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Круглая кнопка таймера на Liquid Glass с подписью под ней («Пауза»,
/// «Финиш»). Главная — с заливкой `primary` под стеклом.
class TimerCircleButton extends StatelessWidget {
  const TimerCircleButton({
    super.key,
    required this.child,
    required this.caption,
    required this.onPressed,
    this.emphasized = false,
    this.semanticLabel,
  });

  static const size = 76.0;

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
        GlassButton.custom(
          onTap: onPressed,
          label: semanticLabel ?? caption,
          width: size,
          height: size,
          useOwnLayer: true,
          quality: GlassQuality.premium,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: emphasized ? ext.primary : ext.secondary.withValues(alpha: AppOpacity.half),
              shape: BoxShape.circle,
              border: Border.all(color: ext.border),
            ),
            child: Center(
              child: IconTheme(
                data: IconThemeData(color: foreground, size: AppDimens.iconXl),
                child: DefaultTextStyle(
                  style: (textTheme.titleMedium ?? const TextStyle()).copyWith(
                    color: foreground,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: FittedBox(child: child),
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
