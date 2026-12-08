/// Ключи `shared_preferences` фич «Сегодня», стикеров и напоминаний.
///
/// TODO(today): перенести в `StorageKeys` после слияния веток v1
/// (docs/spec/decisions-today.md).
abstract final class TodayStorageKeys {
  /// Префикс кэша ответов для чтения без сети (MOB-7.3). Дальше — путь запроса
  /// с параметрами.
  static const offlineCachePrefix = 'today_offline_cache:';

  /// Подсказка «Нажми на день, чтобы приклеить стикер» уже показана (MOB-6.3).
  static const stickerHintShown = 'today_sticker_hint_shown';
}
