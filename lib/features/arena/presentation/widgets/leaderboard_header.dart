import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard.dart';
import 'package:mentorix_app/features/arena/presentation/arena_score_format.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Строки под названием рейтинга: кэп, где комплекс в программе и «10 из 12».
/// Само название — в крупной шапке экрана.
class LeaderboardHeader extends StatelessWidget {
  const LeaderboardHeader({super.key, required this.leaderboard});

  final Leaderboard leaderboard;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ext = context.themeExt;
    final text = Theme.of(context).textTheme;
    final b = leaderboard;
    final cap = b.block.timeCapSec;
    final details = [
      ArenaScoreFormat.typeLabel(b.scoreType, l10n),
      if (cap != null) l10n.arenaCapLabel(ArenaScoreFormat.duration(cap)),
      if (b.block.instruction != null) b.block.instruction!,
    ].join(' · ');
    final where = [
      '«${b.day.programNameFor(l10n.localeName)}»',
      l10n.arenaWeekDayShort(b.day.weekNumber, b.day.dayNumber),
    ].join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text(
                details,
                style: text.bodySmall?.copyWith(color: ext.mutedForeground),
              ),
            ),
            if (!b.locked && !b.isEmpty) ...[
              const SizedBox(width: AppSpacing.sm),
              Text(
                l10n.arenaSubmittedOf(b.submittedCount, b.participantsCount),
                style: text.bodyMedium?.copyWith(color: ext.foreground),
              ),
            ],
          ],
        ),
        Text(where, style: text.bodySmall?.copyWith(color: ext.mutedForeground)),
      ],
    );
  }
}
