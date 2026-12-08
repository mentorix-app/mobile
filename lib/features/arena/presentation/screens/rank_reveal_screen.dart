import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/arena/arena_entry.dart';
import 'package:mentorix_app/features/arena/domain/arena_ranking.dart';
import 'package:mentorix_app/features/arena/presentation/arena_score_format.dart';
import 'package:mentorix_app/features/arena/presentation/theme/arena_palette.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_action_button.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_confetti.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_medal.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/rank_reveal_number.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Раскрытие места (S-18, MOB-1.4): после первой отправки или смены места.
/// Анимация числа, медаль и конфетти для топ-3, хаптик, «до N-го места» и
/// лидер — из `entries`. Запрос уведомлений (S-31) — задача F3, не здесь.
class RankRevealScreen extends StatelessWidget {
  const RankRevealScreen({
    super.key,
    required this.args,
    required this.onOpenLeaderboard,
    required this.onDone,
  });

  final ArenaRevealArgs args;
  final VoidCallback onOpenLeaderboard;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ext = context.themeExt;
    final text = Theme.of(context).textTheme;
    final b = args.leaderboard;
    final my = b.myResult;
    final rank = my?.rank ?? b.submittedCount;
    final podium = rank >= 1 && rank <= 3;
    final above = ArenaRanking.nextAbove(b.entries, rank);
    final leader = ArenaRanking.leader(b.entries);
    final gap = my == null || above == null
        ? null
        : ArenaScoreFormat.gap(my.score, above, b.scoreType, l10n);
    final muted = text.bodyMedium?.copyWith(color: ext.mutedForeground);
    final strong = text.bodyMedium?.copyWith(
      color: ext.foreground,
      fontWeight: FontWeight.w600,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    Widget line(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(child: Text(label, style: muted)),
          Text(value, style: strong),
        ],
      ),
    );

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                children: [
                  const Spacer(),
                  if (podium) ArenaMedal(rank: rank, size: 72),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    l10n.arenaRevealPlace(b.title).toUpperCase(),
                    style: text.labelMedium?.copyWith(
                      color: ext.mutedForeground,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      RankRevealNumber(
                        from: args.previousRank ?? b.submittedCount,
                        to: rank,
                        podium: podium,
                        style: text.displayLarge!.copyWith(
                          color: podium
                              ? ArenaPalette.medal(rank)
                              : ext.foreground,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        l10n.arenaOfTotal(b.submittedCount),
                        style: text.titleLarge?.copyWith(
                          color: ext.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    [
                      if (rank == 1) l10n.arenaRevealGold,
                      if (rank == 2) l10n.arenaRevealSilver,
                      if (rank == 3) l10n.arenaRevealBronze,
                      l10n.arenaRevealBetterThan(
                        ArenaRanking.betterThanPercent(
                          rank: rank,
                          total: b.submittedCount,
                        ),
                      ),
                    ].join(' '),
                    textAlign: TextAlign.center,
                    style: text.bodyLarge?.copyWith(color: ext.foreground),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  if (my != null)
                    line(
                      l10n.arenaRevealYourResult,
                      ArenaScoreFormat.format(my.score, b.scoreType, l10n),
                    ),
                  if (above != null)
                    line(
                      l10n.arenaRevealToNext(above.rank, above.displayName),
                      gap ??
                          ArenaScoreFormat.format(above.score, b.scoreType, l10n),
                    ),
                  if (leader != null && leader != above)
                    line(
                      l10n.arenaRevealLeader(leader.displayName),
                      ArenaScoreFormat.format(leader.score, b.scoreType, l10n),
                    ),
                  const Spacer(),
                  ArenaActionButton(
                    label: l10n.arenaRevealOpenLeaderboard,
                    accent: true,
                    onPressed: onOpenLeaderboard,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ArenaActionButton(label: l10n.arenaRevealDone, onPressed: onDone),
                ],
              ),
            ),
          ),
          if (podium) const Positioned.fill(child: ArenaConfetti()),
        ],
      ),
    );
  }
}
