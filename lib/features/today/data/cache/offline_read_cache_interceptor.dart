import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:mentorix_app/core/logging/debug_log.dart';
import 'package:mentorix_app/features/today/data/cache/today_storage_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Кэш последнего ответа на устройстве для чтения без сети (MOB-7.3).
///
/// Перехватчик `Dio`, а не правка `WorkoutRemoteDataSource`: успешный `GET` из
/// списка [_cachedPaths] сохраняется как есть, а при ошибке **сети** тот же
/// запрос отвечает сохранённым телом — и существующие модели программы
/// разбирают его как обычный ответ. Ошибки сервера (4xx, 5xx) не подменяются:
/// «связи с тренером нет» должно оставаться ошибкой.
///
/// Включение — `dio.interceptors.add(OfflineReadCacheInterceptor(prefs))` на
/// основном `Dio` **после** `AuthInterceptor`. При выходе из аккаунта —
/// [clear]: в кэше данные пользователя.
class OfflineReadCacheInterceptor extends Interceptor {
  OfflineReadCacheInterceptor(this._prefs);

  final SharedPreferences _prefs;

  static const _tag = 'mentorix.offline';

  /// Отметка ответа из кэша в `Response.extra`.
  static const fromCacheKey = 'today_from_cache';

  static final _cachedPaths = [
    RegExp(r'^/client/trainers$'),
    RegExp(r'^/client/trainers/[^/]+/program$'),
    RegExp(r'^/client/completions$'),
    RegExp(r'^/client/stickers$'),
  ];

  static const _networkTypes = {
    DioExceptionType.connectionTimeout,
    DioExceptionType.sendTimeout,
    DioExceptionType.receiveTimeout,
    DioExceptionType.connectionError,
  };

  static bool isCacheable(RequestOptions options) =>
      options.method.toUpperCase() == 'GET' &&
      _cachedPaths.any((p) => p.hasMatch(Uri.parse(options.path).path));

  static String keyFor(RequestOptions options) {
    final query = options.queryParameters.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final suffix = query.isEmpty
        ? ''
        : '?${query.map((e) => '${e.key}=${e.value}').join('&')}';
    return '${TodayStorageKeys.offlineCachePrefix}${options.path}$suffix';
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    final options = response.requestOptions;
    final status = response.statusCode ?? 0;
    if (isCacheable(options) && status >= 200 && status < 300) {
      try {
        _prefs.setString(keyFor(options), jsonEncode(response.data));
      } on Object {
        DebugLog.write(_tag, 'not cached: ${options.path}');
      }
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final options = err.requestOptions;
    if (!_networkTypes.contains(err.type) || !isCacheable(options)) {
      handler.next(err);
      return;
    }

    final raw = _prefs.getString(keyFor(options));
    if (raw == null) {
      handler.next(err);
      return;
    }

    DebugLog.write(_tag, 'served from cache: ${options.path}');
    handler.resolve(
      Response<dynamic>(
        requestOptions: options,
        data: jsonDecode(raw),
        statusCode: 200,
        extra: {fromCacheKey: true},
      ),
    );
  }

  /// Стереть кэш (выход, удаление аккаунта).
  Future<void> clear() async {
    for (final key in _prefs.getKeys().toList()) {
      if (key.startsWith(TodayStorageKeys.offlineCachePrefix)) {
        await _prefs.remove(key);
      }
    }
  }
}
