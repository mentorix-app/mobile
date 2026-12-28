import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_block_palette.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/workout/domain/entities/block_type.dart';

/// Цвет типа блока (как `BlockTypeBadge` в дашборде). Список исчерпывающий
/// (без `_`): новый тип без решения о цвете не компилируется. У `single`,
/// заметки и незнакомого типа цвета нет (`null`) — они нейтральные.
extension BlockTypeTone on BlockType {
  AppBlockTone? tone(AppBlockPalette palette) => switch (this) {
    BlockType.single || BlockType.note || BlockType.unknown => null,
    BlockType.emom => palette.emom,
    BlockType.amrap => palette.amrap,
    BlockType.forTime => palette.forTime,
    BlockType.intervals => palette.intervals,
    BlockType.chipper => palette.chipper,
    BlockType.superset => palette.superset,
    BlockType.skillWork => palette.skillWork,
    BlockType.strength => palette.strength,
    BlockType.conditioning => palette.conditioning,
    BlockType.gymnastics => palette.gymnastics,
    BlockType.weightlifting => palette.weightlifting,
  };

  /// Форма карточки блока с рамкой цвета типа; `null` — тип без цвета, у
  /// карточки обычная серая рамка темы (`cardTheme`).
  ShapeBorder? cardShape(BuildContext context) {
    final tone = this.tone(context.themeExt.blocks);
    if (tone == null) return null;
    return RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadii.component),
      side: BorderSide(color: tone.border),
    );
  }
}
