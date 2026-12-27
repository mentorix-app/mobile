import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/widgets/empty_state.dart';
import 'package:mentorix_app/core/widgets/skeleton_box.dart';
import 'package:mentorix_app/features/calendar/presentation/calendar_navigation.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/load_status.dart';
import 'package:mentorix_app/features/today/domain/entities/next_workout.dart';
import 'package:mentorix_app/features/today/domain/failures/today_failure.dart';
import 'package:mentorix_app/features/today/presentation/cubit/next_workout_cubit.dart';
import 'package:mentorix_app/features/today/presentation/cubit/today_block_state.dart';
import 'package:mentorix_app/features/today/presentation/today_failure_message.dart';
import 'package:mentorix_app/features/today/presentation/widgets/next_workout_card.dart';
import 'package:mentorix_app/features/today/presentation/widgets/next_workout_carousel.dart';
import 'package:mentorix_app/features/today/presentation/widgets/today_block_error.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// «Следующая тренировка»: карусель карточек по тренерам; нет тренера — ввод
/// кода; свой скелетон и своя ошибка (MOB-7.2).
class NextWorkoutSection extends StatelessWidget {
  const NextWorkoutSection({super.key});

  /// Высота карусели, когда тренеров несколько.
  static const _height = 220.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<NextWorkoutCubit, TodayBlockState<List<NextWorkout>>>(
      builder: (context, state) {
        final items = state.data;
        if (items == null) {
          return switch (state.status) {
            LoadStatus.failure => TodayBlockError(
              message: (state.failure is TodayFailure)
                  ? (state.failure! as TodayFailure).message(l10n)
                  : l10n.todayNextWorkoutError,
              onRetry: context.read<NextWorkoutCubit>().load,
            ),
            _ => const SkeletonBox(
              height: AppDimens.skeletonNextWorkout,
              radius: AppRadii.component,
            ),
          };
        }
        if (items.isEmpty) {
          return Card(
            child: EmptyState(
              icon: Icons.person_add_alt_1_outlined,
              title: l10n.todayNextWorkoutNoTrainer,
              body: l10n.todayNextWorkoutNoTrainerBody,
              actionLabel: l10n.todayNextWorkoutEnterCode,
              onAction: () => CalendarNavigation.openInvite(context),
            ),
          );
        }
        if (items.length == 1) return NextWorkoutCard(item: items.first);
        // Карусели нужна высота: базовая, растущая с размером шрифта.
        return SizedBox(
          height: MediaQuery.textScalerOf(context).scale(_height) + AppSpacing.xl + AppSpacing.lg,
          child: NextWorkoutCarousel(items: items),
        );
      },
    );
  }
}
