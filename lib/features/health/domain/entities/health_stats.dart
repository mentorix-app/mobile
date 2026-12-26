import 'package:equatable/equatable.dart';
import 'package:mentorix_app/features/health/domain/entities/health_day.dart';
import 'package:mentorix_app/features/health/domain/entities/health_metric.dart';

/// Дни периода подряд, от старого к новому (день без данных — пустой), и
/// показатели по ним. Средние — только по дням, где данные есть.
class HealthStats extends Equatable {
  const HealthStats(this.days);

  final List<HealthDay> days;

  bool get isEmpty => days.every((day) => day.isEmpty);
  bool has(HealthMetric metric) => days.any((day) => day.has(metric));

  int? get averageSteps => _average((day) => day.steps);
  int? get averageSleepMinutes => _average((day) => day.sleepMinutes);
  int? get averageRestingHeartRate => _average((day) => day.restingHeartRate);

  double? get lastWeight => _weights.lastOrNull;

  /// Разница последнего и первого взвешивания; одно взвешивание — `null`.
  double? get weightChange {
    final weights = _weights;
    return weights.length < 2 ? null : weights.last - weights.first;
  }

  List<double> get _weights => [for (final day in days) ?day.weightKg];

  int? _average(int? Function(HealthDay) read) {
    final values = [for (final day in days) ?read(day)];
    if (values.isEmpty) return null;
    return (values.reduce((a, b) => a + b) / values.length).round();
  }

  @override
  List<Object?> get props => [days];
}
