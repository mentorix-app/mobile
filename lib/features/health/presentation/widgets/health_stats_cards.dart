import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/health/domain/entities/health_stats.dart';
import 'package:mentorix_app/features/health/presentation/health_format.dart';
import 'package:mentorix_app/features/health/presentation/widgets/health_bar_chart.dart';
import 'package:mentorix_app/features/health/presentation/widgets/health_metric_card.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Показатели периода S-21: шаги с линией цели, сон, пульс покоя, вес.
class HealthStatsCards extends StatelessWidget {
  const HealthStatsCards({
    super.key,
    required this.stats,
    required this.stepsGoal,
  });

  final HealthStats stats;
  final int stepsGoal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brand = context.themeExt.brand;
    final dates = [for (final day in stats.days) day.date];
    final change = stats.weightChange;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HealthMetricCard(
          title: l10n.healthMetricSteps,
          badge: l10n.healthGoalShort(HealthFormat.number(l10n, stepsGoal)),
          value: HealthFormat.number(l10n, stats.averageSteps),
          note: l10n.healthAveragePerDay,
          chart: HealthBarChart(
            dates: dates,
            values: [for (final day in stats.days) day.steps],
            color: brand.success,
            goal: stepsGoal,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        HealthMetricCard(
          title: l10n.healthMetricSleep,
          value: HealthFormat.sleep(l10n, stats.averageSleepMinutes),
          note: l10n.healthAveragePerDay,
          chart: HealthBarChart(
            dates: dates,
            values: [for (final day in stats.days) day.sleepMinutes],
            color: brand.sky,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        HealthMetricCard(
          title: l10n.healthRestingHeartRate,
          value: HealthFormat.heartRate(l10n, stats.averageRestingHeartRate),
          note: l10n.healthAveragePerDay,
        ),
        const SizedBox(height: AppSpacing.md),
        HealthMetricCard(
          title: l10n.healthMetricWeight,
          value: HealthFormat.weight(l10n, stats.lastWeight),
          note: change == null
              ? l10n.healthLastWeight
              : HealthFormat.weightChange(l10n, change),
        ),
      ],
    );
  }
}
