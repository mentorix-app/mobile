import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/core/widgets/app_snack_bar.dart';
import 'package:mentorix_app/core/widgets/error_state.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_cubit.dart';
import 'package:mentorix_app/features/auth/presentation/cubit/session_state.dart';
import 'package:mentorix_app/features/trainers/presentation/cubit/trainer_summaries_cubit.dart';
import 'package:mentorix_app/features/trainers/presentation/cubit/trainer_summaries_state.dart';
import 'package:mentorix_app/features/trainers/presentation/widgets/trainers_overview_list.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/trainers_cubit.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/trainers_state.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/no_trainer_view.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/trainers_skeleton.dart';
import 'package:mentorix_app/features/workout/presentation/workout_failure_message.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// S-09, корень вкладки «Тренировки» (`/trainers`): карточки тренеров с
/// программой, прогрессом и «Далее». Список и его ошибки — `TrainersCubit`
/// (общий с «Прогрессом», его даёт оболочка); сводки программ —
/// `TrainerSummariesCubit` (кубит маршрута), они догружаются после списка.
class TrainersScreen extends StatelessWidget {
  const TrainersScreen({super.key});

  void _loadSummaries(BuildContext context, TrainersState state) =>
      switch (state) {
        TrainersLoaded(:final trainers) =>
          context.read<TrainerSummariesCubit>().load([
            for (final trainer in trainers) trainer.trainerId,
          ]),
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<TrainersCubit>();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navWorkouts)),
      body: SafeArea(
        // Нижний отступ — `SliverBottomBarInset` в конце списка.
        bottom: false,
        child: MultiBlocListener(
          listeners: [
            // Привязка Telegram из профиля может слить аккаунты: тренеры другие.
            BlocListener<SessionCubit, SessionState>(
              listenWhen: (previous, current) =>
                  previous is SessionAuthenticated &&
                  current is SessionAuthenticated &&
                  (previous.profile.userId != current.profile.userId ||
                      previous.trainers != current.trainers),
              listener: (context, _) => cubit.refresh(),
            ),
            BlocListener<TrainersCubit, TrainersState>(
              listenWhen: (previous, current) =>
                  current is TrainersLoaded && current.refreshFailure == null,
              listener: _loadSummaries,
            ),
          ],
          child: BlocConsumer<TrainersCubit, TrainersState>(
            listener: (context, state) => switch (state) {
              TrainersLoaded(refreshFailure: final failure?) =>
                AppSnackBar.showError(context, failure.message(l10n)),
              _ => null,
            },
            builder: (context, state) => switch (state) {
              TrainersLoading() => const TrainersSkeleton(),
              TrainersFailed(:final failure) => ErrorState(
                message: failure.message(l10n),
                onRetry: cubit.load,
              ),
              TrainersLoaded(trainers: final trainers) when trainers.isEmpty =>
                NoTrainerView(
                  onRefresh: cubit.refresh,
                  onEnterInvite: () => context.push(RouteNames.invite),
                ),
              TrainersLoaded(trainers: final trainers) =>
                BlocBuilder<TrainerSummariesCubit, TrainerSummariesState>(
                  builder: (context, summaries) => TrainersOverviewList(
                    trainers: trainers,
                    summaries: summaries,
                    onRefresh: cubit.refresh,
                    onTrainerTap: (trainer) => context.push(
                      RouteNames.trainerProgramPath(trainer.trainerId),
                    ),
                    onAddTrainer: () => context.push(RouteNames.invite),
                  ),
                ),
            },
          ),
        ),
      ),
    );
  }
}
