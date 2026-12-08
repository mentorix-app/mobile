import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_button.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_block.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_exercise.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/block_header.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/exercise_tile.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/expandable_text.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Групповой блок (суперсет, EMOM, AMRAP, …): карточка с шапкой (тип и
/// параметры блока), инструкцией блока и упражнениями. Упражнения без группы (`single`) сюда не
/// попадают — они рисуются просто упражнением (`BlockView`).
///
/// [onOpenTimer] — кнопка «Таймер» под упражнениями (F2, S-13); `null` — кнопки
/// нет. [onOpenExercise] — тап по упражнению, лист S-12.
class BlockCard extends StatelessWidget {
  const BlockCard({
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

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BlockHeader(block: block),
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
                blockHasParams: block.hasParams,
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
        ),
      ),
    );
  }
}
