import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Круглая матовая кнопка-иконка: «−» и «+», стрелки месяца, ✕ и звук таймера.
/// [semanticLabel] обязателен: подписи у иконки нет. `onPressed: null` —
/// неактивна. Подход — `AppRoundButton` Addicted Gym: в содержимом экранов стекла
/// нет, оно остаётся у нижней панели.
class AppRoundIconButton extends StatelessWidget {
  const AppRoundIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.color,
    this.size = AppDimens.buttonHeightCompact,
    this.iconSize = AppDimens.iconLg,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;

  /// Цвет иконки; `null` — `foreground`.
  final Color? color;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeExt;
    final enabled = onPressed != null;

    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      child: Opacity(
        opacity: enabled ? 1 : AppOpacity.disabled,
        child: Material(
          color: tokens.secondary,
          shape: CircleBorder(side: BorderSide(color: tokens.border)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox.square(
              dimension: size,
              child: Icon(
                icon,
                size: iconSize,
                color: color ?? tokens.foreground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
