import 'package:dio/dio.dart';
import 'package:mentorix_app/core/network/session_expired_exception.dart';
import 'package:mentorix_app/features/health/domain/failures/health_failure.dart';

/// Ошибка API → [HealthFailure]. Кодов, меняющих текст, у эндпоинта нет —
/// достаточно статуса.
abstract final class HealthErrorMapper {
  static const _networkTypes = {
    DioExceptionType.connectionTimeout,
    DioExceptionType.sendTimeout,
    DioExceptionType.receiveTimeout,
    DioExceptionType.connectionError,
  };

  static HealthFailure map(DioException e) {
    if (e.error is SessionExpiredException) {
      return const HealthSessionExpiredFailure();
    }
    if (_networkTypes.contains(e.type)) return const HealthNetworkFailure();
    return switch (e.response?.statusCode) {
      401 => const HealthSessionExpiredFailure(),
      429 => const HealthTooManyRequestsFailure(),
      503 => const HealthServerUnavailableFailure(),
      _ => const HealthUnknownFailure(),
    };
  }
}
