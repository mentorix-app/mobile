import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Акцентная кнопка на стекле: стекло, подкрашенное [color] (по умолчанию
/// `brand.sky`), подпись цветом для текста. [expand] — во всю ширину, иначе по
/// подписи (не шире [maxWidth]). Из Addicted Gym.
class AppAccentGlassButton extends StatelessWidget {
  const AppAccentGlassButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color,
    this.textColor,
    this.icon,
    this.height = 52,
    this.expand = true,
    this.isLoading = false,
    this.maxWidth,
  });

  final String label;
  final VoidCallback onPressed;

  /// Подкраска стекла. `null` — `brand.sky`.
  final Color? color;

  /// Цвет подписи и иконки. `null` — `brand.skyText` (AA на фоне темы).
  final Color? textColor;
  final IconData? icon;
  final double height;
  final bool expand;
  final bool isLoading;
  final double? maxWidth;

  static const _iconGap = 8.0;

  @override
  Widget build(BuildContext context) {
    final brand = context.themeExt.brand;
    final tint = color ?? brand.sky;
    final ink = textColor ?? brand.skyText;
    final iconSize = height >= 50 ? 22.0 : 20.0;
    final padding = expand ? 16.0 : 14.0;
    final labelStyle = Theme.of(context).textTheme.labelLarge?.copyWith(
      color: ink,
      fontSize: height >= 50 ? 17 : 16,
      fontWeight: FontWeight.w700,
    );
    final icon = this.icon;

    Widget button(double width) => GlassButton.custom(
      onTap: () {
        if (!isLoading) onPressed();
      },
      label: label,
      width: width,
      height: height,
      shape: LiquidRoundedSuperellipse(borderRadius: height / 2),
      useOwnLayer: true,
      quality: GlassQuality.premium,
      child: SizedBox.expand(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tint.withValues(alpha: AppOpacity.soft),
            borderRadius: BorderRadius.circular(height / 2),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: padding),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isLoading) ...[
                  SizedBox.square(
                    dimension: iconSize - 4,
                    child: CircularProgressIndicator(strokeWidth: AppDimens.borderThick, color: ink),
                  ),
                  const SizedBox(width: _iconGap),
                ] else if (icon != null) ...[
                  Icon(icon, size: iconSize, color: ink),
                  const SizedBox(width: _iconGap),
                ],
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(label, maxLines: 1, style: labelStyle),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (expand) {
      return LayoutBuilder(
        builder: (context, constraints) => button(constraints.maxWidth),
      );
    }

    final painter = TextPainter(
      text: TextSpan(text: label, style: labelStyle),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width =
        painter.width + padding * 2 + (icon == null ? 0 : iconSize + _iconGap) + 2;
    painter.dispose();
    final cap = maxWidth;
    return button((cap != null && width > cap ? cap : width).ceilToDouble());
  }
}
