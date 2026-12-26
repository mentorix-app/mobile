import 'package:equatable/equatable.dart';
import 'package:mentorix_app/features/health/domain/entities/health_stats.dart';
import 'package:mentorix_app/features/health/domain/failures/health_failure.dart';

/// Последние 7 или 30 дней, считая сегодня.
enum HealthPeriod {
  week(7),
  month(30);

  const HealthPeriod(this.days);
  final int days;
}

sealed class HealthStatsState extends Equatable {
  const HealthStatsState(this.period);
  final HealthPeriod period;

  @override
  List<Object?> get props => [period];
}

final class HealthStatsLoading extends HealthStatsState {
  const HealthStatsLoading(super.period);
}

final class HealthStatsFailed extends HealthStatsState {
  const HealthStatsFailed(super.period, this.failure);
  final HealthFailure failure;

  @override
  List<Object?> get props => [period, failure];
}

final class HealthStatsLoaded extends HealthStatsState {
  const HealthStatsLoaded(super.period, this.stats);
  final HealthStats stats;

  @override
  List<Object?> get props => [period, stats];
}
