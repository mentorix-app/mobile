import 'package:dio/dio.dart';
import 'package:mentorix_app/core/network/session_expired_exception.dart';
import 'package:mentorix_app/features/reminders/domain/failures/notification_settings_failure.dart';

/// Ошибка API → [NotificationSettingsFailure]. Своих кодов, меняющих текст, у
/// эндпоинта нет — достаточно статуса.
abstract final class NotificationSettingsErrorMapper {
  static const _networkTypes = {
    DioExceptionType.connectionTimeout,
    DioExceptionType.sendTimeout,
    DioExceptionType.receiveTimeout,
    DioExceptionType.connectionError,
  };

  static NotificationSettingsFailure map(DioException e) {
    if (e.error is SessionExpiredException) {
      return const NotificationSettingsSessionExpiredFailure();
    }
    if (_networkTypes.contains(e.type)) {
      return const NotificationSettingsNetworkFailure();
    }
    return switch (e.response?.statusCode) {
      401 => const NotificationSettingsSessionExpiredFailure(),
      429 => const NotificationSettingsTooManyRequestsFailure(),
      503 => const NotificationSettingsServerUnavailableFailure(),
      _ => const NotificationSettingsUnknownFailure(),
    };
  }
}
