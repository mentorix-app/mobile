import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/widgets/app_menu_group.dart';
import 'package:mentorix_app/core/widgets/app_menu_item.dart';
import 'package:mentorix_app/features/health/domain/entities/health_metric.dart';
import 'package:mentorix_app/features/health/domain/entities/health_stats.dart';
import 'package:mentorix_app/features/health/presentation/health_metric_label.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Что читает приложение. [stats] — данные за 30 дней: «есть данные / нет
/// данных». Само разрешение показать нельзя: HealthKit не говорит, на что
/// пользователь ответил отказом. `null` — без статуса.
class HealthMetricsList extends StatelessWidget {
  const HealthMetricsList({super.key, this.stats});

  final HealthStats? stats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stats = this.stats;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: AppMenuGroup(
        children: [
          for (final metric in HealthMetric.values)
            AppMenuItem(
              key: ValueKey(metric),
              icon: metric.icon,
              label: metric.label(l10n),
              value: stats == null
                  ? null
                  : stats.has(metric)
                  ? l10n.healthHasData
                  : l10n.healthNoData,
            ),
        ],
      ),
    );
  }
}
