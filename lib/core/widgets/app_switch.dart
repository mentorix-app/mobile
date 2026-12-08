import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Переключатель на стекле (`GlassSwitch`) с настройками, как в Addicted Gym
/// (50×28, свой слой): включённый — `primary` темы. [semanticLabel]
/// обязателен: у переключателя нет своей подписи.
class AppSwitch extends StatelessWidget {
  const AppSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    this.activeColor,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String semanticLabel;

  /// По умолчанию `primary` (инверсия в тёмной теме).
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    return GlassSwitch(
      value: value,
      onChanged: onChanged,
      activeColor: activeColor ?? context.themeExt.primary,
      useOwnLayer: true,
      quality: GlassQuality.premium,
      width: AppDimens.switchWidth,
      height: AppDimens.switchHeight,
      semanticLabel: semanticLabel,
    );
  }
}
