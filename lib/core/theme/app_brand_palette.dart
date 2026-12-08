import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:mentorix_app/core/theme/app_brand_colors.dart';

/// Фирменные токены темы: `context.themeExt.brand`.
///
/// Заливки (`sky`, `lime`, медали, стикеры) одинаковы в обеих темах. Текст
/// фирменным цветом берётся только из [skyText] и [successText]: на светлом
/// фоне это тёмные оттенки (контраст WCAG AA 4.5:1), на тёмном — яркие.
@immutable
class AppBrandPalette {
  const AppBrandPalette({
    required this.navy,
    required this.sky,
    required this.skyLight,
    required this.skyDeep,
    required this.skyText,
    required this.success,
    required this.successText,
    required this.medalGold,
    required this.medalSilver,
    required this.medalBronze,
    required this.stickerYellow,
    required this.stickerLime,
    required this.stickerSky,
    required this.stickerPink,
    required this.stickerViolet,
    required this.stickerInk,
    required this.stickerTrainer,
    required this.onBrand,
    required this.onMedal,
    required this.stickerOutline,
    required this.stickerShadow,
    required this.stickerFoldShade,
    required this.stickerFoldPaper,
    required this.arenaGradient,
  });

  static const light = AppBrandPalette(
    navy: AppBrandColors.navy,
    sky: AppBrandColors.sky,
    skyLight: AppBrandColors.skyLight,
    skyDeep: AppBrandColors.skyDeep,
    skyText: AppBrandColors.skyDeep,
    success: AppBrandColors.lime,
    successText: AppBrandColors.limeDeep,
    medalGold: AppBrandColors.medalGold,
    medalSilver: AppBrandColors.medalSilver,
    medalBronze: AppBrandColors.medalBronze,
    stickerYellow: AppBrandColors.stickerYellow,
    stickerLime: AppBrandColors.stickerLime,
    stickerSky: AppBrandColors.stickerSky,
    stickerPink: AppBrandColors.stickerPink,
    stickerViolet: AppBrandColors.stickerViolet,
    stickerInk: AppBrandColors.stickerInk,
    stickerTrainer: AppBrandColors.stickerTrainer,
    onBrand: AppBrandColors.onBrand,
    onMedal: AppBrandColors.onMedal,
    stickerOutline: AppBrandColors.stickerOutline,
    stickerShadow: AppBrandColors.stickerShadow,
    stickerFoldShade: AppBrandColors.stickerFoldShade,
    stickerFoldPaper: AppBrandColors.stickerFoldPaper,
    arenaGradient: AppBrandColors.arenaGradient,
  );

  static const dark = AppBrandPalette(
    navy: AppBrandColors.navy,
    sky: AppBrandColors.sky,
    skyLight: AppBrandColors.skyLight,
    skyDeep: AppBrandColors.skyDeep,
    skyText: AppBrandColors.skyLight,
    success: AppBrandColors.lime,
    successText: AppBrandColors.lime,
    medalGold: AppBrandColors.medalGold,
    medalSilver: AppBrandColors.medalSilver,
    medalBronze: AppBrandColors.medalBronze,
    stickerYellow: AppBrandColors.stickerYellow,
    stickerLime: AppBrandColors.stickerLime,
    stickerSky: AppBrandColors.stickerSky,
    stickerPink: AppBrandColors.stickerPink,
    stickerViolet: AppBrandColors.stickerViolet,
    stickerInk: AppBrandColors.stickerInk,
    stickerTrainer: AppBrandColors.stickerTrainer,
    onBrand: AppBrandColors.onBrand,
    onMedal: AppBrandColors.onMedal,
    stickerOutline: AppBrandColors.stickerOutline,
    stickerShadow: AppBrandColors.stickerShadow,
    stickerFoldShade: AppBrandColors.stickerFoldShade,
    stickerFoldPaper: AppBrandColors.stickerFoldPaper,
    arenaGradient: AppBrandColors.arenaGradient,
  );

  /// `brand-navy`: hero-карточки, аватар-инициалы, сплеш.
  final Color navy;

  /// `brand-sky`: прогресс, ккал, своя строка в рейтинге (заливка).
  final Color sky;

  /// `brand-sky-light`: графики, ссылки на тёмном.
  final Color skyLight;

  /// Подложка под белую иконку (контраст ≥ 3:1) в обеих темах.
  final Color skyDeep;

  /// Текст небесным цветом поверх `background` / `card`.
  final Color skyText;

  /// `brand-lime` = `success`: шаги, «выполнено», рекорды (заливка).
  final Color success;

  /// Текст «выполнено» поверх `background` / `card`.
  final Color successText;

  final Color medalGold;
  final Color medalSilver;
  final Color medalBronze;
  final Color stickerYellow;
  final Color stickerLime;
  final Color stickerSky;
  final Color stickerPink;
  final Color stickerViolet;
  final Color stickerInk;
  final Color stickerTrainer;

  /// Текст и иконки на `navy`, `sky` и градиенте Арены.
  final Color onBrand;

  /// Цифра места на медали.
  final Color onMedal;

  /// Обводка, тень и загнутый угол стикера.
  final Color stickerOutline;
  final Color stickerShadow;
  final Color stickerFoldShade;
  final Color stickerFoldPaper;

  /// Рамка комплекса Арены и её главная кнопка.
  final LinearGradient arenaGradient;

  /// Цвета стикера в порядке выбора в редакторе (F6).
  List<Color> get stickerColors => [
    stickerYellow,
    stickerLime,
    stickerSky,
    stickerPink,
    stickerViolet,
  ];

  /// Медаль места 1–3; остальные места — без медали (`null`).
  Color? medal(int rank) => switch (rank) {
    1 => medalGold,
    2 => medalSilver,
    3 => medalBronze,
    _ => null,
  };

  static AppBrandPalette lerp(AppBrandPalette a, AppBrandPalette b, double t) {
    Color mix(Color x, Color y) => Color.lerp(x, y, t)!;

    return AppBrandPalette(
      navy: mix(a.navy, b.navy),
      sky: mix(a.sky, b.sky),
      skyLight: mix(a.skyLight, b.skyLight),
      skyDeep: mix(a.skyDeep, b.skyDeep),
      skyText: mix(a.skyText, b.skyText),
      success: mix(a.success, b.success),
      successText: mix(a.successText, b.successText),
      medalGold: mix(a.medalGold, b.medalGold),
      medalSilver: mix(a.medalSilver, b.medalSilver),
      medalBronze: mix(a.medalBronze, b.medalBronze),
      stickerYellow: mix(a.stickerYellow, b.stickerYellow),
      stickerLime: mix(a.stickerLime, b.stickerLime),
      stickerSky: mix(a.stickerSky, b.stickerSky),
      stickerPink: mix(a.stickerPink, b.stickerPink),
      stickerViolet: mix(a.stickerViolet, b.stickerViolet),
      stickerInk: mix(a.stickerInk, b.stickerInk),
      stickerTrainer: mix(a.stickerTrainer, b.stickerTrainer),
      onBrand: mix(a.onBrand, b.onBrand),
      onMedal: mix(a.onMedal, b.onMedal),
      stickerOutline: mix(a.stickerOutline, b.stickerOutline),
      stickerShadow: mix(a.stickerShadow, b.stickerShadow),
      stickerFoldShade: mix(a.stickerFoldShade, b.stickerFoldShade),
      stickerFoldPaper: mix(a.stickerFoldPaper, b.stickerFoldPaper),
      arenaGradient: LinearGradient.lerp(a.arenaGradient, b.arenaGradient, t)!,
    );
  }
}
