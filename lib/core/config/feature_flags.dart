/// Флаги фич v1.0 (спека, C-11). Пока локальные: значения по умолчанию из
/// сборки (`--dart-define`), позже их заменит ответ `GET /app/config`
/// (BE-8.1, MOB-8.1) — интерфейс останется тем же.
///
/// Флаг выключен — фича скрыта целиком: вкладки нет в оболочке, строки нет
/// в профиле.
class FeatureFlags {
  const FeatureFlags({
    this.today = true,
    this.arena = true,
    this.health = true,
    this.timers = true,
    this.stickers = true,
    this.useFakeData = false,
  });

  /// Из `--dart-define`: `FEATURE_TODAY`, `FEATURE_ARENA`, `FEATURE_HEALTH`,
  /// `FEATURE_TIMERS`, `FEATURE_STICKERS`, `USE_FAKE_DATA`. Не заданы — по
  /// умолчанию всё включено, данные настоящие (как у BE-8.1: нет переменной —
  /// флаг `true`).
  static const fromEnvironment = FeatureFlags(
    today: bool.fromEnvironment('FEATURE_TODAY', defaultValue: true),
    arena: bool.fromEnvironment('FEATURE_ARENA', defaultValue: true),
    health: bool.fromEnvironment('FEATURE_HEALTH', defaultValue: true),
    timers: bool.fromEnvironment('FEATURE_TIMERS', defaultValue: true),
    stickers: bool.fromEnvironment('FEATURE_STICKERS', defaultValue: true),
    useFakeData: bool.fromEnvironment('USE_FAKE_DATA'),
  );

  /// Вкладка «Сегодня» (S-08, F7).
  final bool today;

  /// Арена: вкладка, карточки в дне (`arena_enabled`).
  final bool arena;

  /// Health: строки профиля, сегмент «Здоровье» (`health_enabled`).
  final bool health;

  /// Таймеры (`timers_enabled`).
  final bool timers;

  /// Стикеры на день (`stickers_enabled`).
  final bool stickers;

  /// Fake-источники данных вместо API для фич, которых ещё нет на бэкенде
  /// (сводка программы в S-09 и др.). Только для разработки и показа.
  final bool useFakeData;
}
