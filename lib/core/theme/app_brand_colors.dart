import 'package:flutter/painting.dart';

/// Фирменные цвета из логотипа (спека v1.0, раздел 5; `globals.css`, блок
/// «Brand tokens»). Одинаковы в обеих темах, кроме текстовых вариантов — они
/// в [AppBrandPalette.light] и [AppBrandPalette.dark].
///
/// В виджетах — через `context.themeExt.brand`, а не отсюда.
abstract final class AppBrandColors {
  static const navy = Color(0xFF263449);
  static const sky = Color(0xFF0EA5E9);
  static const skyLight = Color(0xFF38BDF8);

  /// sky-700: текст и подложки под белой иконкой на светлом фоне. Спека
  /// предлагала `#0284C7`, но он даёт на белом 4,1:1 — меньше AA для текста.
  static const skyDeep = Color(0xFF0369A1);
  static const lime = Color(0xFF84CC16);

  /// Лайм для текста на светлом фоне (5:1 на белом).
  static const limeDeep = Color(0xFF4D7C0F);

  static const medalGold = Color(0xFFFACC15);
  static const medalSilver = Color(0xFFCBD5E1);
  static const medalBronze = Color(0xFFD97706);

  static const stickerYellow = Color(0xFFFDE047);
  static const stickerLime = Color(0xFFBEF264);
  static const stickerSky = Color(0xFF7DD3FC);
  static const stickerPink = Color(0xFFF9A8D4);
  static const stickerViolet = Color(0xFFC4B5FD);

  /// Текст на стикере в обеих темах.
  static const stickerInk = Color(0xFF1C1917);

  /// Фон стикера-заметки тренера (F11).
  static const stickerTrainer = Color(0xFFF1F5F9);

  /// `on-brand`: текст и иконки на `brand-navy`, `brand-sky`, градиенте Арены.
  static const onBrand = Color(0xFFFFFFFF);

  /// `on-medal`: цифра места на медали (золото, серебро, бронза).
  static const onMedal = Color(0xFF0A0A0A);

  /// `sticker-outline`, `sticker-shadow`, `sticker-fold-*`: обводка, тень и
  /// загнутый угол стикера.
  static const stickerOutline = Color(0xFFFFFFFF);
  static const stickerShadow = Color(0x2E000000);
  static const stickerFoldShade = Color(0xFFCFCAC6);
  static const stickerFoldPaper = Color(0xFFF5F5F4);

  /// `arena-gradient`: sky → lime, 135°.
  static const arenaGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [sky, lime],
  );
}
