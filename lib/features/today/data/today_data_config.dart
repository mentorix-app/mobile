/// Флаги данных фич «Сегодня», календаря и стикеров.
abstract final class TodayDataConfig {
  /// Подделки вместо BE-6.x и BE-10.x, пока эндпоинтов нет на сервере.
  /// Переключается `--dart-define=TODAY_FAKE_DATA=false`.
  ///
  /// TODO(today): по умолчанию `false`, когда BE-6 и BE-10 выйдут на stage.
  static const useFakeData = bool.fromEnvironment(
    'TODAY_FAKE_DATA',
    defaultValue: true,
  );
}
