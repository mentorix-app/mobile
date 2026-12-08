/// Ошибки отметок календаря (BE-10.1, BE-10.4). Текста нет: сообщение
/// подставляет слой представления (`completions_failure_message.dart`).
sealed class CompletionsFailure implements Exception {
  const CompletionsFailure();
}

final class CompletionsNetworkFailure extends CompletionsFailure {
  const CompletionsNetworkFailure();
}

final class CompletionsServerUnavailableFailure extends CompletionsFailure {
  const CompletionsServerUnavailableFailure();
}

final class CompletionsTooManyRequestsFailure extends CompletionsFailure {
  const CompletionsTooManyRequestsFailure();
}

final class CompletionsSessionExpiredFailure extends CompletionsFailure {
  const CompletionsSessionExpiredFailure();
}

/// 400: неверный диапазон (больше 93 дней) — ошибка приложения.
final class CompletionsInvalidRequestFailure extends CompletionsFailure {
  const CompletionsInvalidRequestFailure();
}

/// 404 на `GET /client/completions/{id}`: чужая или недоступная отметка.
final class CompletionsNotFoundFailure extends CompletionsFailure {
  const CompletionsNotFoundFailure();
}

final class CompletionsUnknownFailure extends CompletionsFailure {
  const CompletionsUnknownFailure();
}
