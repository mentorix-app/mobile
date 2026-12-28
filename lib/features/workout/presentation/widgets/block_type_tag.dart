import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/workout/domain/entities/block_type.dart';
import 'package:mentorix_app/features/workout/presentation/block_type_tone.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/program_tag.dart';

/// Чип типа блока цветом своего типа (`BlockTypeTone`); у типа без цвета —
/// обычный серый [ProgramTag]. [label] — подпись целиком: тип, «🏆», название
/// комплекса.
class BlockTypeTag extends StatelessWidget {
  const BlockTypeTag({super.key, required this.type, required this.label});

  final BlockType type;
  final String label;

  @override
  Widget build(BuildContext context) {
    final tone = type.tone(context.themeExt.blocks);

    return ProgramTag(
      label: label,
      background: tone?.background,
      foreground: tone?.foreground,
    );
  }
}
