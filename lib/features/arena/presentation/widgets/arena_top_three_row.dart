import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard_summary.dart';
import 'package:mentorix_app/features/arena/domain/entities/score_type.dart';
import 'package:mentorix_app/features/arena/presentation/arena_score_format.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_medal.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Топ-3 в карточке табло: «① Дмитрий 6:58 ② Анна 7:10 ③ Игорь 7:22», три
/// равных слота.
class ArenaTopThreeRow extends StatelessWidget {
  const ArenaTopThreeRow({super.key, required this.top, required this.scoreType});

  final List<LeaderboardTopEntry> top;
  final ScoreType scoreType;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ext = context.themeExt;
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: ext.foreground,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Row(
      children: [
        for (var i = 0; i < 3; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: i < top.length
                ? Row(
                    children: [
                      ArenaMedal(rank: top[i].rank, size: AppDimens.medalSm),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          '${top[i].displayName.split(' ').first} '
                          '${ArenaScoreFormat.format(top[i].score, scoreType, l10n)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: style,
                        ),
                      ),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ],
    );
  }
}
