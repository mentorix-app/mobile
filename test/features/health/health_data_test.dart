import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/core/config/api_endpoints.dart';
import 'package:mentorix_app/features/health/data/datasources/health_device_source.dart';
import 'package:mentorix_app/features/health/data/datasources/health_remote_data_source.dart';
import 'package:mentorix_app/features/health/data/health_day_aggregator.dart';
import 'package:mentorix_app/features/health/data/health_sample.dart';
import 'package:mentorix_app/features/health/data/models/health_day_model.dart';
import 'package:mentorix_app/features/health/data/models/health_range_request.dart';
import 'package:mentorix_app/features/health/data/repositories/health_repository_impl.dart';
import 'package:mentorix_app/features/health/domain/entities/health_day.dart';
import 'package:mentorix_app/features/health/domain/entities/health_stats.dart';
import 'package:mentorix_app/features/health/domain/failures/health_failure.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_cubit.dart';
import 'package:mentorix_app/features/health/presentation/cubit/health_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_health_repository.dart';
import '../../helpers/fake_http_adapter.dart';

class _Device implements HealthDeviceSource {
  final reads = <(DateTime, DateTime)>[];
  Set<DateTime>? withData;
  HealthFailure? failure;
  Completer<void>? gate;

  @override
  Future<void> requestAccess() async {
    if (failure case final failure?) throw failure;
  }

  @override
  Future<List<HealthDay>> readDays(DateTime from, DateTime to) async {
    reads.add((from, to));
    await gate?.future;
    if (failure case final failure?) throw failure;
    return [
      for (
        var d = from;
        !d.isAfter(to);
        d = DateTime(d.year, d.month, d.day + 1)
      )
        HealthDay(
          date: d,
          steps: withData == null || withData!.contains(d) ? 100 : null,
        ),
    ];
  }
}

