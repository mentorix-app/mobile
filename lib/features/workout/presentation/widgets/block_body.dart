import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_button.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_block.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_exercise.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/exercise_tile.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/expandable_text.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Содержимое группового блока под шапкой: инструкция, упражнения через линию и
/// «Таймер». Одно и то же в `BlockCard` и в раскрытом блоке выполненного дня.
class BlockBody extends StatelessWidget {
  const BlockBody({
    super.key,
    required this.block,
    this.onOpenTimer,
    this.onOpenExercise,
  });

  final ProgramBlock block;
  final VoidCallback? onOpenTimer;
  final ValueChanged<ProgramExercise>? onOpenExercise;

  @override
  Widget build(BuildContext context) {
    final tokens = context.themeExt;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (block.instruction.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          ExpandableText(text: block.instruction),
        ],
        for (final exercise in block.exercises) ...[
          const SizedBox(height: AppSpacing.lg),
          Divider(height: AppDimens.hairline, color: tokens.border),
          const SizedBox(height: AppSpacing.lg),
          ExerciseTile(
            key: ValueKey(exercise.id),
            exercise: exercise,
            blockType: block.type,
            blockHasParams: !block.type.isSingle && block.hasParams,
            onTap: onOpenExercise == null
                ? null
                : () => onOpenExercise!(exercise),
          ),
        ],
        if (onOpenTimer != null) ...[
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: AppLocalizations.of(context).dayTimerAction,
            icon: const Icon(Icons.timer_outlined),
            onPressed: onOpenTimer,
            height: AppButton.compactHeight,
          ),
        ],
      ],
    );
  }
}
