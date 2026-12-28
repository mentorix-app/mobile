import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:mentorix_app/core/theme/app_block_colors.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';

/// Цвет одного типа блока: заливка и текст чипа типа, рамка карточки блока.
@immutable
class AppBlockTone {
  const AppBlockTone({required this.background, required this.foreground});

  /// Заливка чипа типа.
  final Color background;

  /// Текст чипа типа.
  final Color foreground;

  /// Рамка карточки группового блока: цвет текста вполсилы — тип узнаётся,
  /// но не спорит с содержимым.
  Color get border => foreground.withValues(alpha: AppOpacity.half);

  static AppBlockTone lerp(AppBlockTone a, AppBlockTone b, double t) =>
      AppBlockTone(
        background: Color.lerp(a.background, b.background, t)!,
        foreground: Color.lerp(a.foreground, b.foreground, t)!,
      );
}

/// Цвета типов групповых блоков: `context.themeExt.blocks`. У `single`,
/// заметки и незнакомого типа своего цвета нет — они нейтральные (`muted`,
/// `border`). Какой тип какого цвета — `BlockTypeTone` в фиче тренировок.
@immutable
class AppBlockPalette {
  const AppBlockPalette({
    required this.emom,
    required this.amrap,
    required this.forTime,
    required this.intervals,
    required this.chipper,
    required this.superset,
    required this.skillWork,
    required this.strength,
    required this.conditioning,
    required this.gymnastics,
    required this.weightlifting,
  });

  static const light = AppBlockPalette(
    emom: AppBlockTone(
      background: AppBlockColors.emomBgLight,
      foreground: AppBlockColors.emomFgLight,
    ),
    amrap: AppBlockTone(
      background: AppBlockColors.amrapBgLight,
      foreground: AppBlockColors.amrapFgLight,
    ),
    forTime: AppBlockTone(
      background: AppBlockColors.forTimeBgLight,
      foreground: AppBlockColors.forTimeFgLight,
    ),
    intervals: AppBlockTone(
      background: AppBlockColors.intervalsBgLight,
      foreground: AppBlockColors.intervalsFgLight,
    ),
    chipper: AppBlockTone(
      background: AppBlockColors.chipperBgLight,
      foreground: AppBlockColors.chipperFgLight,
    ),
    superset: AppBlockTone(
      background: AppBlockColors.supersetBgLight,
      foreground: AppBlockColors.supersetFgLight,
    ),
    skillWork: AppBlockTone(
      background: AppBlockColors.skillWorkBgLight,
      foreground: AppBlockColors.skillWorkFgLight,
    ),
    strength: AppBlockTone(
      background: AppBlockColors.strengthBgLight,
      foreground: AppBlockColors.strengthFgLight,
    ),
    conditioning: AppBlockTone(
      background: AppBlockColors.conditioningBgLight,
      foreground: AppBlockColors.conditioningFgLight,
    ),
    gymnastics: AppBlockTone(
      background: AppBlockColors.gymnasticsBgLight,
      foreground: AppBlockColors.gymnasticsFgLight,
    ),
    weightlifting: AppBlockTone(
      background: AppBlockColors.weightliftingBgLight,
      foreground: AppBlockColors.weightliftingFgLight,
    ),
  );

  static const dark = AppBlockPalette(
    emom: AppBlockTone(
      background: AppBlockColors.emomBgDark,
      foreground: AppBlockColors.emomFgDark,
    ),
    amrap: AppBlockTone(
      background: AppBlockColors.amrapBgDark,
      foreground: AppBlockColors.amrapFgDark,
    ),
    forTime: AppBlockTone(
      background: AppBlockColors.forTimeBgDark,
      foreground: AppBlockColors.forTimeFgDark,
    ),
    intervals: AppBlockTone(
      background: AppBlockColors.intervalsBgDark,
      foreground: AppBlockColors.intervalsFgDark,
    ),
    chipper: AppBlockTone(
      background: AppBlockColors.chipperBgDark,
      foreground: AppBlockColors.chipperFgDark,
    ),
    superset: AppBlockTone(
      background: AppBlockColors.supersetBgDark,
      foreground: AppBlockColors.supersetFgDark,
    ),
    skillWork: AppBlockTone(
      background: AppBlockColors.skillWorkBgDark,
      foreground: AppBlockColors.skillWorkFgDark,
    ),
    strength: AppBlockTone(
      background: AppBlockColors.strengthBgDark,
      foreground: AppBlockColors.strengthFgDark,
    ),
    conditioning: AppBlockTone(
      background: AppBlockColors.conditioningBgDark,
      foreground: AppBlockColors.conditioningFgDark,
    ),
    gymnastics: AppBlockTone(
      background: AppBlockColors.gymnasticsBgDark,
      foreground: AppBlockColors.gymnasticsFgDark,
    ),
    weightlifting: AppBlockTone(
      background: AppBlockColors.weightliftingBgDark,
      foreground: AppBlockColors.weightliftingFgDark,
    ),
  );

  final AppBlockTone emom;
  final AppBlockTone amrap;
  final AppBlockTone forTime;
  final AppBlockTone intervals;
  final AppBlockTone chipper;
  final AppBlockTone superset;
  final AppBlockTone skillWork;
  final AppBlockTone strength;
  final AppBlockTone conditioning;
  final AppBlockTone gymnastics;
  final AppBlockTone weightlifting;

  static AppBlockPalette lerp(AppBlockPalette a, AppBlockPalette b, double t) =>
      AppBlockPalette(
        emom: AppBlockTone.lerp(a.emom, b.emom, t),
        amrap: AppBlockTone.lerp(a.amrap, b.amrap, t),
        forTime: AppBlockTone.lerp(a.forTime, b.forTime, t),
        intervals: AppBlockTone.lerp(a.intervals, b.intervals, t),
        chipper: AppBlockTone.lerp(a.chipper, b.chipper, t),
        superset: AppBlockTone.lerp(a.superset, b.superset, t),
        skillWork: AppBlockTone.lerp(a.skillWork, b.skillWork, t),
        strength: AppBlockTone.lerp(a.strength, b.strength, t),
        conditioning: AppBlockTone.lerp(a.conditioning, b.conditioning, t),
        gymnastics: AppBlockTone.lerp(a.gymnastics, b.gymnastics, t),
        weightlifting: AppBlockTone.lerp(a.weightlifting, b.weightlifting, t),
      );
}