void main() {
  HealthSample at(DateTime from, Duration length, [double value = 0]) =>
      (from: from, to: from.add(length), value: value);
  final d24 = DateTime(2026, 11, 24);

  group('итоги дня', () {
    test('сон: источники объединяются, пробуждение вычитается, дата — утро', () {
      final result = HealthDayAggregator.sleepMinutes(
        asleep: [
          at(DateTime(2026, 11, 23, 23), const Duration(hours: 4)),
          at(DateTime(2026, 11, 24, 1), const Duration(hours: 6)),
          // Днём ещё час — та же дата.
          at(DateTime(2026, 11, 24, 14), const Duration(hours: 1)),
        ],
        awake: [at(DateTime(2026, 11, 24, 3), const Duration(minutes: 20))],
      );
      expect(result, {d24: 8 * 60 - 20 + 60});
    });

    test('сон до полуночи с коротким перерывом — одна ночь', () {
      final result = HealthDayAggregator.sleepMinutes(
        asleep: [
          at(DateTime(2026, 11, 23, 22), const Duration(minutes: 90)),
          at(DateTime(2026, 11, 24, 0, 30), const Duration(hours: 5)),
        ],
      );
      expect(result, {d24: 90 + 300});
    });

    test('сумма, среднее, последний замер', () {
      final samples = [
        at(DateTime(2026, 11, 24, 20), Duration.zero, 80),
        at(DateTime(2026, 11, 24, 8), Duration.zero, 60),
      ];
      expect(HealthDayAggregator.sum(samples)[d24], 140);
      expect(HealthDayAggregator.average(samples)[d24], 70);
      expect(HealthDayAggregator.last(samples)[d24], 80);
    });

    test('нули Health Connect без данных — не «0 шагов»', () {
      final samples = [
        for (var hour = 0; hour < 24; hour++)
          at(DateTime(2026, 11, 24, hour), const Duration(hours: 1)),
        at(DateTime(2026, 11, 25, 9), const Duration(hours: 1)),
        at(DateTime(2026, 11, 25, 10), const Duration(hours: 1), 700),
      ];
      expect(HealthDayAggregator.sum(samples), {DateTime(2026, 11, 25): 700});
    });

    test('значение вне диапазона сервера — нет данных', () {
      final day = HealthDayModel.fromMeasurements(
        date: d24,
        steps: 200001,
        activeEnergyKcal: 511.6,
        avgHeartRate: 19,
        sleepMinutes: 1441,
        weightKg: 78.456,
      );
      expect(day, HealthDay(date: d24, activeEnergyKcal: 512, weightKg: 78.46));
    });

    test('средние — только по дням с данными', () {
      final stats = HealthStats([
        HealthDay(date: d24, steps: 100, weightKg: 80),
        HealthDay(date: DateTime(2026, 11, 25)),
        HealthDay(date: DateTime(2026, 11, 26), steps: 300, weightKg: 79),
      ]);
      expect(stats.averageSteps, 200);
      expect(stats.averageSleepMinutes, isNull);
      expect(stats.lastWeight, 79);
      expect(stats.weightChange, -1);
    });
  });

  (HealthRemoteDataSource, FakeHttpAdapter) remote([FakeResponder? responder]) {
    final adapter = FakeHttpAdapter(
      responder ?? (_) async => jsonBody('', status: 204),
    );
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = adapter;
    return (
      HealthRemoteDataSource(
        apiDio: dio,
        source: HealthRemoteDataSource.iosSource,
      ),
      adapter,
    );
  }

  group('API', () {
    test('GET: параметры, null и мусор не роняют разбор', () async {
      final (source, adapter) = remote(
        (_) async => jsonBody({
          'items': [
            {'date': '2026-11-24', 'steps': 9120, 'sleep_minutes': null},
            {'date': 'x', 'steps': 1},
            7,
          ],
        }),
      );
      final days = await source.get(
        HealthRangeRequest(from: d24, to: DateTime(2026, 11, 30)),
      );
      expect(days, [HealthDay(date: d24, steps: 9120)]);
      expect(adapter.requests.single.queryParameters, {
        'from': '2026-11-24',
        'to': '2026-11-30',
      });
    });

    test('ошибки — по статусу', () async {
      for (final (status, matcher) in [
        (401, isA<HealthSessionExpiredFailure>()),
        (429, isA<HealthTooManyRequestsFailure>()),
        (503, isA<HealthServerUnavailableFailure>()),
        (400, isA<HealthUnknownFailure>()),
      ]) {
        final (source, _) = remote(
          (_) async => jsonBody({'code': 'x', 'message': 'y'}, status: status),
        );
        await expectLater(source.deleteAll(), throwsA(matcher));
      }
    });
  });

  group('синхронизация', () {
    late SharedPreferences prefs;
    late _Device device;
    late FakeHttpAdapter adapter;
    late HealthRepositoryImpl repository;
    String? user;
    var now = DateTime(2026, 11, 30, 10);

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      device = _Device();
      user = 'u1';
      now = DateTime(2026, 11, 30, 10);
      final (source, http) = remote();
      adapter = http;
      repository = HealthRepositoryImpl(
        device: device,
        remote: source,
        prefs: prefs,
        userId: () => user,
        now: () => now,
      );
    });

    List<Object?> dates(int request) => [
      for (final item in (adapter.requests[request].data as Map)['items'] as List)
        (item as Map)['date'],
    ];

    test('не подключено — ничего не читает', () async {
      await repository.sync();
      expect(device.reads, isEmpty);
    });

    test('первая — 30 дней без пустых, дальше — минус 2 дня с пустыми', () async {
      device.withData = {d24, DateTime(2026, 11, 30)};
      await repository.connect();
      await repository.sync();
      expect(device.reads.single, (DateTime(2026, 11), DateTime(2026, 11, 30)));
      expect(dates(0), ['2026-11-24', '2026-11-30']);
      expect((adapter.requests.first.data as Map)['source'], 'ios_healthkit');
      expect(repository.lastSyncAt, now);

      now = DateTime(2026, 12, 1, 9);
      await repository.sync();
      expect(dates(1), ['2026-11-28', '2026-11-29', '2026-11-30', '2026-12-01']);
    });

    test('долгий перерыв — пакетами не больше 31 дня', () async {
      await repository.connect();
      await repository.sync();
      now = DateTime(2027, 1, 20);
      await repository.sync();
      expect(dates(1), hasLength(31));
      expect(dates(1).first, '2026-11-28');
      expect(dates(2).last, '2027-01-20');
    });

    test('ошибка чтения — ничего не отправлено, дата прежняя', () async {
      await repository.connect();
      device.failure = const HealthReadFailure();
      await expectLater(repository.sync(), throwsA(isA<HealthReadFailure>()));
      expect(adapter.requests, isEmpty);
      expect(repository.lastSyncAt, isNull);
    });

    test('удаление ждёт идущую синхронизацию: после DELETE записи нет', () async {
      await repository.connect();
      device.gate = Completer();
      final sync = repository.sync();
      final delete = repository.deleteServerData();
      device.gate!.complete();
      await Future.wait([sync, delete]);
      expect(adapter.requests.map((r) => r.method), ['DELETE']);
      expect(adapter.requests.single.path, ApiEndpoints.clientHealthDaily);
      expect(repository.isConnected, isFalse);
    });

    test('сменился аккаунт — чужие данные не уходят, подключение своё', () async {
      await repository.connect();
      device.gate = Completer();
      final sync = repository.sync();
      user = 'u2';
      device.gate!.complete();
      await sync;
      expect(adapter.requests, isEmpty);
      expect(repository.isConnected, isFalse);
    });
  });

  group('HealthCubit', () {
    test('возврат в приложение: свежая синхронизация не повторяется', () async {
      final repository = FakeHealthRepository()..connected = true;
      final cubit = HealthCubit(repository);
      addTearDown(cubit.close);
      await cubit.refresh(ifStale: true);
      await cubit.refresh(ifStale: true);
      expect(repository.syncCalls, 1);
      await cubit.refresh();
      expect(repository.syncCalls, 2);
    });

    test('ошибка синхронизации — в состоянии, без уведомления', () async {
      final repository = FakeHealthRepository()
        ..connected = true
        ..syncFailure = const HealthNetworkFailure();
      final cubit = HealthCubit(repository);
      addTearDown(cubit.close);
      await cubit.refresh();
      expect(cubit.state.syncFailed, isTrue);
      expect(cubit.state.noticeCount, 0);
    });

    test('удаление не дошло: отключено, ошибка показана', () async {
      final repository = FakeHealthRepository()
        ..connected = true
        ..deleteFailure = const HealthNetworkFailure();
      final cubit = HealthCubit(repository);
      addTearDown(cubit.close);
      await cubit.deleteServerData();
      expect(cubit.state.connected, isFalse);
      expect(cubit.state.notice, HealthNotice.failure);
      expect(cubit.state.failure, isA<HealthNetworkFailure>());
    });
  });
}
