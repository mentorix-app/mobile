import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/features/calendar/presentation/calendar_navigation.dart';
import 'package:mentorix_app/features/today/domain/entities/next_workout.dart';
import 'package:mentorix_app/features/today/presentation/theme/today_palette.dart';
import 'package:mentorix_app/features/workout/presentation/block_type_label.dart';
import 'package:mentorix_app/features/workout/presentation/localized_name.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Hero-карточка «Следующая тренировка» одного тренера (F7): `brand-navy`,
/// «Неделя N · День M», программа и тренер, чипы типов блоков, «Открыть
/// тренировку». Без программы или пройденная — текст и «Открыть программу».
class NextWorkoutCard extends StatelessWidget {
  const NextWorkoutCard({super.key, required this.item});

  final NextWorkout item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    const ink = TodayPalette.onBrandNavy;
    final muted = ink.withValues(alpha: 0.75);
    final program = localizedName(
      name: item.programName,
      nameRu: item.programNameRu,
      localeName: l10n.localeName,
    );
    final isNext = item.kind == NextWorkoutKind.next;
    final action = isNext ? l10n.todayNextWorkoutOpen : l10n.todayNextWorkoutOpenProgram;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: TodayPalette.brandNavy,
        borderRadius: BorderRadius.circular(AppRadii.xl2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.todayNextWorkoutLabel,
                  style: textTheme.labelMedium?.copyWith(color: muted),
                ),
              ),
              if (item.totalDays > 0)
                Text(
                  l10n.todayNextWorkoutProgress(item.completedDays, item.totalDays),
                  style: textTheme.labelMedium?.copyWith(color: muted),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            switch (item.kind) {
              NextWorkoutKind.next => l10n.todayNextWorkoutDay(
                item.weekNumber,
                item.dayNumber,
              ),
              NextWorkoutKind.noProgram => l10n.todayNextWorkoutNoProgram,
              NextWorkoutKind.finished => l10n.todayNextWorkoutFinished,
            },
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.headlineSmall?.copyWith(
              color: ink,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            [program, item.trainerName].where((s) => s.isNotEmpty).join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(color: muted),
          ),
          if (item.blockTypes.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final type in item.blockTypes)
                  Container(
                    key: ValueKey(type),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: ink.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppRadii.xl3),
                    ),
                    child: Text(
                      type.label(l10n),
                      style: textTheme.labelSmall?.copyWith(color: ink),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          if (item.kind != NextWorkoutKind.noProgram)
            GlassButton.custom(
              onTap: () => isNext
                  ? CalendarNavigation.openWorkoutDay(
                      context,
                      trainerId: item.trainerId,
                      dayKey: item.dayKey,
                    )
                  : CalendarNavigation.openProgram(context, item.trainerId),
              label: action,
              width: double.infinity,
              height: 48,
              shape: const LiquidRoundedSuperellipse(borderRadius: 24),
              useOwnLayer: true,
              quality: GlassQuality.premium,
              child: Center(
                child: Text(
                  action,
                  style: textTheme.labelLarge?.copyWith(
                    color: ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
