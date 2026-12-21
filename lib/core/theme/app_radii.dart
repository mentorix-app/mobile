/// Радиусы из `globals.css`: `--radius: 0.625rem` = 10, остальные — множители.
abstract final class AppRadii {
  static const double sm = 6;
  static const double md = 8;
  static const double lg = 10;

  /// Единое скругление стандартных прямоугольных компонентов: карточек,
  /// кнопок, полей, модальных поверхностей и сегментов. Круглые элементы,
  /// декоративные стикеры и тонкие индикаторы сохраняют собственную форму.
  static const double component = lg;
  static const double xl = 14;
  static const double xl2 = 18;
  static const double xl3 = 22;
  static const double xl4 = 26;
}
