import 'package:flutter/material.dart';
import 'package:mentorix_app/features/stickers/domain/entities/sticker_color.dart';

/// Цвета бренда и стикеров из раздела 5 спеки (`docs/spec/mobile-v1-spec.md`).
///
/// TODO(today): временно, до слияния с веткой shell — там эти токены приходят в
/// `globals.css` → `AppColors`/`AppLightColors` → `context.themeExt`. После
/// слияния заменить обращения к [TodayPalette] на токены темы и удалить файл
/// (docs/spec/decisions-today.md). Новых значений сюда не добавлять.
abstract final class TodayPalette {
  /// `brand-navy`: hero-карточки.
  static const brandNavy = Color(0xFF263449);

  /// Текст на `brand-navy` в обеих темах (концепт, `#F8FAFC`).
  static const onBrandNavy = Color(0xFFF8FAFC);

  /// `brand-sky`; на светлом фоне текст — [brandSkyTextLight].
  static const brandSky = Color(0xFF0EA5E9);
  static const brandSkyTextLight = Color(0xFF0284C7);

  /// `brand-sky-light`: ссылки на тёмном.
  static const brandSkyLight = Color(0xFF38BDF8);

  /// `brand-lime` = `success`; на светлом фоне текст — [brandLimeTextLight].
  static const brandLime = Color(0xFF84CC16);
  static const brandLimeTextLight = Color(0xFF4D7C0F);

  /// `medal-gold`: жёлтая точка «ждёт ответа тренера» (R-10.4).
  static const medalGold = Color(0xFFFACC15);

  /// `sticker-ink`: текст на стикере в обеих темах.
  static const stickerInk = Color(0xFF1C1917);

  /// Обводка и круг мини-стикера: белые в обеих темах.
  static const stickerOutline = Color(0xFFFFFFFF);

  /// Ссылка/акцент: `brand-sky-light` на тёмном, `#0284C7` на светлом.
  static Color link(Brightness brightness) =>
      brightness == Brightness.dark ? brandSkyLight : brandSkyTextLight;

  /// «Выполнено»: lime на тёмном, `#4D7C0F` на светлом (контраст текста).
  static Color successText(Brightness brightness) =>
      brightness == Brightness.dark ? brandLime : brandLimeTextLight;

  static Color sticker(StickerColor color) => switch (color) {
    StickerColor.yellow => const Color(0xFFFDE047),
    StickerColor.lime => const Color(0xFFBEF264),
    StickerColor.sky => const Color(0xFF7DD3FC),
    StickerColor.pink => const Color(0xFFF9A8D4),
    StickerColor.violet => const Color(0xFFC4B5FD),
  };
}
