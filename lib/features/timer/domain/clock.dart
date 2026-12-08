/// Источник текущего времени. Таймер считает всё от момента старта по этим
/// часам, поэтому в тестах подменяется на ручные часы.
abstract interface class Clock {
  DateTime now();
}

/// Настоящие часы устройства.
class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}
