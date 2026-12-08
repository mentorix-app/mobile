import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/workout/domain/usecases/find_next_workout_day.dart';
import 'package:mentorix_app/features/workout/presentation/block_type_label.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/program_glass_button.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/program_tag.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// «Следующая тренировка» в дне отдыха (R-11.6): неделя и день, типы блоков,
/// 🏆 с названием комплекса и «Открыть». [onOpen] `null` — у дня нет ключа.
class NextWorkoutCard extends StatelessWidget {
  const NextWorkoutCard({super.key, required this.next, this.onOpen});

  final NextWorkoutDay next;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final textTheme = Theme.of(context).textTheme;
    final day = next.day;
    final types = [for (final t in day.groupTypes) t.label(l10n)].join(' · ');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.dayNextWorkoutTitle,
              style: textTheme.bodySmall?.copyWith(
                color: tokens.mutedForeground,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.workoutDayTitle(next.weekNumber, day.dayNumber),
              style: textTheme.titleMedium,
            ),
            if (types.isNotEmpty)
              Text(
                types,
                style: textTheme.bodySmall?.copyWith(color: tokens.mutedForeground),
              ),
            if (day.hasLeaderboard) ...[
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final block in day.leaderboardBlocks)
                    ProgramTag(
                      label: '🏆 ${block.leaderboard!.title.isEmpty ? l10n.programMapLegendArena : block.leaderboard!.title}',
                    ),
                ],
              ),
            ],
            if (onOpen != null) ...[
              const SizedBox(height: AppSpacing.md),
              ProgramGlassButton(label: l10n.dayNextWorkoutOpen, onPressed: onOpen!),
            ],
          ],
        ),
      ),
    );
  }
}
