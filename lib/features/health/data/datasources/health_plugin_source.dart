import 'dart:async';

import 'package:health/health.dart';
import 'package:mentorix_app/core/logging/app_logger.dart';
import 'package:mentorix_app/features/calendar/domain/calendar_date.dart';
import 'package:mentorix_app/features/health/data/datasources/health_device_source.dart';
import 'package:mentorix_app/features/health/data/health_day_aggregator.dart';
import 'package:mentorix_app/features/health/data/health_sample.dart';
import 'package:mentorix_app/features/health/data/models/health_day_model.dart';
import 'package:mentorix_app/features/health/domain/entities/health_day.dart';
import 'package:mentorix_app/features/health/domain/failures/health_failure.dart';

/// Пакет `health`: только чтение (R-5.1), всё платформенное — здесь.
class HealthPluginSource implements HealthDeviceSource {
  HealthPluginSource({required this.isIos, Health? health})
    : _health = health ?? Health();

  final bool isIos;
  final Health _health;
  bool _configured = false;

  /// У HealthKit и Health Connect своего предела ожидания нет: запрос без
  /// ответа держал бы индикатор обновления вечно.
  static const _timeout = Duration(seconds: 20);

  /// Шаги и калории приходят суммами по часам: часы считаются от местной
  /// полуночи, поэтому переход на летнее время не сдвигает границу дня.
  static const _hourSeconds = 3600;

  List<HealthDataType> get _asleepTypes => isIos
      ? const [
          HealthDataType.SLEEP_ASLEEP,
          HealthDataType.SLEEP_LIGHT,
          HealthDataType.SLEEP_DEEP,
          HealthDataType.SLEEP_REM,
        ]
      : const [HealthDataType.SLEEP_SESSION];

  List<HealthDataType> get _awakeTypes => isIos
      ? const []
      : const [
          HealthDataType.SLEEP_AWAKE,
          HealthDataType.SLEEP_AWAKE_IN_BED,
          HealthDataType.SLEEP_OUT_OF_BED,
        ];

  @override
  Future<void> requestAccess() => _guard(() async {
    await _configure();
    if (!isIos) {
      switch (await _health.getHealthConnectSdkStatus()) {
        case HealthConnectSdkStatus.sdkAvailable:
          break;
        case HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired:
          await _health.installHealthConnect();
          throw const HealthNotInstalledFailure();
        case HealthConnectSdkStatus.sdkUnavailable || null:
          throw const HealthNotSupportedFailure();
      }
    }
    // iOS отвечает `true` и при отказе: какие данные закрыты, HealthKit не
    // говорит. Android — `true`, если дано хотя бы одно разрешение.
    final granted = await _health.requestAuthorization([
      HealthDataType.STEPS,
      HealthDataType.ACTIVE_ENERGY_BURNED,
      HealthDataType.RESTING_HEART_RATE,
      HealthDataType.HEART_RATE,
      HealthDataType.WEIGHT,
      ..._asleepTypes,
    ]);
    if (!granted) throw const HealthAccessDeniedFailure();
  });

  @override
  Future<List<HealthDay>> readDays(DateTime from, DateTime to) =>
      _guard(() async {
        await _configure();
        final start = CalendarDate.dateOnly(from);
        final dayAfter = CalendarDate.addDays(to, 1);
        final now = DateTime.now();
        final end = dayAfter.isAfter(now) ? now : dayAfter;

        // Суммы — первыми: на заблокированном iPhone они отвечают ошибкой, а
        // обычные замеры — пустым списком, и пустые дни стёрли бы данные.
        final steps = HealthDayAggregator.sum(
          await _hourly(HealthDataType.STEPS, start, end),
        );
        final energy = HealthDayAggregator.sum(
          await _hourly(HealthDataType.ACTIVE_ENERGY_BURNED, start, end),
        );
        // Среднее за день считаем сами: запрос плагина по интервалу для пульса
        // на Android отдаёт число замеров, на iOS просит несовместимую сумму.
        // По дню за раз — замеров с часов много.
        final heart = <DateTime, double>{};
        for (
          var day = start;
          day.isBefore(end);
          day = CalendarDate.addDays(day, 1)
        ) {
          final next = CalendarDate.addDays(day, 1);
          heart.addAll(
            HealthDayAggregator.average(
              await _samples(
                const [HealthDataType.HEART_RATE],
                day,
                next.isAfter(end) ? end : next,
              ),
            ),
          );
        }
        final resting = HealthDayAggregator.average(
          await _samples(const [HealthDataType.RESTING_HEART_RATE], start, end),
        );
        final weight = HealthDayAggregator.last(
          await _samples(const [HealthDataType.WEIGHT], start, end),
        );
        // Ночь первого дня началась накануне.
        final sleepFrom = CalendarDate.addDays(start, -1);
        final sleep = HealthDayAggregator.sleepMinutes(
          asleep: await _samples(_asleepTypes, sleepFrom, end),
          awake: await _samples(_awakeTypes, sleepFrom, end),
        );

        return [
          for (
            var day = start;
            day.isBefore(dayAfter);
            day = CalendarDate.addDays(day, 1)
          )
            HealthDayModel.fromMeasurements(
              date: day,
              steps: steps[day],
              activeEnergyKcal: energy[day],
              restingHeartRate: resting[day],
              avgHeartRate: heart[day],
              sleepMinutes: sleep[day],
              weightKg: weight[day],
            ),
        ];
      });

  Future<void> _configure() async {
    if (_configured) return;
    await _health.configure();
    _configured = true;
  }

  Future<List<HealthSample>> _hourly(
    HealthDataType type,
    DateTime from,
    DateTime to,
  ) async => _parse(
    await _health
        .getHealthIntervalDataFromTypes(
          startDate: from,
          endDate: to,
          types: [type],
          interval: _hourSeconds,
        )
        .timeout(_timeout),
  );

  Future<List<HealthSample>> _samples(
    List<HealthDataType> types,
    DateTime from,
    DateTime to,
  ) async => types.isEmpty
      ? const []
      : _parse(
          await _health
              .getHealthDataFromTypes(
                types: types,
                startTime: from,
                endTime: to,
              )
              .timeout(_timeout),
        );

  static List<HealthSample> _parse(List<HealthDataPoint> points) => [
    for (final point in points)
      if (point.value case final NumericHealthValue value)
        (
          from: point.dateFrom,
          to: point.dateTo,
          value: value.numericValue.toDouble(),
        ),
  ];

  /// Плагин бросает и `PlatformException`, и `UnsupportedError`, и свои типы:
  /// наружу — только [HealthFailure].
  static Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on HealthFailure {
      rethrow;
    } catch (e, st) {
      AppLogger.error('health read failed', e, st);
      throw const HealthReadFailure();
    }
  }
}
