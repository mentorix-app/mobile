import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_button.dart';
import 'package:mentorix_app/features/arena/domain/entities/leaderboard.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_avatar_stack.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/leaderboard_header.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/leaderboard_hidden_banner.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Закрытый рейтинг (S-16, R-1.11): размытый подиум из заглушек (имён и
/// результатов в ответе нет), «N из M уже закрыли», аватары и кнопка в день.
/// Ввода результата здесь нет (R-1.21). Пустой рейтинг (ни одного результата) —
/// тот же экран с «Пока никто не закрыл». Свой результат снят тренером, а других
/// в рейтинге нет, — под шапкой баннер с причиной (R-1.16), как в открытом.
class LeaderboardLockedView extends StatelessWidget {
  const LeaderboardLockedView({
    super.key,
    required this.leaderboard,
    required this.onOpenDay,
  });

  final Leaderboard leaderboard;
  final VoidCallback onOpenDay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ext = context.themeExt;
    final text = Theme.of(context).textTheme;
    final b = leaderboard;
    final empty = b.submittedCount == 0;
    final shown = b.teaserAvatars.length.clamp(0, ArenaAvatarStack.maxShown);
    final hidden = b.myResult?.hidden;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LeaderboardHeader(leaderboard: b),
          if (hidden != null) ...[
            const SizedBox(height: AppSpacing.lg),
            LeaderboardHiddenBanner(
              reason: hidden.reason,
              day: b.day,
              onOpenDay: onOpenDay,
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          if (!empty)
            ExcludeSemantics(
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final h in const [64.0, 88.0, 48.0, 36.0, 28.0, 22.0])
                      Expanded(
                        child: Container(
                          height: h,
                          margin: const EdgeInsets.symmetric(horizontal: AppDimens.gapMicro),
                          decoration: BoxDecoration(
                            color: ext.muted,
                            borderRadius: BorderRadius.circular(AppRadii.component),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.xl),
          Icon(
            empty ? Icons.emoji_events_outlined : Icons.lock_outline,
            size: AppDimens.iconXxl,
            color: ext.mutedForeground,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            empty
                ? l10n.arenaEmptyTitle
                : l10n.arenaLockedDone(b.submittedCount, b.participantsCount),
            textAlign: TextAlign.center,
            style: text.titleMedium?.copyWith(
              color: ext.foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (!empty && shown > 0) ...[
            const SizedBox(height: AppSpacing.md),
            Center(
              child: ArenaAvatarStack(
                avatars: b.teaserAvatars,
                extra: b.submittedCount - shown,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Text(
            empty
                ? l10n.arenaEmptyBody(b.day.weekNumber, b.day.dayNumber)
                : l10n.arenaLockedBody,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: ext.mutedForeground),
          ),
          if (empty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.arenaEmptyParticipants(b.participantsCount, b.submittedCount),
              textAlign: TextAlign.center,
              style: text.bodySmall?.copyWith(color: ext.mutedForeground),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: l10n.arenaOpenDay(b.day.weekNumber, b.day.dayNumber),
            variant: AppButtonVariant.arena,
            onPressed: onOpenDay,
          ),
        ],
      ),
    );
  }
}
