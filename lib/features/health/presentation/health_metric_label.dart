import 'package:flutter/material.dart';
import 'package:mentorix_app/features/health/domain/entities/health_metric.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

extension HealthMetricLabel on HealthMetric {
  String label(AppLocalizations l10n) => switch (this) {
    HealthMetric.steps => l10n.healthMetricSteps,
    HealthMetric.activeEnergy => l10n.healthMetricEnergy,
    HealthMetric.heartRate => l10n.healthMetricHeartRate,
    HealthMetric.sleep => l10n.healthMetricSleep,
    HealthMetric.weight => l10n.healthMetricWeight,
  };

  IconData get icon => switch (this) {
    HealthMetric.steps => Icons.directions_walk_rounded,
    HealthMetric.activeEnergy => Icons.local_fire_department_outlined,
    HealthMetric.heartRate => Icons.favorite_border_rounded,
    HealthMetric.sleep => Icons.bedtime_outlined,
    HealthMetric.weight => Icons.monitor_weight_outlined,
  };
}
