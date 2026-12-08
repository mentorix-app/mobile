import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Широкая кнопка таймера на Liquid Glass («Старт», «Записать результат»,
/// «Готово»). Подход — `AppButton` из Addicted Gym: стекло с тонкой границей
/// темы, чтобы кнопка читалась и на ровном фоне. Главная — с заливкой
/// `primary`. Своя, пока общая обёртка в `lib/core` не перенесена (shell);
/// при сборке заменяется на неё.
class TimerGlassButton extends StatelessWidget {
  const TimerGlassButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.primary = false,
  });

  static const height = 56.0;

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final ext = context.themeExt;
    final color = primary ? ext.primaryForeground : ext.foreground;
    final textStyle = Theme.of(context).textTheme.titleMedium?.copyWith(color: color);
    const radius = height / 2;
    return LayoutBuilder(
      builder: (context, constraints) => GlassButton.custom(
        onTap: onPressed,
        label: label,
        width: constraints.maxWidth,
        height: height,
        shape: const LiquidRoundedSuperellipse(borderRadius: radius),
        useOwnLayer: true,
        quality: GlassQuality.premium,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: primary ? ext.primary : ext.card.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: ext.border),
          ),
          child: SizedBox.expand(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: color),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textStyle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
