import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard_summary.dart';
import 'package:mentorix_app/features/arena/presentation/arena_score_format.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/arena_list_state.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_change_badge.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_day_link.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_gradient_frame.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_top_three_row.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Карточка табло (S-15). Открытая — моё место, результат, топ-3 и дельта;
/// закрытая — замок, «N из M», «Откроется после вашего результата» и ссылка
/// на день; снятая — «Снят тренером».
class ArenaBoardCard extends StatelessWidget {
  const ArenaBoardCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onOpenDay,
  });

  final ArenaBoardItem item;
  final VoidCallback onTap;
  final VoidCallback onOpenDay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ext = context.themeExt;
    final text = Theme.of(context).textTheme;
    final s = item.summary;
    final open = s.isOpen;
    final hidden = s.myStatus == MyLeaderboardStatus.hidden;
    final subtitle = [
      s.day.programNameFor(l10n.localeName),
      l10n.arenaWeekDayShort(s.day.weekNumber, s.day.dayNumber),
      ArenaScoreFormat.typeLabel(s.scoreType, l10n),
    ].join(' · ');

    final trailing = switch ((open, hidden)) {
      (true, false) => Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (s.myRank != null)
            Text(
              l10n.arenaRankOf(s.myRank!, s.submittedCount),
              style: text.titleMedium?.copyWith(
                color: ext.foreground,
                fontWeight: FontWeight.w600,
              ),
            ),
          if (s.myScore != null)
            Text(
              ArenaScoreFormat.format(s.myScore!, s.scoreType, l10n),
              style: text.bodySmall?.copyWith(
                color: ext.mutedForeground,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          if (item.change.hasChange) ArenaChangeBadge(change: item.change),
        ],
      ),
      (true, true) => Text(
        l10n.arenaHiddenStatus,
        style: text.bodySmall?.copyWith(color: ext.destructive),
      ),
      _ => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.lock_outline,
            size: AppDimens.iconSm,
            color: ext.mutedForeground,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            l10n.arenaSubmittedOf(s.submittedCount, s.participantsCount),
            style: text.bodySmall?.copyWith(color: ext.mutedForeground),
          ),
        ],
      ),
    };

    return ArenaGradientFrame(
      active: open && !hidden,
      child: Material(
        type: MaterialType.transparency,
        child: Semantics(
          button: true,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadii.component),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.title,
                              style: text.titleMedium?.copyWith(
                                color: ext.cardForeground,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: AppDimens.gapMicro),
                            Text(
                              subtitle,
                              style: text.bodySmall?.copyWith(
                                color: ext.mutedForeground,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      trailing,
                    ],
                  ),
                  if (open && !hidden && s.top.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    Divider(height: AppDimens.hairline, color: ext.border),
                    const SizedBox(height: AppSpacing.sm),
                    ArenaTopThreeRow(top: s.top, scoreType: s.scoreType),
                  ],
                  if (!open) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      s.submittedCount == 0
                          ? l10n.arenaEmptyTitle
                          : l10n.arenaLockedHint,
                      style: text.bodySmall?.copyWith(color: ext.mutedForeground),
                    ),
                    ArenaDayLink(day: s.day, onTap: onOpenDay),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
