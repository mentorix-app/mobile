import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_button.dart';
import 'package:mentorix_app/features/arena/arena_entry.dart';
import 'package:mentorix_app/features/arena/domain/arena_ranking.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_notify_offer.dart';
import 'package:mentorix_app/features/arena/presentation/arena_score_format.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_confetti.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_medal.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_notify_card.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_reveal_stats.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/rank_reveal_number.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Раскрытие места (S-18, MOB-1.4): после первой отправки или смены места.
/// Анимация числа, медаль и конфетти для топ-3, хаптик, «до N-го места» и
/// лидер — из `entries`. Здесь же — предложение уведомлений (S-31, MOB-3.2).
class RankRevealScreen extends StatelessWidget {
  const RankRevealScreen({
    super.key,
    required this.args,
    required this.onOpenLeaderboard,
    required this.onDone,
    this.notifyOffer,
    this.onEnableNotifications,
  });

  final ArenaRevealArgs args;
  final VoidCallback onOpenLeaderboard;
  final VoidCallback onDone;

  /// Что предложить (S-31): `null` — уведомления уже настроены.
  final Future<ArenaNotifyOffer?> Function()? notifyOffer;
  final Future<void> Function(ArenaNotifyOffer offer)? onEnableNotifications;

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
    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: SafeArea(
                  minimum: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                children: [
                  const Spacer(),
                  if (podium) ArenaMedal(rank: rank, size: AppDimens.medalLg),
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
                          // Не цветом медали: золото и серебро на белом
                          // не дают и 2:1. Цвет места несёт медаль выше.
                          color: ext.foreground,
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
                  ArenaRevealStats(
                    rows: [
                      if (my != null)
                        (
                          label: l10n.arenaRevealYourResult,
                          value: ArenaScoreFormat.format(my.score, b.scoreType, l10n),
                          accent: false,
                        ),
                      if (above != null)
                        (
                          label: l10n.arenaRevealToNext(above.rank, above.displayName),
                          value:
                              gap ??
                              ArenaScoreFormat.format(above.score, b.scoreType, l10n),
                          accent: gap != null,
                        ),
                      if (leader != null && leader != above)
                        (
                          label: l10n.arenaRevealLeader(leader.displayName),
                          value: ArenaScoreFormat.format(leader.score, b.scoreType, l10n),
                          accent: false,
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  const Spacer(),
                  AppButton(
                    label: l10n.arenaRevealOpenLeaderboard,
                    variant: AppButtonVariant.arena,
                    onPressed: onOpenLeaderboard,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppButton(label: l10n.arenaRevealDone, onPressed: onDone),
                  if ((notifyOffer, onEnableNotifications)
                      case (final load?, final enable?))
                    ArenaNotifyCard(load: load, onEnable: enable),
                ],
                  ),
                ),
              ),
            ],
          ),
          if (podium) const Positioned.fill(child: ArenaConfetti()),
        ],
      ),
    );
  }
}
