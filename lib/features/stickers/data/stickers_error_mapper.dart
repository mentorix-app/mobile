import 'package:dio/dio.dart';
import 'package:mentorix_app/core/network/api_error_codes.dart';
import 'package:mentorix_app/core/network/session_expired_exception.dart';
import 'package:mentorix_app/features/stickers/domain/failures/sticker_failure.dart';

/// Ошибка API → [StickerFailure]. Только по `code`, иначе по статусу.
abstract final class StickersErrorMapper {
  static const _networkTypes = {
    DioExceptionType.connectionTimeout,
    DioExceptionType.sendTimeout,
    DioExceptionType.receiveTimeout,
    DioExceptionType.connectionError,
  };

  static StickerFailure map(DioException e) {
    if (e.error is SessionExpiredException) {
      return const StickerSessionExpiredFailure();
    }
    if (_networkTypes.contains(e.type)) return const StickerNetworkFailure();

    final status = e.response?.statusCode;
    if (status == null) return const StickerUnknownFailure();

    return switch (ApiErrorCodes.of(e.response)) {
      ApiErrorCodes.rateLimited => const StickerTooManyRequestsFailure(),
      ApiErrorCodes.missingAuthorization ||
      ApiErrorCodes.invalidToken ||
      ApiErrorCodes.invalidRefreshToken => const StickerSessionExpiredFailure(),
      _ => switch (status) {
        400 => const StickerInvalidFailure(),
        401 => const StickerSessionExpiredFailure(),
        429 => const StickerTooManyRequestsFailure(),
        503 => const StickerServerUnavailableFailure(),
        _ => const StickerUnknownFailure(),
      },
    };
  }
}
