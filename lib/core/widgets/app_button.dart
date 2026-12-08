import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Основная кнопка на стекле во всю ширину (`GlassButton.custom`), высота 56.
/// [onPressed] `null` — кнопка приглушена; [isLoading] — индикатор вместо
/// иконки, нажатия игнорируются. [foregroundColor] — цвет подписи (по
/// умолчанию `foreground`; для удаления — `destructive`). Из Addicted Gym.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.foregroundColor,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Color? foregroundColor;
  final Widget? icon;

  static const double height = 56;

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeExt;
    final enabled = onPressed != null && !isLoading;
    final color = foregroundColor ?? tokens.foreground;
    final icon = this.icon;

    final content = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: color),
          ),
          const SizedBox(width: 10),
        ] else if (icon != null) ...[
          IconTheme.merge(data: IconThemeData(color: color), child: icon),
          const SizedBox(width: 10),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );

    return Semantics(
      button: true,
      enabled: enabled,
      child: Opacity(
        opacity: onPressed == null && !isLoading ? 0.45 : 1,
        // Без LayoutBuilder: кнопка стоит и в `SliverFillRemaining`, который
        // спрашивает внутреннюю высоту. Ширину задаёт содержимое во всю ширину.
        child: GlassButton.custom(
          onTap: () {
            if (enabled) onPressed!();
          },
          label: label,
          height: height,
          shape: const LiquidRoundedSuperellipse(borderRadius: height / 2),
          useOwnLayer: true,
          quality: GlassQuality.premium,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: tokens.card.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(height / 2),
              border: Border.all(color: tokens.border),
            ),
            child: SizedBox(
              width: double.infinity,
              height: height,
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}
