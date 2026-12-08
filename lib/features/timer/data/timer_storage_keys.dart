/// Ключи `shared_preferences` таймера.
///
/// Временно здесь, а не в `StorageKeys` (`lib/core/storage`): ядро меняет другая
/// ветка. При слиянии перенести в `StorageKeys` (docs/spec/decisions-timer.md).
/// Секретов среди них нет — только `shared_preferences`.
abstract final class TimerStorageKeys {
  /// Запущенный таймер (JSON `TimerSession`): переживает убийство приложения.
  static const session = 'timer_session';

  /// Отсчёт перед стартом, который атлет выбрал в прошлый раз (0, 5, 10).
  static const countdownSec = 'timer_countdown_sec';

  /// Звук таймера выключен.
  static const muted = 'timer_muted';

  /// Последняя длина таймера отдыха.
  static const restSec = 'timer_rest_sec';
}
