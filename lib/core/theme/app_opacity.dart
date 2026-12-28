/// Шкала прозрачности для `withValues(alpha:)` и `Opacity`: подложки-тинты,
/// границы, выключенные элементы. Решение приложения (в `globals.css` есть
/// только `border`/`input` тёмной темы — они в токенах), чисел в виджетах нет.
abstract final class AppOpacity {
  /// Еле заметный тинт: текущая неделя, выделенный день, фон предупреждения.
  static const double faint = 0.08;

  /// Тинт строки «это я», карточки ответа, тени стикера.
  static const double subtle = 0.12;

  /// Тинт чипа, выполненного дня, выбранного чипа.
  static const double soft = 0.16;

  /// Заливка выполненной ячейки, мягкая тень.
  static const double medium = 0.2;

  /// Граница тинта, стеклянная подложка кнопки.
  static const double strong = 0.35;

  /// Выключенный элемент.
  static const double disabled = 0.45;

  /// Полупрозрачная подложка (колесо времени, круглая кнопка); рамка блока по
  /// типу (`AppBlockTone.border`).
  static const double half = 0.5;

  /// Затемнение под диалогом.
  static const double scrim = 0.54;

  /// Второстепенный текст на цветной подложке.
  static const double secondary = 0.75;

  /// Иконка поверх картинки.
  static const double overlay = 0.9;
}
