import 'package:mentorix_app/core/network/api_error_details.dart';

/// Доменные ошибки Арены. Текста здесь нет: сообщение подставляет слой
/// представления (`arena_failure_message.dart`). Подтипы выбираются по `code`
/// из тела ответа (`ArenaErrorMapper`), не по тексту `message`.
sealed class ArenaFailure implements Exception {
  const ArenaFailure({this.details});

  /// Ответ сервера для debug-показа; в release `null`.
  final ApiErrorDetails? details;
}

/// Нет связи, таймаут соединения или ответа.
final class ArenaNetworkFailure extends ArenaFailure {
  const ArenaNetworkFailure({super.details});
}

/// 503.
final class ArenaServerUnavailableFailure extends ArenaFailure {
  const ArenaServerUnavailableFailure({super.details});
}

/// 429. Автоматически ничего не повторяется.
final class ArenaTooManyRequestsFailure extends ArenaFailure {
  const ArenaTooManyRequestsFailure({super.details});
}

/// Токены не помогли: нужен вход.
final class ArenaSessionExpiredFailure extends ArenaFailure {
  const ArenaSessionExpiredFailure({super.details});
}

/// 400 без более точного смысла.
final class ArenaInvalidRequestFailure extends ArenaFailure {
  const ArenaInvalidRequestFailure({super.details});
}

final class ArenaUnknownFailure extends ArenaFailure {
  const ArenaUnknownFailure({super.details});
}

/// 404 `leaderboard_not_found`: Арены нет, тренер её выключил или я больше не
/// участник — причину бэкенд не раскрывает.
final class ArenaNotFoundFailure extends ArenaFailure {
  const ArenaNotFoundFailure({super.details});
}

/// 400 `invalid_score`: поля не подходят к типу, вне диапазона, больше кэпа.
final class ArenaInvalidScoreFailure extends ArenaFailure {
  const ArenaInvalidScoreFailure({super.details});
}

/// 409 `program_changed`: версия назначения уже другая. Введённое значение
/// сохраняется, день перечитывает программу и предлагает отправить снова.
final class ArenaProgramChangedFailure extends ArenaFailure {
  const ArenaProgramChangedFailure({super.details});
}

/// 403 `leaderboard_locked`: 🔥 или жалоба без своего результата.
final class ArenaLockedFailure extends ArenaFailure {
  const ArenaLockedFailure({super.details});
}

/// 422 `cannot_react_own_result`.
final class ArenaOwnResultFailure extends ArenaFailure {
  const ArenaOwnResultFailure({super.details});
}

/// Копия ошибки с [details]. Список исчерпывающий.
extension ArenaFailureDetails on ArenaFailure {
  ArenaFailure withDetails(ApiErrorDetails? details) {
    if (details == null) return this;
    return switch (this) {
      ArenaNetworkFailure() => ArenaNetworkFailure(details: details),
      ArenaServerUnavailableFailure() => ArenaServerUnavailableFailure(
        details: details,
      ),
      ArenaTooManyRequestsFailure() => ArenaTooManyRequestsFailure(
        details: details,
      ),
      ArenaSessionExpiredFailure() => ArenaSessionExpiredFailure(
        details: details,
      ),
      ArenaInvalidRequestFailure() => ArenaInvalidRequestFailure(
        details: details,
      ),
      ArenaUnknownFailure() => ArenaUnknownFailure(details: details),
      ArenaNotFoundFailure() => ArenaNotFoundFailure(details: details),
      ArenaInvalidScoreFailure() => ArenaInvalidScoreFailure(details: details),
      ArenaProgramChangedFailure() => ArenaProgramChangedFailure(
        details: details,
      ),
      ArenaLockedFailure() => ArenaLockedFailure(details: details),
      ArenaOwnResultFailure() => ArenaOwnResultFailure(details: details),
    };
  }
}
