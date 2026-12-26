/// Цели колец на «Сегодня». Настраиваются только шаги (MOB-5.3); калории и сон —
/// фиксированные ориентиры, чтобы у кольца было, до чего расти.
abstract final class HealthGoals {
  static const int defaultSteps = 8000;
  static const int minSteps = 1000;
  static const int maxSteps = 100000;
  static const int activeEnergyKcal = 500;
  static const int sleepMinutes = 480;
}
