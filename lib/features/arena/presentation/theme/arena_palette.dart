import 'package:flutter/material.dart';

/// Цвета бренда для Арены — значения строго из спеки (`mobile-v1-spec.md`,
/// раздел 5, «Новые токены»).
///
/// TODO(arena): перейти на токены темы (`context.themeExt`), когда агент shell
/// добавит их в `AppColors` / `AppLightColors` (MOB-DS.1), и удалить этот файл
/// (`docs/spec/decisions-arena.md`).
abstract final class ArenaPalette {
  /// `brand-navy` — hero-карточки.
  static const brandNavy = Color(0xFF263449);

  /// `brand-sky` — своя строка в рейтинге, прогресс.
  static const brandSky = Color(0xFF0EA5E9);

  /// `brand-sky` для текста на светлом фоне.
  static const brandSkyOnLight = Color(0xFF0284C7);

  /// `brand-sky-light` — ссылки на тёмном.
  static const brandSkyLight = Color(0xFF38BDF8);

  /// `brand-lime` = `success`.
  static const brandLime = Color(0xFF84CC16);

  /// `brand-lime` для текста на светлом фоне.
  static const brandLimeOnLight = Color(0xFF4D7C0F);

  static const medalGold = Color(0xFFFACC15);
  static const medalSilver = Color(0xFFCBD5E1);
  static const medalBronze = Color(0xFFD97706);

  /// Текст на медали и на градиенте — тёмный в обеих темах (как в концепте).
  static const onMedal = Color(0xFF0A0A0A);

  /// `arena-gradient`: sky → lime, 135°.
  static const gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [brandSky, brandLime],
  );

  /// Медаль места 1–3, иначе `null`.
  static Color? medal(int rank) => switch (rank) {
    1 => medalGold,
    2 => medalSilver,
    3 => medalBronze,
    _ => null,
  };

  /// Акцент своей строки и ссылок: на светлом — тёмный вариант (контраст AA).
  static Color sky(Brightness brightness) =>
      brightness == Brightness.dark ? brandSkyLight : brandSkyOnLight;

  /// «Обогнали» и рост места.
  static Color lime(Brightness brightness) =>
      brightness == Brightness.dark ? brandLime : brandLimeOnLight;
}
