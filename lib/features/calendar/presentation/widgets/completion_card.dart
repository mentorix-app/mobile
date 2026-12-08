import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/calendar/domain/entities/day_completion.dart';
import 'package:mentorix_app/features/today/presentation/theme/today_palette.dart';
import 'package:mentorix_app/features/workout/presentation/localized_name.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Отметка дня в листе S-32 и под календарём: неделя и день, программа и
/// тренер, время, «Твой отзыв», ответ тренера или «ждёт ответа», результаты
/// Арены; «Открыть день» — только для текущего назначения (MOB-10.4).
class CompletionCard extends StatelessWidget {
  const CompletionCard({
    super.key,
    required this.completion,
    this.onOpenDay,
  });

  final DayCompletion completion;

  /// `null` — кнопки нет.
  final VoidCallback? onOpenDay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final textTheme = Theme.of(context).textTheme;
    final brightness = Theme.of(context).brightness;
    final program = localizedName(
      name: completion.programName,
      nameRu: completion.programNameRu,
      localeName: l10n.localeName,
    );
    final time = DateFormat.Hm(l10n.localeName)
        .format(completion.completedAt.toLocal());
    final reply = completion.trainerComment;
    final canOpen = onOpenDay != null && completion.canOpenDay;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.calendarCompletionWeekDay(
                      completion.weekNumber,
                      completion.dayNumber,
                    ),
                    style: textTheme.titleSmall?.copyWith(
                      color: TodayPalette.successText(brightness),
                    ),
                  ),
                ),
                Text(
                  time,
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.mutedForeground,
                  ),
                ),
              ],
            ),
            Text(
              [program, completion.trainerDisplayName]
                  .where((s) => s.isNotEmpty)
                  .join(' · '),
              style: textTheme.bodySmall?.copyWith(color: tokens.mutedForeground),
            ),
            if (completion.resultText.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.calendarCompletionYourReview,
                style: textTheme.labelMedium?.copyWith(
                  color: tokens.mutedForeground,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(completion.resultText, style: textTheme.bodyMedium),
            ],
            const SizedBox(height: AppSpacing.md),
            if (reply == null)
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: TodayPalette.medalGold,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    l10n.calendarCompletionAwaiting,
                    style: textTheme.bodySmall?.copyWith(
                      color: tokens.mutedForeground,
                    ),
                  ),
                ],
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: TodayPalette.brandSky.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  border: Border.all(
                    color: TodayPalette.brandSky.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (completion.trainerDisplayName.isNotEmpty)
                      Text(
                        completion.trainerDisplayName,
                        style: textTheme.labelMedium?.copyWith(
                          color: TodayPalette.link(brightness),
                        ),
                      ),
                    Text(reply.text, style: textTheme.bodyMedium),
                  ],
                ),
              ),
            for (final result in completion.arenaResults) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                key: ValueKey(result.leaderboardId),
                result.rank != null && result.participantsCount != null
                    ? l10n.calendarCompletionArenaRank(
                        result.title,
                        result.rank!,
                        result.participantsCount!,
                      )
                    : l10n.calendarCompletionArenaTitle(result.title),
                style: textTheme.bodySmall,
              ),
            ],
            if (canOpen) ...[
              const SizedBox(height: AppSpacing.md),
              Align(
                alignment: Alignment.centerLeft,
                child: GlassButton.custom(
                  onTap: onOpenDay!,
                  label: l10n.calendarCompletionOpenDay,
                  height: 40,
                  shape: const LiquidRoundedSuperellipse(borderRadius: 20),
                  useOwnLayer: true,
                  quality: GlassQuality.premium,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        l10n.calendarCompletionOpenDay,
                        style: textTheme.labelLarge?.copyWith(
                          color: TodayPalette.link(brightness),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
