/// Время таймера: «07:48», больше часа — «1:02:03». Обратный отсчёт округляется
/// вверх (на экране «0:01», пока не прошла последняя секунда), прямой — вниз.
String formatTimerMs(int ms, {bool roundUp = false}) {
  final safe = ms < 0 ? 0 : ms;
  final total = roundUp ? (safe + 999) ~/ 1000 : safe ~/ 1000;
  final hours = total ~/ 3600;
  final minutes = (total % 3600) ~/ 60;
  final seconds = (total % 60).toString().padLeft(2, '0');
  if (hours > 0) return '$hours:${minutes.toString().padLeft(2, '0')}:$seconds';
  return '${minutes.toString().padLeft(2, '0')}:$seconds';
}

/// Секунды параметра блока: «12:00», «0:40».
String formatTimerSec(int seconds) {
  final minutes = seconds ~/ 60;
  return '$minutes:${(seconds % 60).toString().padLeft(2, '0')}';
}
