/// Цвет стикера (D-29). В API — ключ.
enum StickerColor {
  yellow('yellow'),
  lime('lime'),
  sky('sky'),
  pink('pink'),
  violet('violet');

  const StickerColor(this.key);

  final String key;

  static const fallback = StickerColor.yellow;

  static StickerColor fromKey(String? key) {
    for (final color in values) {
      if (color.key == key) return color;
    }
    return fallback;
  }
}
