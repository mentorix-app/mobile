import 'package:flutter/material.dart';

/// Цвета бренда для экранов программы и дня (спека v1.0, раздел 5).
///
/// TODO(shell): перейти на токены темы (`context.themeExt`) после слияния ветки
/// shell — она добавляет `brand-navy`, `brand-sky`, `brand-sky-light`,
/// `brand-lime`, `arena-gradient` и `sticker-*` в `globals.css` и `AppColors` /
/// `AppLightColors`. Значения здесь строго из спеки; до слияния больше нигде не
/// используются (`docs/spec/decisions-program.md`, P-01).
@immutable
class ProgramPalette {
  const ProgramPalette._({
    required this.sky,
    required this.skyText,
    required this.lime,
    required this.limeText,
  });

  /// `brand-navy` — аватар тренера без фото.
  static const navy = Color(0xFF263449);

  /// `brand-sky` — заливки и рамки («далее», подсветка текущей недели).
  static const brandSky = Color(0xFF0EA5E9);

  /// `brand-sky-light` — ссылки и текст на тёмном.
  static const brandSkyLight = Color(0xFF38BDF8);

  /// `brand-lime` = `success`.
  static const brandLime = Color(0xFF84CC16);

  /// `arena-gradient`: sky → lime, 135°.
  static const arenaGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [brandSky, brandLime],
  );

  /// Стикер тренера (F11): фон #F1F5F9 и `sticker-ink` в обеих темах.
  static const stickerNoteBackground = Color(0xFFF1F5F9);
  static const stickerInk = Color(0xFF1C1917);

  /// Белая обводка стикера (4 px) и текст инициалов на `brand-navy`.
  static const stickerBorder = Color(0xFFFFFFFF);
  static const onNavy = Color(0xFFFFFFFF);

  /// Тень стикера.
  static const stickerShadow = Color(0x2E000000);

  /// Загнутый уголок стикера: от тени к бумаге (концепт, `.stkw .fold`).
  static const stickerFoldShade = Color(0xFFCFCAC6);
  static const stickerFoldPaper = Color(0xFFF5F5F4);

  /// `medal-gold`: жёлтая точка «ждёт ответа тренера» (R-10.4).
  static const medalGold = Color(0xFFFACC15);

  /// Рамка и заливка заливок «сделано» / «далее» — без учёта темы.
  final Color sky;

  /// Текст цвета sky: на тёмном — `brand-sky-light`, на светлом — #0284C7.
  final Color skyText;
  final Color lime;

  /// Текст цвета lime: на тёмном — `brand-lime`, на светлом — #4D7C0F (контраст).
  final Color limeText;

  static const _dark = ProgramPalette._(
    sky: brandSky,
    skyText: brandSkyLight,
    lime: brandLime,
    limeText: brandLime,
  );

  static const _light = ProgramPalette._(
    sky: brandSky,
    skyText: Color(0xFF0284C7),
    lime: brandLime,
    limeText: Color(0xFF4D7C0F),
  );

  static ProgramPalette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? _dark : _light;
}
