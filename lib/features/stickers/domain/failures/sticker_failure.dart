/// Ошибки стикеров (BE-6.2…6.4). Текста нет: сообщение подставляет слой
/// представления (`sticker_failure_message.dart`).
sealed class StickerFailure implements Exception {
  const StickerFailure();
}

/// Нет сети: «Нет сети, стикер не сохранён» (MOB-6.6).
final class StickerNetworkFailure extends StickerFailure {
  const StickerNetworkFailure();
}

final class StickerServerUnavailableFailure extends StickerFailure {
  const StickerServerUnavailableFailure();
}

final class StickerTooManyRequestsFailure extends StickerFailure {
  const StickerTooManyRequestsFailure();
}

final class StickerSessionExpiredFailure extends StickerFailure {
  const StickerSessionExpiredFailure();
}

/// 400 `bad_request`: текст или дата нарушают R-6.2 / R-6.3.
final class StickerInvalidFailure extends StickerFailure {
  const StickerInvalidFailure();
}

final class StickerUnknownFailure extends StickerFailure {
  const StickerUnknownFailure();
}
