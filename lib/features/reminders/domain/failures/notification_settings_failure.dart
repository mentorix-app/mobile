/// Ошибки серверных настроек уведомлений. Текста нет: сообщение подставляет слой
/// представления (`notification_settings_failure_message.dart`).
sealed class NotificationSettingsFailure implements Exception {
  const NotificationSettingsFailure();
}

/// Нет связи, таймаут соединения или ответа.
final class NotificationSettingsNetworkFailure
    extends NotificationSettingsFailure {
  const NotificationSettingsNetworkFailure();
}

/// 503.
final class NotificationSettingsServerUnavailableFailure
    extends NotificationSettingsFailure {
  const NotificationSettingsServerUnavailableFailure();
}

/// 429. Автоматически ничего не повторяется.
final class NotificationSettingsTooManyRequestsFailure
    extends NotificationSettingsFailure {
  const NotificationSettingsTooManyRequestsFailure();
}

/// Токены не помогли: нужен вход.
final class NotificationSettingsSessionExpiredFailure
    extends NotificationSettingsFailure {
  const NotificationSettingsSessionExpiredFailure();
}

final class NotificationSettingsUnknownFailure
    extends NotificationSettingsFailure {
  const NotificationSettingsUnknownFailure();
}
