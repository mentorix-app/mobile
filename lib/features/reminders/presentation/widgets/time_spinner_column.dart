import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_glass_icon_button.dart';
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
          AppGlassIconButton(
            icon: Icons.keyboard_arrow_up,
            color: tokens.mutedForeground,
            
            onPressed: () => _tap(onIncrement),
            size: AppDimens.iconSpinner,
            semanticLabel: l10n.remindersTimeIncrease,
          ),
          Text(
            text,
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          AppGlassIconButton(
            icon: Icons.keyboard_arrow_down,
            color: tokens.mutedForeground,
            
            onPressed: () => _tap(onDecrement),
            size: AppDimens.iconSpinner,
            semanticLabel: l10n.remindersTimeDecrease,
          ),
        ],
      ),
    );
  }
}
