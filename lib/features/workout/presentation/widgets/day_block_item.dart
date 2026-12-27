import 'package:flutter/material.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_exercise.dart';
import 'package:mentorix_app/features/workout/presentation/day_screen_actions.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/arena_block_card.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/block_view.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/collapsible_day_block.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/exercise_sheet.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/trainer_note_sticker.dart';

/// Один блок дня на своём месте: заметка тренера — стикером (F11), комплекс
/// Арены — карточкой с рамкой-градиентом (если Арена включена), остальное —
/// обычным блоком (в выполненном дне — свёрнутым). Тап по упражнению открывает
/// лист S-12. На заметке нет ни
/// таймера, ни Арены (MOB-11.3).
class DayBlockItem extends StatelessWidget {
  const DayBlockItem({
    super.key,
    required this.ref,
    required this.actions,
    required this.trainerName,
  });

  final DayBlockRef ref;
  final DayScreenActions actions;
  final String trainerName;

  @override
  Widget build(BuildContext context) {
    final block = ref.block;
    if (block.isNote) {
      return TrainerNoteSticker(text: block.instruction, trainerName: trainerName);
    }

    void openExercise(ProgramExercise exercise) => ExerciseSheet.show(
      context,
      exercise: exercise,
      block: block,
      trainerName: trainerName,
    );

    if (block.hasLeaderboard && actions.showArena) {
      final card = ArenaBlockCard(
        ref: ref,
        actions: actions,
        onOpenExercise: openExercise,
      );
      return actions.arenaScopeBuilder?.call(context, ref, card) ?? card;
    }

    final onOpenTimer = actions.onOpenTimer;
    final openTimer = onOpenTimer == null ? null : () => onOpenTimer(context, ref);
    // В выполненном дне блоки свёрнуты (S-11); комплекс Арены — нет: в нём
    // место в рейтинге и «Изменить».
    return ref.dayCompleted
        ? CollapsibleDayBlock(
            block: block,
            onOpenTimer: openTimer,
            onOpenExercise: openExercise,
          )
        : BlockView(
            block: block,
            onOpenTimer: openTimer,
            onOpenExercise: openExercise,
          );
  }
}
