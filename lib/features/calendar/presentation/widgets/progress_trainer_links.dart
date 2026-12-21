import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/widgets/skeleton_box.dart';
import 'package:mentorix_app/core/widgets/app_menu_group.dart';
import 'package:mentorix_app/core/widgets/app_menu_item.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/trainers_cubit.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/trainers_state.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Верх S-19: переход к статистике каждого тренера (S-20). Список тренеров —
/// общий `TrainersCubit` оболочки; пока он не загружен или пуст, блока нет.
class ProgressTrainerLinks extends StatelessWidget {
  const ProgressTrainerLinks({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<TrainersCubit, TrainersState>(
      builder: (context, state) => switch (state) {
        TrainersLoaded(:final trainers) when trainers.isNotEmpty =>
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            sliver: SliverToBoxAdapter(
              child: AppMenuGroup(
                children: [
                  for (final trainer in trainers)
                    AppMenuItem(
                      key: ValueKey(trainer.trainerId),
                      label: trainer.trainerDisplayName,
                      subtitle: l10n.statsTitle,
                      icon: Icons.insights_rounded,
                      onTap: () => context.push(
                        RouteNames.progressStatsPath(trainer.trainerId),
                      ),
                    ),
                ],
              ),
            ),
          ),
        // Пока тренеры грузятся — место под одну строку, иначе календарь
        // «прыгает» вниз, когда список появляется над ним.
        TrainersLoading() => const SliverPadding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          sliver: SliverToBoxAdapter(
            child: SkeletonBox(
              height: AppDimens.menuRowHeight,
              radius: AppRadii.component,
            ),
          ),
        ),
        _ => const SliverToBoxAdapter(child: SizedBox.shrink()),
      },
    );
  }
}
