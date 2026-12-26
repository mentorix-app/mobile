import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/health/presentation/widgets/health_ring_painter.dart';

/// Показатель дня на «Сегодня»: кольцо до цели с иконкой, под ним значение и
/// подпись. [progress] `null` — данных нет, видна только дорожка.
class HealthRing extends StatelessWidget {
  const HealthRing({
    super.key,
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
    required this.progress,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeExt;
    final textTheme = Theme.of(context).textTheme;

    return MergeSemantics(
      child: Column(
        children: [
          SizedBox.square(
            dimension: AppDimens.healthRing,
            child: CustomPaint(
              painter: HealthRingPainter(
                progress: (progress ?? 0).clamp(0, 1).toDouble(),
                strokeWidth: AppDimens.healthRingStroke,
                track: tokens.muted,
                color: color,
              ),
              child: Icon(
                icon,
                size: AppDimens.iconLg,
                color: tokens.mutedForeground,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: textTheme.titleSmall),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: textTheme.bodySmall?.copyWith(
                color: tokens.mutedForeground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
