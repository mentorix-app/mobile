import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard_entry.dart';
import 'package:mentorix_app/features/arena/domain/entities/score_type.dart';
import 'package:mentorix_app/features/arena/presentation/arena_score_format.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_avatar.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_medal.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Строка рейтинга: место, аватар, имя, результат и 🔥. Своя — подсвечена
/// `brand-sky`.
class LeaderboardRow extends StatelessWidget {
  const LeaderboardRow({
    super.key,
    required this.entry,
    required this.scoreType,
    required this.onTap,
  });

  static const height = 56.0;

  final LeaderboardEntry entry;
  final ScoreType scoreType;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ext = context.themeExt;
    final text = Theme.of(context).textTheme;
    final sky = context.themeExt.brand.skyText;
    final me = entry.isMe;
    return Material(
      color: me ? context.themeExt.brand.sky.withValues(alpha: AppOpacity.subtle) : Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadii.component),
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadii.component),
          child: SizedBox(
            height: height,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Row(
                children: [
                  ArenaMedal(rank: entry.rank),
                  const SizedBox(width: AppSpacing.sm),
                  ArenaAvatar(
                    name: entry.displayName,
                    avatarUrl: entry.avatarUrl,
                    highlighted: me,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      me ? l10n.arenaYou : entry.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium?.copyWith(
                        color: me ? sky : ext.foreground,
                        fontWeight: me ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ),
                  Text(
                    ArenaScoreFormat.format(entry.score, scoreType, l10n),
                    style: text.bodyMedium?.copyWith(
                      color: ext.foreground,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  SizedBox(
                    width: AppDimens.rankColumnWidth,
                    child: entry.reactionsCount > 0
                        ? Text(
                            '🔥 ${entry.reactionsCount}',
                            textAlign: TextAlign.end,
                            style: text.bodySmall?.copyWith(
                              color: entry.reactedByMe
                                  ? ext.foreground
                                  : ext.mutedForeground,
                            ),
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
