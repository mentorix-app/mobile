import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mentorix_app/features/today/data/cache/offline_read_cache_interceptor.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_http_adapter.dart';

void main() {
  test('программа читается из кэша без сети (MOB-7.3), 4xx не подменяется', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    var offline = false;
    var status = 200;
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = FakeHttpAdapter((options) async {
        if (offline) {
          throw DioException.connectionError(
            requestOptions: options,
            reason: 'offline',
          );
        }
        return jsonBody({'program': {'name': 'Сила'}}, status: status);
      })
      ..interceptors.add(OfflineReadCacheInterceptor(prefs));

    const path = '/client/trainers/t1/program';
    await dio.get<Object?>(path);

    offline = true;
    final cached = await dio.get<Object?>(path);
    expect((cached.data! as Map)['program'], {'name': 'Сила'});
    expect(cached.extra[OfflineReadCacheInterceptor.fromCacheKey], isTrue);

    // Не из списка — ошибка как есть.
    await expectLater(
      dio.get<Object?>('/client/trainers/t1/analytics'),
      throwsA(isA<DioException>()),
    );

    offline = false;
    status = 403;
    await expectLater(dio.get<Object?>(path), throwsA(isA<DioException>()));

    await OfflineReadCacheInterceptor(prefs).clear();
    offline = true;
    await expectLater(dio.get<Object?>(path), throwsA(isA<DioException>()));
  });
}
