import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme.dart';

/// Маленькое превью выбранной темы: «экран» с карточкой и строками в цветах
/// самой темы. Для «Системной» — по яркости телефона. Для скринридера скрыто:
/// выбор озвучивает переключатель.
class ThemePreview extends StatelessWidget {
  const ThemePreview({super.key, required this.mode});

  final ThemeMode mode;

  @override
  Widget build(BuildContext context) {
    final dark = switch (mode) {
      ThemeMode.dark => true,
      ThemeMode.light => false,
      ThemeMode.system =>
        MediaQuery.platformBrightnessOf(context) == Brightness.dark,
    };
    final theme = dark ? AppTheme.dark : AppTheme.light;
    final scheme = theme.colorScheme;

    Widget line(double fraction, Color color) => FractionallySizedBox(
      widthFactor: fraction,
      child: SizedBox(
        height: AppDimens.themePreviewLine,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(AppRadii.sm),
          ),
        ),
      ),
    );

    return ExcludeSemantics(
      child: SizedBox(
        width: AppDimens.themePreviewWidth,
        height: AppDimens.themePreviewHeight,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(AppRadii.lg),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(AppRadii.md),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    line(0.7, scheme.onSurface),
                    const SizedBox(height: AppSpacing.xs),
                    line(0.45, scheme.onSurfaceVariant),
                    const SizedBox(height: AppSpacing.sm),
                    line(0.3, scheme.primary),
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
