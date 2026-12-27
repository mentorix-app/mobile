import 'package:flutter/material.dart';

/// Текстовая шкала: размеры — мобильная колонка `globals.css`
/// (`--fs-*` в `@media (max-width: 768px)`), шрифт — встроенный Inter
/// (`assets/fonts`, веса 400 / 500 / 600; 700 — только для крупного заголовка).
///
/// Начертания в `globals.css` не заданы: заголовки h1–h5 — `w600`, остальное —
/// `w400`. Слоты `TextTheme`, которых нет в таблице (`displayLarge`,
/// `displayMedium`, `titleSmall`, `labelLarge`, `labelMedium`), остаются
/// Material-умолчаниями.
///
/// Исключение — `displaySmall`: крупный заголовок экрана в духе iOS (large title),
/// 34 sp, `w700`. Его нет в `globals.css` (там h1 — 24 в мобильной колонке): это
/// решение приложения от 2026-10-23, дизайнерам стоит предложить токен. Для `w700`
/// встроен настоящий Bold (`Inter_18pt-Bold.ttf`, та же версия Inter 4.001).
abstract final class AppTextTheme {
  /// Семейство из секции `fonts` в `pubspec.yaml`.
  static const fontFamily = 'Inter';

  static const double h1 = 24;
  static const double h2 = 20;
  static const double h3 = 18;
  static const double h4 = 16;
  static const double h5 = 15;
  static const double pLg = 16;
  static const double p = 16;
  static const double pSm = 13;
  static const double pXs = 12;

  /// Крупный заголовок экрана (`displaySmall`), см. описание класса.
  static const double largeTitle = 34;

  static TextTheme build({
    required Brightness brightness,
    required Color color,
  }) {
    final base = _withoutTracking(
      ThemeData(brightness: brightness, fontFamily: fontFamily).textTheme,
    );

    TextStyle? scale(TextStyle? style, double size, FontWeight weight) =>
        style?.copyWith(fontSize: size, fontWeight: weight);

    return base
        .copyWith(
          headlineLarge: scale(base.headlineLarge, h1, FontWeight.w600),
          headlineMedium: scale(base.headlineMedium, h2, FontWeight.w600),
          headlineSmall: scale(base.headlineSmall, h3, FontWeight.w600),
          titleLarge: scale(base.titleLarge, h4, FontWeight.w600),
          titleMedium: scale(base.titleMedium, h5, FontWeight.w600),
          bodyLarge: scale(base.bodyLarge, pLg, FontWeight.w400),
          bodyMedium: scale(base.bodyMedium, p, FontWeight.w400),
          bodySmall: scale(base.bodySmall, pSm, FontWeight.w400),
          labelSmall: scale(base.labelSmall, pXs, FontWeight.w400),
          displaySmall: scale(
            base.displaySmall,
            largeTitle,
            FontWeight.w700,
          )?.copyWith(height: 1.2),
        )
        .apply(bodyColor: color, displayColor: color);
  }

  /// В `globals.css` межбуквенного интервала нет, а Material добавляет свой (до
  /// 0.5): кириллица расползается, подписи реже помещаются в строку.
  static TextTheme _withoutTracking(TextTheme theme) {
    TextStyle? tight(TextStyle? style) => style?.copyWith(letterSpacing: 0);

    return theme.copyWith(
      displayLarge: tight(theme.displayLarge),
      displayMedium: tight(theme.displayMedium),
      displaySmall: tight(theme.displaySmall),
      headlineLarge: tight(theme.headlineLarge),
      headlineMedium: tight(theme.headlineMedium),
      headlineSmall: tight(theme.headlineSmall),
      titleLarge: tight(theme.titleLarge),
      titleMedium: tight(theme.titleMedium),
      titleSmall: tight(theme.titleSmall),
      bodyLarge: tight(theme.bodyLarge),
      bodyMedium: tight(theme.bodyMedium),
      bodySmall: tight(theme.bodySmall),
      labelLarge: tight(theme.labelLarge),
      labelMedium: tight(theme.labelMedium),
      labelSmall: tight(theme.labelSmall),
    );
  }
}
