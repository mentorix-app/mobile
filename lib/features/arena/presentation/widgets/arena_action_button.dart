import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/arena/presentation/theme/arena_palette.dart';

/// Кнопка действия Арены на Liquid Glass (`GlassButton.custom` пакета).
/// [accent] — главная кнопка Арены с заливкой `arena-gradient` (спека, раздел 5);
/// иначе — стекло с подписью цвета `foreground`.
///
/// TODO(arena): перейти на общий `AppButton` из `lib/core/widgets`, когда его
/// перенесёт агент shell.
class ArenaActionButton extends StatelessWidget {
  const ArenaActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.accent = false,
    this.loading = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool accent;
  final bool loading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final ext = context.themeExt;
    final enabled = onPressed != null && !loading;
    final color = accent ? ArenaPalette.onMedal : ext.foreground;
    final content = loading
        ? SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: color),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20, color: color),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          );

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: Opacity(
        opacity: enabled || loading ? 1 : 0.5,
        child: LayoutBuilder(
          builder: (context, constraints) => GlassButton.custom(
            onTap: () {
              if (enabled) onPressed!();
            },
            enabled: enabled,
            label: label,
            width: constraints.maxWidth,
            height: 52,
            shape: const LiquidRoundedSuperellipse(borderRadius: AppRadii.xl3),
            useOwnLayer: true,
            quality: GlassQuality.premium,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: accent ? ArenaPalette.gradient : null,
                borderRadius: BorderRadius.circular(AppRadii.xl3),
              ),
              child: SizedBox.expand(child: Center(child: content)),
            ),
          ),
        ),
      ),
    );
  }
}
