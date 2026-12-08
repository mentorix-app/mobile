import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_block.dart';
import 'package:mentorix_app/features/workout/presentation/localized_name.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Упражнения блока и инструкция тренера — как есть, без разбора повторов по
/// раундам (в API их нет). Нечего показать — карточки нет.
class TimerBlockCard extends StatelessWidget {
  const TimerBlockCard({super.key, required this.block});

  final ProgramBlock block;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ext = context.themeExt;
    final textTheme = Theme.of(context).textTheme;
    final instruction = block.instruction.trim();
    if (instruction.isEmpty && block.exercises.isEmpty) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.timerInstructionTitle,
              style: textTheme.labelSmall?.copyWith(
                color: ext.mutedForeground,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (instruction.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(instruction, style: textTheme.titleMedium),
            ],
            for (final exercise in block.exercises) ...[
              const SizedBox(height: AppSpacing.sm),
              Row(
                key: ValueKey(exercise.id),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      [
                        localizedName(
                          name: exercise.name,
                          nameRu: exercise.nameRu,
                          localeName: l10n.localeName,
                        ),
                        if ((exercise.reps ?? '').isNotEmpty) '× ${exercise.reps}',
                      ].join(' '),
                      style: textTheme.bodyMedium,
                    ),
                  ),
                  if (exercise.instruction.isNotEmpty) ...[
                    const SizedBox(width: AppSpacing.md),
                    Flexible(
                      child: Text(
                        exercise.instruction,
                        textAlign: TextAlign.end,
                        style: textTheme.labelSmall?.copyWith(
                          color: ext.mutedForeground,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
