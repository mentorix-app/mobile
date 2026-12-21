import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// День недели напоминания — стеклянная кнопка, как `ProfileDayChip` Addicted
/// Gym. Стоит в `Expanded`: семь чипов делят ряд поровну.
class ReminderDayChip extends StatelessWidget {
  const ReminderDayChip({
    super.key,
    required this.label,
    required this.semanticLabel,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String semanticLabel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeExt;
    return LayoutBuilder(
      builder: (context, constraints) => Semantics(
        button: true,
        selected: selected,
        label: semanticLabel,
        excludeSemantics: true,
        child: GlassButton.custom(
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          label: semanticLabel,
          width: constraints.maxWidth,
          height: AppDimens.buttonHeightCompact,
          shape: const LiquidRoundedSuperellipse(borderRadius: AppRadii.component),
          useOwnLayer: true,
          quality: GlassQuality.premium,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: AppDimens.gapMicro),
            decoration: BoxDecoration(
              color: selected
                  ? tokens.primary.withValues(alpha: AppOpacity.soft)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadii.component),
              border: Border.all(
                color: selected ? tokens.primary : tokens.border,
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: selected ? tokens.foreground : tokens.mutedForeground,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
