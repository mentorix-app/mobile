import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Кнопка на Liquid Glass для экранов программы и дня: «Таймер», «Внести
/// результат», «Открыть в YouTube», «Открыть». Подход — как `AppButton` в
/// addicted_gym: стекло `GlassButton.custom`, поверх тонкая граница и лёгкая
/// заливка, чтобы кнопка читалась и на ровном фоне; цвета — токены Mentorix.
///
/// TODO(shell): заменить на общую обёртку из `lib/core/widgets` (её переносит
/// ветка shell) при сборке — `docs/spec/decisions-program.md`, P-09.
class ProgramGlassButton extends StatelessWidget {
  const ProgramGlassButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.gradient,
    this.height = 44,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  /// Заливка под стеклом: у главной кнопки Арены — `arena-gradient`.
  final LinearGradient? gradient;
  final double height;

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeExt;
    final radius = BorderRadius.circular(height / 2);
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
      fontWeight: FontWeight.w600,
      color: tokens.foreground,
    );

    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, constraints) => GlassButton.custom(
          onTap: () {
            HapticFeedback.selectionClick();
            onPressed();
          },
          label: label,
          width: constraints.maxWidth.isFinite ? constraints.maxWidth : null,
          height: height,
          shape: LiquidRoundedSuperellipse(borderRadius: height / 2),
          useOwnLayer: true,
          quality: GlassQuality.premium,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: gradient == null ? tokens.card.withValues(alpha: 0.35) : null,
              gradient: gradient == null
                  ? null
                  : LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        for (final c in gradient!.colors)
                          c.withValues(alpha: 0.28),
                      ],
                    ),
              borderRadius: radius,
              border: Border.all(color: tokens.border),
            ),
            child: SizedBox.expand(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 18, color: tokens.foreground),
                      const SizedBox(width: AppSpacing.sm),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: style,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
