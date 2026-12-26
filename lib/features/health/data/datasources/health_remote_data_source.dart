import 'package:dio/dio.dart';
import 'package:mentorix_app/core/config/api_endpoints.dart';
import 'package:mentorix_app/core/logging/app_logger.dart';
import 'package:mentorix_app/features/health/data/health_error_mapper.dart';
import 'package:mentorix_app/features/health/data/models/health_day_model.dart';
import 'package:mentorix_app/features/health/data/models/health_range_request.dart';
import 'package:mentorix_app/features/health/domain/entities/health_day.dart';
import 'package:mentorix_app/features/health/domain/failures/health_failure.dart';

/// `/client/health/daily`. Бросает только [HealthFailure].
class HealthRemoteDataSource {
  HealthRemoteDataSource({required Dio apiDio, required this.source})
    : _dio = apiDio;

  static const iosSource = 'ios_healthkit';
  static const androidSource = 'android_health_connect';

  /// Больше дней в одном пакете сервер не принимает.
  static const maxDaysPerPacket = 31;

  final Dio _dio;

  /// Откуда дни: [iosSource] или [androidSource].
  final String source;

  Future<void> put(List<HealthDay> days) => _guard(
    () => _dio.put<Object?>(
      ApiEndpoints.clientHealthDaily,
      data: {
        'source': source,
        'items': [for (final day in days) HealthDayModel.toJson(day)],
      },
    ),
  );

  Future<List<HealthDay>> get(HealthRangeRequest request) async {
    final data = await _guard(
      () => _dio.get<Object?>(
        ApiEndpoints.clientHealthDaily,
        queryParameters: request.toQueryParameters(),
      ),
    );
    final items = data is Map<String, dynamic> ? data['items'] : null;
    if (items is! List) throw const HealthUnknownFailure();
    return [for (final item in items) ?HealthDayModel.fromJson(item)];
  }

  Future<void> deleteAll() =>
      _guard(() => _dio.delete<Object?>(ApiEndpoints.clientHealthDaily));

  Future<Object?> _guard(Future<Response<Object?>> Function() action) async {
    try {
      return (await action()).data;
    } on DioException catch (e, st) {
      AppLogger.dioError(e, st);
      throw HealthErrorMapper.map(e);
    }
  }
}
