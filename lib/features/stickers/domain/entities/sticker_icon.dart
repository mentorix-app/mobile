/// Набор эмодзи стикера (D-29). В API — ключ, на экране — символ.
enum StickerIcon {
  run('run', '🏃'),
  swim('swim', '🏊'),
  football('football', '⚽'),
  yoga('yoga', '🧘'),
  bike('bike', '🚴'),
  gym('gym', '🏋️'),
  hike('hike', '🥾'),
  birthday('birthday', '🎂'),
  weight('weight', '⚖️'),
  sleep('sleep', '💤'),
  target('target', '🎯'),
  sparkles('sparkles', '✨');

  const StickerIcon(this.key, this.emoji);

  final String key;
  final String emoji;

  /// Новый стикер по умолчанию (MOB-6.5).
  static const fallback = StickerIcon.sparkles;

  /// Неизвестный ключ (набор расширяется на сервере без релиза) — [fallback]:
  /// стикер виден, хоть и с другим значком.
  static StickerIcon fromKey(String? key) {
    for (final icon in values) {
      if (icon.key == key) return icon;
    }
    return fallback;
  }
}
