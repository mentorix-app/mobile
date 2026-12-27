import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_platform.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Переключатель, родной для платформы: `CupertinoSwitch` на iOS, Material
/// `Switch` на Android; цвета — токены темы. `onChanged: null` — неактивен.
class AppSwitch extends StatelessWidget {
  const AppSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    this.activeColor,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String semanticLabel;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeExt;
    final active = activeColor ?? tokens.primary;

    return Semantics(
      label: semanticLabel,
      child: AppPlatform.isCupertino(context)
          ? CupertinoSwitch(
              value: value,
              onChanged: onChanged,
              activeTrackColor: active,
              inactiveTrackColor: tokens.ring,
              thumbColor: value ? tokens.primaryForeground : tokens.card,
            )
          : Switch(
              value: value,
              onChanged: onChanged,
              activeTrackColor: active,
              activeThumbColor: tokens.primaryForeground,
              inactiveTrackColor: tokens.ring,
              inactiveThumbColor: tokens.card,
              trackOutlineColor: const WidgetStatePropertyAll(
                Colors.transparent,
              ),
            ),
    );
  }
}
