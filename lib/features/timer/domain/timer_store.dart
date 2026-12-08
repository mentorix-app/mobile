import 'package:mentorix_app/features/timer/domain/timer_session.dart';

/// Хранилище таймера: запущенный таймер и выбор атлета (отсчёт, звук, отдых).
abstract interface class TimerStore {
  TimerSession? loadSession();
  Future<void> saveSession(TimerSession session);
  Future<void> clearSession();

  int? get countdownSec;
  Future<void> setCountdownSec(int value);

  bool get muted;
  Future<void> setMuted(bool value);

  int? get restSec;
  Future<void> setRestSec(int value);
}
