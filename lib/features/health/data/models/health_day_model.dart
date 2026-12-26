import 'package:mentorix_app/features/calendar/domain/calendar_date.dart';
import 'package:mentorix_app/features/health/domain/entities/health_day.dart';

/// День в формате `/client/health/daily`.
abstract final class HealthDayModel {
  /// Значения вне диапазонов сервера — «нет данных»: одно такое значение
  /// отклоняет весь пакет, и синхронизация не прошла бы никогда.
  static HealthDay fromMeasurements({
    required DateTime date,
    double? steps,
    double? activeEnergyKcal,
    double? restingHeartRate,
    double? avgHeartRate,
    int? sleepMinutes,
    double? weightKg,
  }) => HealthDay(
    date: date,
    steps: _whole(steps, 0, 200000),
    activeEnergyKcal: _whole(activeEnergyKcal, 0, 20000),
    restingHeartRate: _whole(restingHeartRate, 20, 250),
    avgHeartRate: _whole(avgHeartRate, 20, 250),
    sleepMinutes: _whole(sleepMinutes?.toDouble(), 0, 1440),
    weightKg: _weight(weightKg),
  );

  /// Запись без разборчивой даты — `null`, список её пропускает.
  static HealthDay? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final rawDate = json['date'];
    final date = CalendarDate.parse(rawDate is String ? rawDate : null);
    if (date == null) return null;
    double? number(String key) => switch (json[key]) {
      final num value => value.toDouble(),
      _ => null,
    };
    return fromMeasurements(
      date: date,
      steps: number('steps'),
      activeEnergyKcal: number('active_energy_kcal'),
      restingHeartRate: number('resting_heart_rate'),
      avgHeartRate: number('avg_heart_rate'),
      sleepMinutes: number('sleep_minutes')?.round(),
      weightKg: number('body_weight_kg'),
    );
  }

  static Map<String, Object?> toJson(HealthDay day) => {
    'date': CalendarDate.key(day.date),
    'steps': day.steps,
    'active_energy_kcal': day.activeEnergyKcal,
    'resting_heart_rate': day.restingHeartRate,
    'avg_heart_rate': day.avgHeartRate,
    'sleep_minutes': day.sleepMinutes,
    'body_weight_kg': day.weightKg,
  };

  static int? _whole(double? value, int min, int max) {
    if (value == null || !value.isFinite) return null;
    final rounded = value.round();
    return rounded < min || rounded > max ? null : rounded;
  }

  static double? _weight(double? value) {
    if (value == null || !value.isFinite) return null;
    final rounded = (value * 100).round() / 100;
    return rounded < 20 || rounded > 400 ? null : rounded;
  }
}
