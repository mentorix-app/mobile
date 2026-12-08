import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Колонка выбора времени: «вверх», двузначное значение, «вниз» (перенесено из
/// `TimeSpinnerColumn` Addicted Gym). Удержание не поддерживается нарочно.
class TimeSpinnerColumn extends StatelessWidget {
  const TimeSpinnerColumn({
    super.key,
    required this.value,
    required this.onIncrement,
    required this.onDecrement,
    required this.semanticsLabel,
  });

  final int value;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final String semanticsLabel;

  void _tap(VoidCallback action) {
    HapticFeedback.selectionClick();
    action();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final text = value.toString().padLeft(2, '0');
    return Semantics(
      label: semanticsLabel,
      value: text,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GlassIconButton(
            icon: Icon(Icons.keyboard_arrow_up, color: tokens.mutedForeground),
            onPressed: () => _tap(onIncrement),
            size: 40,
            useOwnLayer: true,
            quality: GlassQuality.premium,
            semanticLabel: l10n.remindersTimeIncrease,
          ),
          Text(
            text,
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          GlassIconButton(
            icon: Icon(Icons.keyboard_arrow_down, color: tokens.mutedForeground),
            onPressed: () => _tap(onDecrement),
            size: 40,
            useOwnLayer: true,
            quality: GlassQuality.premium,
            semanticLabel: l10n.remindersTimeDecrease,
          ),
        ],
      ),
    );
  }
}
