import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Круглая кнопка-иконка на стекле (`GlassIconButton`). [semanticLabel]
/// обязателен: у иконки нет подписи. [tint] — подкраска круга. Из Addicted Gym.
class AppGlassIconButton extends StatelessWidget {
  const AppGlassIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.color,
    this.size = 44,
    this.iconSize = 20,
    this.tint,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final Color? color;
  final double size;
  final double iconSize;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final glyph = Icon(
      icon,
      size: iconSize,
      color: color ?? context.themeExt.foreground,
    );
    final tint = this.tint;

    return GlassIconButton(
      icon: tint == null
          ? glyph
          : Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: tint.withValues(alpha: AppOpacity.subtle),
                shape: BoxShape.circle,
                border: Border.all(
                  color: tint.withValues(alpha: AppOpacity.strong),
                ),
              ),
              child: glyph,
            ),
      onPressed: onPressed,
      size: size,
      useOwnLayer: true,
      quality: GlassQuality.premium,
      semanticLabel: semanticLabel,
    );
  }
}
