import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/empty_state.dart';
import 'package:mentorix_app/features/arena/domain/entities/arena_program_day.dart';
import 'package:mentorix_app/features/arena/presentation/cubit/arena_list_state.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_board_card.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_program_filter.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Содержимое табло сливерами: подзаголовок, фильтр и карточки или пустые
/// состояния «Нет тренера» / «Нет комплексов Арены».
class ArenaBoardSlivers extends StatelessWidget {
  const ArenaBoardSlivers({
    super.key,
    required this.state,
    required this.hasTrainer,
    required this.onProgramSelected,
    required this.onOpenLeaderboard,
    required this.onOpenDay,
  });

  final ArenaListLoaded state;
  final bool hasTrainer;
  final ValueChanged<String?> onProgramSelected;
  final ValueChanged<String> onOpenLeaderboard;
  final ValueChanged<ArenaProgramDay> onOpenDay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (state.all.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: hasTrainer
            ? EmptyState(
                icon: Icons.emoji_events_outlined,
                title: l10n.arenaNoBoardsTitle,
                body: l10n.arenaNoBoardsBody,
              )
            : EmptyState(
                icon: Icons.person_search_outlined,
                title: l10n.arenaNoTrainerTitle,
                body: l10n.arenaNoTrainerBody,
              ),
      );
    }
    return SliverMainAxisGroup(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.arenaSubtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: context.themeExt.mutedForeground,
                  ),
                ),
                if (state.programs.length > 1) ...[
                  const SizedBox(height: AppSpacing.md),
                  ArenaProgramFilter(
                    programs: state.programs,
                    selected: state.programId,
                    onSelected: onProgramSelected,
                  ),
                ],
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          sliver: SliverList.separated(
            itemCount: state.items.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, i) {
              final item = state.items[i];
              return ArenaBoardCard(
                key: ValueKey(item.summary.leaderboardId),
                item: item,
                onTap: () => onOpenLeaderboard(item.summary.leaderboardId),
                onOpenDay: () => onOpenDay(item.summary.day),
              );
            },
          ),
        ),
      ],
    );
  }
}
