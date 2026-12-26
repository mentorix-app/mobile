import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_button.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_exercise.dart';
import 'package:mentorix_app/features/workout/presentation/day_screen_actions.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/block_header.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/exercise_tile.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/expandable_text.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/gradient_border_card.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/program_tag.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Комплекс Арены в дне (S-11, MOB-1.2): рамка `arena-gradient`, чипы «🏆 Арена»
/// и тип блока, название комплекса, инструкция, упражнения, статус рейтинга от
/// фичи Арены ([DayScreenActions.arenaStatusBuilder]) и кнопки «Таймер» и
/// «Внести результат». Кнопки и статус — только если их колбэк передан.
class ArenaBlockCard extends StatelessWidget {
  const ArenaBlockCard({
    super.key,
    required this.ref,
    required this.actions,
    this.onOpenExercise,
  });

  final DayBlockRef ref;
  final DayScreenActions actions;
  final ValueChanged<ProgramExercise>? onOpenExercise;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final palette = context.themeExt.brand;
    final textTheme = Theme.of(context).textTheme;
    final block = ref.block;
    final title = block.leaderboard?.title ?? '';
    final onOpenTimer = actions.onOpenTimer;
    final onSubmit = actions.onSubmitResult;
    final status = actions.arenaStatusBuilder?.call(context, ref);

    return GradientBorderCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BlockHeader(
            block: block,
            leading: [
              ProgramTag(
                label: l10n.dayArenaChip,
                background: palette.success.withValues(alpha: AppOpacity.soft),
                foreground: palette.successText,
              ),
            ],
          ),
          if (title.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(title, style: textTheme.headlineMedium),
          ],
          if (block.instruction.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            ExpandableText(text: block.instruction),
          ],
          for (final exercise in block.exercises) ...[
            const SizedBox(height: AppSpacing.md),
            ExerciseTile(
              key: ValueKey(exercise.id),
              exercise: exercise,
              blockType: block.type,
              blockHasParams: block.hasParams,
              onTap: onOpenExercise == null ? null : () => onOpenExercise!(exercise),
            ),
          ],
          if (status != null || onOpenTimer != null || onSubmit != null) ...[
            const SizedBox(height: AppSpacing.md),
            Divider(height: AppDimens.hairline, color: tokens.border),
          ],
          if (status != null) ...[
            const SizedBox(height: AppSpacing.md),
            status,
          ],
          if (onOpenTimer != null || onSubmit != null) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                if (onOpenTimer != null)
                  Expanded(
                    flex: 10,
                    child: AppButton(
                      label: l10n.dayTimerAction,
                      icon: const Icon(Icons.timer_outlined),
                      onPressed: () => onOpenTimer(context, ref),
                      height: AppButton.compactHeight,
                    ),
                  ),
                if (onOpenTimer != null && onSubmit != null)
                  const SizedBox(width: AppSpacing.sm),
                if (onSubmit != null)
                  Expanded(
                    flex: 14,
                    child:
                        actions.arenaActionBuilder?.call(context, ref) ??
                        AppButton(
                          label: l10n.dayArenaSubmitAction,
                          variant: AppButtonVariant.arena,
                          onPressed: () => onSubmit(context, ref),
                          height: AppButton.compactHeight,
                        ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
