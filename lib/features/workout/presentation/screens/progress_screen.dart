import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/widgets/large_title_frame.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/core/widgets/app_snack_bar.dart';
import 'package:mentorix_app/core/widgets/error_state.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/trainers_cubit.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/trainers_state.dart';
import 'package:mentorix_app/features/workout/presentation/screens/stats_screen.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/no_trainer_view.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/stats_scope.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/trainers_list.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/trainers_skeleton.dart';
import 'package:mentorix_app/features/workout/presentation/workout_failure_message.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Корень вкладки «Прогресс». Один тренер — сразу его статистика; несколько —
/// выбор тренера (нажатие открывает статистику поверх списка, с «назад»); ни
/// одного — то же пояснение и приглашение, что на вкладке «Тренировки». Список
/// тренеров общий с вкладкой «Тренировки» (`TrainersCubit` оболочки).
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<TrainersCubit>();

    return BlocConsumer<TrainersCubit, TrainersState>(
      listener: (context, state) => switch (state) {
        TrainersLoaded(refreshFailure: final failure?) =>
          AppSnackBar.showError(context, failure.message(l10n)),
        _ => null,
      },
      builder: (context, state) => switch (state) {
        TrainersLoaded(trainers: final trainers) when trainers.length == 1 =>
          StatsScope(
            trainerId: trainers.single.trainerId,
            child: StatsScreen(trainerId: trainers.single.trainerId),
          ),
        _ => Scaffold(
          body: SafeArea(
            top: false,
            bottom: false,
            child: switch (state) {
              TrainersLoading() => LargeTitleFrame(
                title: l10n.navProgress,
                child: const TrainersSkeleton(),
              ),
              TrainersFailed(:final failure) => LargeTitleFrame(
                title: l10n.navProgress,
                child: ErrorState(
                  message: failure.message(l10n),
                  onRetry: cubit.load,
                ),
              ),
              TrainersLoaded(trainers: final trainers) when trainers.isEmpty =>
                NoTrainerView(
                  title: l10n.navProgress,
                  onRefresh: cubit.refresh,
                  onEnterInvite: () => context.push(RouteNames.invite),
                ),
              TrainersLoaded(trainers: final trainers) => TrainersList(
                title: l10n.navProgress,
                trainers: trainers,
                onRefresh: cubit.refresh,
                onTrainerTap: (trainer) => context.push(
                  RouteNames.progressStatsPath(trainer.trainerId),
                ),
              ),
            },
          ),
        ),
      },
    );
  }
}
