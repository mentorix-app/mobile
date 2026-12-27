import 'package:flutter/material.dart';
import 'package:mentorix_app/core/widgets/large_title_sliver_app_bar.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/widgets/adaptive_refresh_scroll_view.dart';
import 'package:mentorix_app/core/widgets/sliver_bottom_bar_inset.dart';
import 'package:mentorix_app/features/auth/domain/entities/linked_trainer.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/trainer_card.dart';

/// Список тренеров с pull-to-refresh. Карточки с ключом по `trainer_id`: порядок
/// и состав меняются при обновлении.
class TrainersList extends StatelessWidget {
  const TrainersList({
    super.key,
    required this.title,
    required this.trainers,
    required this.onRefresh,
    this.onTrainerTap,
  });

  final List<LinkedTrainer> trainers;
  final Future<void> Function() onRefresh;

  /// Крупный заголовок вкладки.
  final String title;
  final ValueChanged<LinkedTrainer>? onTrainerTap;

  @override
  Widget build(BuildContext context) {
    return AdaptiveRefreshScrollView(
      onRefresh: onRefresh,
      edgeOffset: LargeTitleSliverAppBar.collapsedExtent(context),
      headerSlivers: [LargeTitleSliverAppBar(title: title)],
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          sliver: SliverList.separated(
            itemCount: trainers.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final trainer = trainers[index];

              return TrainerCard(
                key: ValueKey(trainer.trainerId),
                trainer: trainer,
                onTap: onTrainerTap == null
                    ? null
                    : () => onTrainerTap!(trainer),
              );
            },
          ),
        ),
        const SliverBottomBarInset(),
      ],
    );
  }
}
