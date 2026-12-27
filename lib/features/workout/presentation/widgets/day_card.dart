import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_day.dart';
import 'package:mentorix_app/features/workout/presentation/block_type_label.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/completed_status.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/program_day_badge.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/program_tag.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Тренировочный день в списке недели под картой (S-10): кружок состояния, «День
/// N», 🏆 с названием комплекса, если в дне Арена, и строка «Выполнено 23 нояб ·
/// 5 упражнений · Strength» или «Далее · …». [completed] приходит из
/// `completed_days` сервера, [completedAt] — `completed_at` (BE-10.2, может не
/// прийти). [onTap] `null` — карточка не нажимается.
class DayCard extends StatelessWidget {
  const DayCard({
    super.key,
    required this.day,
    required this.completed,
    this.completedAt,
    this.isNext = false,
    this.onTap,
  });

  final ProgramDay day;
  final bool completed;
  final DateTime? completedAt;

  /// Следующая тренировка (R-10.6): синяя рамка кружка и «Далее».
  final bool isNext;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final palette = context.themeExt.brand;
    final textTheme = Theme.of(context).textTheme;
    final at = completedAt;

    final details = [
      if (completed && at != null)
        l10n.programDayRowDone(
          DateFormat.MMMd(l10n.localeName).format(at.toLocal()),
        )
      else if (isNext)
        l10n.programDayRowNext,
      l10n.programDayExercises(day.exerciseCount),
      for (final type in day.groupTypes) type.label(l10n),
    ].join(' · ');

    final arenaTitles = [
      for (final block in day.leaderboardBlocks)
        block.leaderboard!.title.isEmpty
            ? l10n.programMapLegendArena
            : block.leaderboard!.title,
    ];

    return Card(
      clipBehavior: Clip.antiAlias,
      color: isNext ? palette.sky.withValues(alpha: AppOpacity.faint) : null,
      child: Semantics(
        button: onTap != null,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppDimens.listCardHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              child: Row(
                children: [
                  ProgramDayBadge(
                    kind: completed
                        ? ProgramDayBadgeKind.done
                        : isNext
                        ? ProgramDayBadgeKind.next
                        : ProgramDayBadgeKind.todo,
                    dayNumber: day.dayNumber,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(l10n.dayLabel(day.dayNumber), style: textTheme.titleMedium),
                            for (final title in arenaTitles)
                              ProgramTag(label: '🏆 $title'),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          details,
                          style: textTheme.bodySmall?.copyWith(
                            color: tokens.mutedForeground,
                          ),
                        ),
                        if (completed && at == null) ...[
                          const SizedBox(height: AppSpacing.sm),
                          const CompletedStatus(),
                        ],
                      ],
                    ),
                  ),
                  if (onTap != null)
                    Icon(Icons.chevron_right, color: tokens.mutedForeground),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
