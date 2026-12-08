import 'package:dio/dio.dart';
import 'package:mentorix_app/core/network/api_error_codes.dart';
import 'package:mentorix_app/core/network/session_expired_exception.dart';
import 'package:mentorix_app/features/calendar/domain/failures/completions_failure.dart';

/// Ошибка API → [CompletionsFailure]. Ветвление только по `code`; неизвестный
/// `code` — по HTTP-статусу. `message` не читается.
abstract final class CompletionsErrorMapper {
  static const _networkTypes = {
    DioExceptionType.connectionTimeout,
    DioExceptionType.sendTimeout,
    DioExceptionType.receiveTimeout,
    DioExceptionType.connectionError,
  };

  static CompletionsFailure map(DioException e) {
    if (e.error is SessionExpiredException) {
      return const CompletionsSessionExpiredFailure();
    }
    if (_networkTypes.contains(e.type)) return const CompletionsNetworkFailure();

    final status = e.response?.statusCode;
    if (status == null) return const CompletionsUnknownFailure();

    return switch (ApiErrorCodes.of(e.response)) {
      ApiErrorCodes.rateLimited => const CompletionsTooManyRequestsFailure(),
      ApiErrorCodes.missingAuthorization ||
      ApiErrorCodes.invalidToken ||
      ApiErrorCodes.invalidRefreshToken =>
        const CompletionsSessionExpiredFailure(),
      _ => switch (status) {
        400 => const CompletionsInvalidRequestFailure(),
        401 => const CompletionsSessionExpiredFailure(),
        404 => const CompletionsNotFoundFailure(),
        429 => const CompletionsTooManyRequestsFailure(),
        503 => const CompletionsServerUnavailableFailure(),
        _ => const CompletionsUnknownFailure(),
      },
    };
  }
}
