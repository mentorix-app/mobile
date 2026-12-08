/// Ошибки блоков «Сегодня», которые берут данные из чужих фич (программа,
/// Арена). Текста нет: сообщение — в слое представления.
sealed class TodayFailure implements Exception {
  const TodayFailure();
}

final class TodayNetworkFailure extends TodayFailure {
  const TodayNetworkFailure();
}

final class TodaySessionExpiredFailure extends TodayFailure {
  const TodaySessionExpiredFailure();
}

/// Любая другая ошибка источника: блок предлагает повторить.
final class TodayUnavailableFailure extends TodayFailure {
  const TodayUnavailableFailure();
}
