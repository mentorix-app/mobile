import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/today/domain/entities/arena_change.dart';
import 'package:mentorix_app/features/today/presentation/cubit/arena_changes_cubit.dart';
import 'package:mentorix_app/features/today/presentation/cubit/today_block_state.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// «Арена · с прошлого раза» (F7): «теперь #5 из 9 ↓1», «+3 🔥». Нет изменений,
/// загрузка или ошибка — блок скрыт: это новость, а не обязательная часть.
class ArenaChangesCard extends StatelessWidget {
  const ArenaChangesCard({super.key, this.onOpen});

  /// Тап — рейтинг (маршрут Арены подключает ветка arena).
  final ValueChanged<ArenaChange>? onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final textTheme = Theme.of(context).textTheme;

    return BlocBuilder<ArenaChangesCubit, TodayBlockState<List<ArenaChange>>>(
      builder: (context, state) {
        final items = state.data ?? const [];
        if (items.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: AppSpacing.md),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                    child: Text(l10n.todayArenaTitle, style: textTheme.titleSmall),
                  ),
                  for (final item in items)
                    Semantics(
                      key: ValueKey(item.leaderboardId),
                      button: onOpen != null,
                      child: InkWell(
                        onTap: onOpen == null ? null : () => onOpen!(item),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.sm,
                          ),
                          child: Row(
                            children: [
                              const Text('🏆', style: TextStyle(fontSize: AppDimens.emojiMd)),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.title, style: textTheme.bodyMedium),
                                    if (item.rank != null &&
                                        item.participantsCount != null)
                                      Text(
                                        l10n.todayArenaRank(
                                          item.rank!,
                                          item.participantsCount!,
                                        ),
                                        style: textTheme.bodySmall?.copyWith(
                                          color: tokens.mutedForeground,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              if (item.newReactions > 0)
                                Text(
                                  l10n.todayArenaReactions(item.newReactions),
                                  style: textTheme.labelMedium,
                                ),
                              if (item.rankDelta != 0) ...[
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  item.rankDelta > 0
                                      ? '↑${item.rankDelta}'
                                      : '↓${-item.rankDelta}',
                                  style: textTheme.labelMedium?.copyWith(
                                    color: item.rankDelta > 0
                                        ? context.themeExt.brand.successText
                                        : tokens.destructive,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
