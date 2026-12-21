import 'package:flutter/cupertino.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Матовый переключатель, как в актуальном UI Addicted Gym.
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
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeExt;
    return Semantics(
      label: semanticLabel,
      child: CupertinoSwitch(
        value: value,
        onChanged: onChanged,
        activeTrackColor: activeColor ?? tokens.primary,
        inactiveTrackColor: tokens.muted,
        thumbColor: value ? tokens.primaryForeground : tokens.mutedForeground,
      ),
    );
  }
}
