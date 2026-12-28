import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/skeleton_box.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard.dart';
import 'package:mentorix_app/features/arena/presentation/arena_score_format.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/arena_day_cubit.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/arena_day_state.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_avatar_stack.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/arena_submitted_count.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Статус комплекса в дне (MOB-1.2): «9 из 12 закрыли», а после своего
/// результата — он сам и «Ваше место #3 из 10 ›». Кубит — из `ArenaDayScope`.
class ArenaDayStatus extends StatelessWidget {
  const ArenaDayStatus({super.key, this.onOpenLeaderboard});

  /// `null` — без перехода в рейтинг (S-14: уйти значит потерять текст).
  final VoidCallback? onOpenLeaderboard;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final textTheme = Theme.of(context).textTheme;

    return BlocBuilder<ArenaDayCubit, ArenaDayState>(
      builder: (context, state) => switch (state) {
        ArenaDayLoading() => const SkeletonBox(
          height: AppDimens.skeletonLine,
          width: AppDimens.skeletonWidthMd,
        ),
        ArenaDayUnavailable() => const SizedBox.shrink(),
        ArenaDayLoaded(leaderboard: Leaderboard(myResult: null) && final b) =>
          Row(
            children: [
              if (b.teaserAvatars.isNotEmpty) ...[
                ArenaAvatarStack(avatars: b.teaserAvatars),
                const SizedBox(width: AppSpacing.sm),
              ],
              Expanded(
                child: ArenaSubmittedCount(
                  submitted: b.submittedCount,
                  participants: b.participantsCount,
                ),
              ),
            ],
          ),
        ArenaDayLoaded(leaderboard: final b) => Semantics(
          button: onOpenLeaderboard != null,
          child: InkWell(
            onTap: onOpenLeaderboard,
            child: Row(
              children: [
                Text(
                  ArenaScoreFormat.format(b.myResult!.score, b.scoreType, l10n),
                  style: textTheme.titleMedium,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        switch (b.myResult!.rank) {
                          final rank? => l10n.dayArenaMyPlace(
                            rank,
                            // Место — среди закрывших, как в раскрытии места и на
                            // вкладке Арены.
                            b.submittedCount,
                          ),
                          null => l10n.arenaHiddenStatus,
                        },
                        textAlign: TextAlign.end,
                        style: textTheme.bodyMedium?.copyWith(
                          color: tokens.mutedForeground,
                        ),
                      ),
                      // Снят тренером: причину автор видит и в дне (R-1.16).
                      if (b.myResult!.hidden?.reason case final reason?
                          when reason.isNotEmpty)
                        Text(
                          l10n.arenaHiddenReason(reason),
                          textAlign: TextAlign.end,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: tokens.mutedForeground,
                          ),
                        ),
                    ],
                  ),
                ),
                if (onOpenLeaderboard != null)
                  Icon(Icons.chevron_right, color: tokens.mutedForeground),
              ],
            ),
          ),
        ),
      },
    );
  }
}
