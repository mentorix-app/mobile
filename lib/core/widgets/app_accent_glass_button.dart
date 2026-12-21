import 'package:flutter/material.dart';
import 'package:mentorix_app/core/widgets/app_button.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Матовая акцентная кнопка. Имя и параметры сохранены для совместимости;
/// визуальная часть общая с AppButton.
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

  /// Цвет мягкой заливки. `null` — `brand.sky`.
  final Color? color;

  /// Цвет подписи и иконки. `null` — `brand.skyText` (AA на фоне темы).
  final Color? textColor;
  final IconData? icon;
  final double height;
  final bool expand;
  final bool isLoading;
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeExt;
    final icon = this.icon;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth ?? double.infinity),
      child: AppButton(
        label: label,
        onPressed: onPressed,
        isLoading: isLoading,
        foregroundColor: textColor ?? tokens.brand.skyText,
        backgroundColor: Color.alphaBlend(
          (color ?? tokens.brand.sky).withValues(alpha: AppOpacity.soft),
          tokens.card,
        ),
        icon: icon == null ? null : Icon(icon),
        height: height,
        expand: expand,
      ),
    );
  }
}
