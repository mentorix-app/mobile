import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/workout/presentation/theme/program_palette.dart';

/// Карточка с рамкой `arena-gradient` (sky → lime, 135°, 1,5 px): комплекс
/// Арены. Заливка — `card` темы, радиус — как у обычной карточки.
class GradientBorderCard extends StatelessWidget {
  const GradientBorderCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
  });

  static const borderWidth = 1.5;

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final radius = Theme.of(context).cardTheme.shape is RoundedRectangleBorder
        ? (Theme.of(context).cardTheme.shape! as RoundedRectangleBorder)
              .borderRadius
              .resolve(Directionality.of(context))
        : BorderRadius.circular(AppRadii.xl);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: ProgramPalette.arenaGradient,
        borderRadius: radius,
      ),
      child: Padding(
        padding: const EdgeInsets.all(borderWidth),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: context.themeExt.card,
            borderRadius: radius - BorderRadius.circular(borderWidth),
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
