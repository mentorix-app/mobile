/// Ошибки регистрации телефона. Пользователю не показываются: следующая попытка —
/// при возврате в приложение или при запуске.
sealed class PushFailure implements Exception {
  const PushFailure();
}

/// Нет связи, 429 или 5xx.
final class PushUnavailableFailure extends PushFailure {
  const PushUnavailableFailure();
}

/// Сессия закончилась или сервер не принял запрос.
final class PushRejectedFailure extends PushFailure {
  const PushRejectedFailure();
}
