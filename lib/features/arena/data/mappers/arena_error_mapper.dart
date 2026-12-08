import 'package:dio/dio.dart';
import 'package:mentorix_app/core/logging/debug_log.dart';
import 'package:mentorix_app/core/network/api_error_codes.dart';
import 'package:mentorix_app/core/network/api_error_details.dart';
import 'package:mentorix_app/core/network/session_expired_exception.dart';
import 'package:mentorix_app/features/arena/data/arena_error_codes.dart';
import 'package:mentorix_app/features/arena/domain/failures/arena_failure.dart';

/// Ошибка API → [ArenaFailure]. Ветвление только по `code`; неизвестный `code`
/// (в том числе имена статусов) — по HTTP-статусу. На 429 ничего не повторяется.
abstract final class ArenaErrorMapper {
  static const _networkTypes = {
    DioExceptionType.connectionTimeout,
    DioExceptionType.sendTimeout,
    DioExceptionType.receiveTimeout,
    DioExceptionType.connectionError,
  };

  static ArenaFailure map(DioException e) {
    final failure = _resolve(e);
    if (!DebugLog.enabled) return failure;

    final response = e.response;
    return failure.withDetails(
      ApiErrorDetails(
        status: response?.statusCode,
        code: ApiErrorCodes.of(response),
        transport: response == null ? e.type.name : null,
      ),
    );
  }

  static ArenaFailure _resolve(DioException e) {
    if (e.error is SessionExpiredException) {
      return const ArenaSessionExpiredFailure();
    }
    if (_networkTypes.contains(e.type)) return const ArenaNetworkFailure();

    final status = e.response?.statusCode;
    if (status == null) return const ArenaUnknownFailure();

    final code = ApiErrorCodes.of(e.response);
    return (code == null ? null : fromCode(code)) ?? _fromStatus(status);
  }

  /// Известный `code` → ошибка; неизвестный → `null`.
  static ArenaFailure? fromCode(String code) => switch (code) {
    ArenaErrorCodes.leaderboardNotFound => const ArenaNotFoundFailure(),
    ArenaErrorCodes.invalidScore => const ArenaInvalidScoreFailure(),
    ArenaErrorCodes.leaderboardLocked => const ArenaLockedFailure(),
    ArenaErrorCodes.cannotReactOwnResult => const ArenaOwnResultFailure(),
    ApiErrorCodes.programChanged => const ArenaProgramChangedFailure(),
    ApiErrorCodes.rateLimited => const ArenaTooManyRequestsFailure(),
    ApiErrorCodes.missingAuthorization ||
    ApiErrorCodes.invalidToken ||
    ApiErrorCodes.invalidRefreshToken => const ArenaSessionExpiredFailure(),
    _ => null,
  };

  static ArenaFailure _fromStatus(int status) => switch (status) {
    429 => const ArenaTooManyRequestsFailure(),
    503 => const ArenaServerUnavailableFailure(),
    400 => const ArenaInvalidRequestFailure(),
    401 => const ArenaSessionExpiredFailure(),
    _ => const ArenaUnknownFailure(),
  };
}
