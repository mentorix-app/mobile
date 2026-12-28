import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_block.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_exercise.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/block_card.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/exercise_tile.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/expandable_text.dart';

/// Блок дня. Упражнение без группы (`single`) — обычное упражнение в своей
/// нейтральной карточке (серая рамка темы, без подписи типа), чтобы день читался
/// ровным списком карточек; если у такого блока всё же есть инструкция, она идёт
/// примечанием под упражнением. Остальные типы — карточка [BlockCard] с рамкой
/// цвета типа.
class BlockView extends StatelessWidget {
  const BlockView({
    super.key,
    required this.block,
    this.onOpenTimer,
    this.onOpenExercise,
  });

  final ProgramBlock block;

  /// «Таймер» у группового блока; у одиночного упражнения кнопки нет.
  final VoidCallback? onOpenTimer;
  final ValueChanged<ProgramExercise>? onOpenExercise;

  @override
  Widget build(BuildContext context) {
    if (!block.type.isSingle) {
      return BlockCard(
        block: block,
        onOpenTimer: onOpenTimer,
        onOpenExercise: onOpenExercise,
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (index, exercise) in block.exercises.indexed) ...[
              if (index > 0) const SizedBox(height: AppSpacing.lg),
              ExerciseTile(
                key: ValueKey(exercise.id),
                exercise: exercise,
                blockType: block.type,
                onTap: onOpenExercise == null
                    ? null
                    : () => onOpenExercise!(exercise),
              ),
            ],
            if (block.instruction.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              ExpandableText(text: block.instruction),
            ],
          ],
        ),
      ),
    );
  }
}
