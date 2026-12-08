import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/trainers/domain/entities/program_summary.dart';
import 'package:mentorix_app/features/trainers/presentation/last_workout_label.dart';
import 'package:mentorix_app/features/trainers/presentation/widgets/arena_chip.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Нижняя часть карточки тренера: «Прогресс N из M» с полосой, «Далее: Неделя
/// N · День M» (🏆, если в этом дне Арена) и «Последняя тренировка: …».
class TrainerProgramProgress extends StatelessWidget {
  const TrainerProgramProgress({super.key, required this.summary, this.now});

  final ProgramSummary summary;

  /// Для тестов; по умолчанию — текущее время.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final textTheme = Theme.of(context).textTheme;
    final muted = textTheme.bodySmall?.copyWith(color: tokens.mutedForeground);
    final next = summary.nextDay;
    final last = summary.lastCompletedAt;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(child: Text(l10n.trainersProgressLabel, style: muted)),
            Text(
              l10n.trainersProgressValue(
                summary.completedDays,
                summary.totalTrainingDays,
              ),
              style: muted?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.sm),
          child: LinearProgressIndicator(
            value: summary.progress,
            minHeight: 6,
            backgroundColor: tokens.muted,
            color: tokens.brand.sky,
            semanticsLabel: l10n.trainersProgressLabel,
            semanticsValue: l10n.trainersProgressValue(
              summary.completedDays,
              summary.totalTrainingDays,
            ),
          ),
        ),
        if (next != null) ...[
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.trainersNextLabel, style: muted),
                    Text(
                      l10n.trainersNextDay(next.weekNumber, next.dayNumber),
                      style: textTheme.titleSmall,
                    ),
                  ],
                ),
              ),
              if (summary.hasLeaderboardNext) const ArenaChip(),
            ],
          ),
        ],
        if (last != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.trainersLastWorkout(
              lastWorkoutLabel(l10n, last, now: now ?? DateTime.now()),
            ),
            style: muted,
          ),
        ],
      ],
    );
  }
}
