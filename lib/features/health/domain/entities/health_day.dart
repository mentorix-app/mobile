import 'package:equatable/equatable.dart';
import 'package:mentorix_app/features/health/domain/entities/health_metric.dart';

/// Итоги одного календарного дня. `null` — данных нет (не ноль).
class HealthDay extends Equatable {
  const HealthDay({
    required this.date,
    this.steps,
    this.activeEnergyKcal,
    this.restingHeartRate,
    this.avgHeartRate,
    this.sleepMinutes,
    this.weightKg,
  });

  /// Полночь дня по местному времени.
  final DateTime date;
  final int? steps;
  final int? activeEnergyKcal;
  final int? restingHeartRate;
  final int? avgHeartRate;

  /// Ночь относится к дате пробуждения.
  final int? sleepMinutes;
  final double? weightKg;

  bool has(HealthMetric metric) => switch (metric) {
    HealthMetric.steps => steps != null,
    HealthMetric.activeEnergy => activeEnergyKcal != null,
    HealthMetric.heartRate => restingHeartRate != null || avgHeartRate != null,
    HealthMetric.sleep => sleepMinutes != null,
    HealthMetric.weight => weightKg != null,
  };

  bool get isEmpty => !HealthMetric.values.any(has);

  @override
  List<Object?> get props => [
    date,
    steps,
    activeEnergyKcal,
    restingHeartRate,
    avgHeartRate,
    sleepMinutes,
    weightKg,
  ];
}
