import 'package:flutter/painting.dart';

/// Цвета типов блоков (`globals.css`, блок «Block type tokens»): та же палитра
/// Tailwind, что у `BlockTypeBadge` в дашборде. Светлая тема — заливка -100 и
/// текст -700, тёмная — -950 и -300.
///
/// В виджетах — через `context.themeExt.blocks`, а не отсюда.
abstract final class AppBlockColors {
  static const emomBgLight = Color(0xFFE0F2FE);
  static const emomFgLight = Color(0xFF0369A1);
  static const emomBgDark = Color(0xFF082F49);
  static const emomFgDark = Color(0xFF7DD3FC);

  static const amrapBgLight = Color(0xFFEDE9FE);
  static const amrapFgLight = Color(0xFF6D28D9);
  static const amrapBgDark = Color(0xFF2E1065);
  static const amrapFgDark = Color(0xFFC4B5FD);

  static const forTimeBgLight = Color(0xFFFFE4E6);
  static const forTimeFgLight = Color(0xFFBE123C);
  static const forTimeBgDark = Color(0xFF4C0519);
  static const forTimeFgDark = Color(0xFFFDA4AF);

  static const intervalsBgLight = Color(0xFFCCFBF1);
  static const intervalsFgLight = Color(0xFF0F766E);
  static const intervalsBgDark = Color(0xFF042F2E);
  static const intervalsFgDark = Color(0xFF5EEAD4);

  static const chipperBgLight = Color(0xFFFEF3C7);
  static const chipperFgLight = Color(0xFFB45309);
  static const chipperBgDark = Color(0xFF451A03);
  static const chipperFgDark = Color(0xFFFCD34D);

  static const supersetBgLight = Color(0xFFFAE8FF);
  static const supersetFgLight = Color(0xFFA21CAF);
  static const supersetBgDark = Color(0xFF4A044E);
  static const supersetFgDark = Color(0xFFF0ABFC);

  static const skillWorkBgLight = Color(0xFFCFFAFE);
  static const skillWorkFgLight = Color(0xFF0E7490);
  static const skillWorkBgDark = Color(0xFF083344);
  static const skillWorkFgDark = Color(0xFF67E8F9);

  static const strengthBgLight = Color(0xFFFFEDD5);
  static const strengthFgLight = Color(0xFFC2410C);
  static const strengthBgDark = Color(0xFF431407);
  static const strengthFgDark = Color(0xFFFDBA74);

  static const conditioningBgLight = Color(0xFFECFCCB);
  static const conditioningFgLight = Color(0xFF4D7C0F);
  static const conditioningBgDark = Color(0xFF1A2E05);
  static const conditioningFgDark = Color(0xFFBEF264);

  static const gymnasticsBgLight = Color(0xFFFCE7F3);
  static const gymnasticsFgLight = Color(0xFFBE185D);
  static const gymnasticsBgDark = Color(0xFF500724);
  static const gymnasticsFgDark = Color(0xFFF9A8D4);

  static const weightliftingBgLight = Color(0xFFDBEAFE);
  static const weightliftingFgLight = Color(0xFF1D4ED8);
  static const weightliftingBgDark = Color(0xFF172554);
  static const weightliftingFgDark = Color(0xFF93C5FD);
}
