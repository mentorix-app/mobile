import 'package:flutter/material.dart';
import 'package:mentorix_app/core/widgets/large_title_sliver_app_bar.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/widgets/adaptive_refresh_scroll_view.dart';
import 'package:mentorix_app/core/widgets/sliver_bottom_bar_inset.dart';
import 'package:mentorix_app/features/auth/domain/entities/linked_trainer.dart';
import 'package:mentorix_app/features/trainers/presentation/cubit/trainer_summaries_state.dart';
import 'package:mentorix_app/features/trainers/presentation/widgets/add_trainer_button.dart';
import 'package:mentorix_app/features/trainers/presentation/widgets/trainer_overview_card.dart';

/// Список карточек тренеров S-09 и «Добавить тренера по коду» в конце.
/// Прокрутка уходит под панель вкладок, последняя строка — над ней.
class TrainersOverviewList extends StatelessWidget {
  const TrainersOverviewList({
    super.key,
    required this.title,
    required this.trainers,
    required this.summaries,
    required this.onRefresh,
    required this.onTrainerTap,
    required this.onAddTrainer,
  });

  final List<LinkedTrainer> trainers;
  final TrainerSummariesState summaries;
  final Future<void> Function() onRefresh;

  /// Крупный заголовок вкладки.
  final String title;
  final ValueChanged<LinkedTrainer> onTrainerTap;
  final VoidCallback onAddTrainer;

  @override
  Widget build(BuildContext context) {
    return AdaptiveRefreshScrollView(
      onRefresh: onRefresh,
      edgeOffset: LargeTitleSliverAppBar.collapsedExtent(context),
      headerSlivers: [LargeTitleSliverAppBar(title: title)],
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            0,
          ),
          sliver: SliverList.separated(
            itemCount: trainers.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final trainer = trainers[index];

              return TrainerOverviewCard(
                key: ValueKey(trainer.trainerId),
                trainer: trainer,
                summary: summaries.of(trainer.trainerId),
                loading: summaries.loading,
                onTap: () => onTrainerTap(trainer),
              );
            },
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          sliver: SliverToBoxAdapter(
            child: AddTrainerButton(onPressed: onAddTrainer),
          ),
        ),
        const SliverBottomBarInset(),
      ],
    );
  }
}
