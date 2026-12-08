/// Сигналы таймера: звук и вибрация. Реализация — в `data`, в тестах — фейк.
abstract interface class TimerFeedback {
  /// Старт работы после отсчёта.
  Future<void> start({required bool sound});

  /// Смена интервала (EMOM, работа / отдых).
  Future<void> phaseChange({required bool sound});

  /// Каждая из последних трёх секунд фазы.
  Future<void> tick({required bool sound});

  /// Конец: время вышло или нажат «Финиш».
  Future<void> end({required bool sound});
}

/// Экран не гаснет, пока таймер идёт (`wakelock_plus`).
abstract interface class ScreenAwake {
  Future<void> enable();
  Future<void> disable();
}

/// Локальное уведомление о границе интервала, пока приложение в фоне.
class TimerAlert {
  const TimerAlert({required this.at, required this.title, this.body = ''});

  final DateTime at;
  final String title;
  final String body;
}

/// Локальные уведомления таймера (`flutter_local_notifications`).
abstract interface class TimerNotifications {
  /// Спросить разрешение (там, где уведомление понадобится, — при старте).
  Future<void> requestPermission();

  /// Заменить запланированные уведомления таймера на [alerts].
  Future<void> schedule(List<TimerAlert> alerts);

  /// Снять все уведомления таймера (других фич не трогает).
  Future<void> cancelAll();
}
