import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/widgets/adaptive_refresh_scroll_view.dart';
import 'package:mentorix_app/core/widgets/large_title_sliver_app_bar.dart';
import 'package:mentorix_app/core/widgets/sliver_bottom_bar_inset.dart';
import 'package:mentorix_app/features/workout/domain/entities/trainer_program.dart';
import 'package:mentorix_app/features/workout/presentation/day_screen_actions.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/completed_day_card.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/completed_day_footer.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/day_app_bar.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/day_block_item.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/program_staggered_entrance.dart';

/// Содержимое тренировочного дня (S-11): если день выполнен (по
/// `completed_days` сервера) — сверху карточка «Выполнено» с временем отметки,
/// затем блоки по порядку — заметки тренера стикерами, комплексы Арены
/// карточками с градиентом, остальное обычными блоками — и в конце переход к
/// результатам. Обновляется свайпом вниз. Кнопка «Отметить выполненной»
/// закреплена снизу самим экраном (`DayScreenBody`).
class DayView extends StatelessWidget {
  const DayView({
    super.key,
    required this.title,
    required this.trainerId,
    required this.located,
    required this.data,
    required this.onRefresh,
    this.actions = const DayScreenActions(),
  });

  /// «Неделя N, день M».
  final String title;
  final String trainerId;
  final LocatedDay located;
  final TrainerProgram data;
  final Future<void> Function() onRefresh;
  final DayScreenActions actions;

  @override
  Widget build(BuildContext context) {
    final day = located.day;
    final completed = data.isCompleted(day);
    // Пустая заметка не показывается.
    final blocks = [
      for (final block in day.blocks)
        if (!block.isNote || block.instruction.isNotEmpty) block,
    ];
    final details = actions.completionDetailsBuilder;

    return AdaptiveRefreshScrollView(
      onRefresh: onRefresh,
      edgeOffset: LargeTitleSliverAppBar.collapsedExtent(context),
      headerSlivers: [DayAppBar(title: title, trainerId: trainerId)],
      slivers: [
        if (completed)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              0,
            ),
            sliver: SliverToBoxAdapter(
              child: CompletedDayCard(
                completedAt: data.completedAtFor(day),
                details: switch (data.completionIdFor(day)) {
                  final id? when details != null => details(context, id),
                  _ => null,
                },
              ),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          sliver: SliverList.separated(
            itemCount: blocks.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xl),
            itemBuilder: (context, index) {
              final block = blocks[index];

              return ProgramStaggeredEntrance(
                key: ValueKey('${block.id}/$index'),
                index: index,
                child: DayBlockItem(
                trainerName: data.trainerName,
                actions: actions,
                ref: DayBlockRef(
                  trainerId: trainerId,
                  dayKey: day.dayKey,
                  weekNumber: located.weekNumber,
                  dayNumber: day.dayNumber,
                  block: block,
                  dayCompleted: completed,
                  programVersionId: data.assignment?.programVersionId,
                ),
                ),
              );
            },
          ),
        ),
        if (completed)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            sliver: SliverToBoxAdapter(
              child: CompletedDayFooter(trainerId: trainerId),
            ),
          ),
        const SliverBottomBarInset(),
      ],
    );
  }
}
