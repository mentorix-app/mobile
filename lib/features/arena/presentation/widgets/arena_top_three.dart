import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard_summary.dart';
import 'package:mentorix_app/features/arena/domain/entities/score_type.dart';
import 'package:mentorix_app/features/arena/presentation/arena_score_format.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_medal.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Топ-3 в карточке табло, по строке на атлета: место, имя целиком, результат по
/// правому краю. В одну строку на троих имена сокращались до двух-трёх букв.
class ArenaTopThree extends StatelessWidget {
  const ArenaTopThree({super.key, required this.top, required this.scoreType});

  final List<LeaderboardTopEntry> top;
  final ScoreType scoreType;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: context.themeExt.foreground,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return Column(
      children: [
        for (final (i, entry) in top.take(3).indexed)
          Padding(
            key: ValueKey(i),
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Row(
              children: [
                ArenaMedal(rank: entry.rank, size: AppDimens.medalMd),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    entry.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: style,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  ArenaScoreFormat.format(entry.score, scoreType, l10n),
                  style: style?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
