import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard_entry.dart';
import 'package:mentorix_app/features/arena/domain/entities/score_type.dart';
import 'package:mentorix_app/features/arena/presentation/arena_score_format.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_avatar.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Подиум топ-3: второе, первое, третье места столбиками медального цвета.
/// Равные делят место (R-1.12) — на подиуме стоят первые три строки.
class LeaderboardPodium extends StatelessWidget {
  const LeaderboardPodium({
    super.key,
    required this.entries,
    required this.scoreType,
    required this.onTap,
  });

  final List<LeaderboardEntry> entries;
  final ScoreType scoreType;
  final ValueChanged<LeaderboardEntry> onTap;

  static const _heights = [88.0, 64.0, 48.0];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ext = context.themeExt;
    final text = Theme.of(context).textTheme;
    final top = entries.take(3).toList();
    final order = [if (top.length > 1) 1, 0, if (top.length > 2) 2];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final i in order)
          Expanded(
            child: Semantics(
              button: true,
              child: GestureDetector(
                onTap: () => onTap(top[i]),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                  child: Column(
                    children: [
                      ArenaAvatar(
                        name: top[i].displayName,
                        avatarUrl: top[i].avatarUrl,
                        size: i == 0 ? 52 : 44,
                        highlighted: top[i].isMe,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        top[i].isMe ? l10n.arenaYou : top[i].displayName,
                        // Имя и фамилия в трети экрана — на двух строках.
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall?.copyWith(color: ext.foreground),
                      ),
                      Text(
                        ArenaScoreFormat.format(top[i].score, scoreType, l10n),
                        style: text.bodyMedium?.copyWith(
                          color: ext.foreground,
                          fontWeight: FontWeight.w600,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Container(
                        height: _heights[i],
                        alignment: Alignment.topCenter,
                        padding: const EdgeInsets.only(top: AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: context.themeExt.brand.medal(top[i].rank) ?? ext.muted,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(AppRadii.component),
                          ),
                        ),
                        child: Text(
                          '${top[i].rank}',
                          style: text.titleLarge?.copyWith(
                            color: context.themeExt.brand.onMedal,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
