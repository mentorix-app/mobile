import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';

/// Карточка показателя за период: название, значение, пояснение и график.
class HealthMetricCard extends StatelessWidget {
  const HealthMetricCard({
    super.key,
    required this.title,
    required this.value,
    this.note,
    this.badge,
    this.chart,
  });

  final String title;
  final String value;
  final String? note;

  /// Справа от названия: «цель 8 000».
  final String? badge;
  final Widget? chart;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final muted = textTheme.bodySmall?.copyWith(
      color: context.themeExt.mutedForeground,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: textTheme.titleSmall)),
                if (badge case final badge?) Text(badge, style: muted),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: AppSpacing.sm,
              children: [
                Text(value, style: textTheme.headlineSmall),
                if (note case final note?) Text(note, style: muted),
              ],
            ),
            if (chart case final chart?) ...[
              const SizedBox(height: AppSpacing.md),
              chart,
            ],
          ],
        ),
      ),
    );
  }
}
