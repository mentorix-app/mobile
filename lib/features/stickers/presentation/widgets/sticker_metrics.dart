/// Размеры стикера из раздела 5 спеки («Стикер (F6 и F11)»).
///
/// TODO(today): радиус 20 и обводка 4 — токены стикера, которых пока нет в
/// `globals.css`; перейти на них после слияния с веткой shell.
abstract final class StickerMetrics {
  static const radius = 20.0;
  static const outline = 4.0;
  static const emojiSize = 28.0;

  /// Загнутый правый нижний угол.
  static const fold = 18.0;

  /// Мини-стикер: эмодзи в белом круге, наклон −12°.
  static const miniSize = 20.0;
  static const miniEmojiSize = 11.0;
  static const miniTiltRadians = -0.21;
}
