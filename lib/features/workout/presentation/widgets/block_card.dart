import 'package:flutter/material.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/block_body.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_block.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_exercise.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/block_header.dart';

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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BlockHeader(block: block),
            BlockBody(
              block: block,
              onOpenTimer: onOpenTimer,
              onOpenExercise: onOpenExercise,
            ),
          ],
        ),
      ),
    );
  }
}
