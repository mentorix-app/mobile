/// Ошибки Health. Текста нет: сообщение подставляет слой представления
/// (`health_failure_message.dart`).
sealed class HealthFailure implements Exception {
  const HealthFailure();
}

/// Нет связи, таймаут соединения или ответа.
final class HealthNetworkFailure extends HealthFailure {
  const HealthNetworkFailure();
}

/// 503.
final class HealthServerUnavailableFailure extends HealthFailure {
  const HealthServerUnavailableFailure();
}

/// 429. Автоматически ничего не повторяется.
final class HealthTooManyRequestsFailure extends HealthFailure {
  const HealthTooManyRequestsFailure();
}

/// Токены не помогли: нужен вход.
final class HealthSessionExpiredFailure extends HealthFailure {
  const HealthSessionExpiredFailure();
}

/// Android: Health Connect не установлен или устарел.
final class HealthNotInstalledFailure extends HealthFailure {
  const HealthNotInstalledFailure();
}

/// На этом устройстве Health нет.
final class HealthNotSupportedFailure extends HealthFailure {
  const HealthNotSupportedFailure();
}

/// Пользователь не дал ни одного разрешения. На iOS система об отказе не
/// сообщает — там это просто пустые данные.
final class HealthAccessDeniedFailure extends HealthFailure {
  const HealthAccessDeniedFailure();
}

/// Health не ответил или вернул ошибку.
final class HealthReadFailure extends HealthFailure {
  const HealthReadFailure();
}

final class HealthUnknownFailure extends HealthFailure {
  const HealthUnknownFailure();
}
