import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mentorix_app/features/workout/presentation/cubit/program_cubit.dart';
import 'package:mentorix_app/core/router/route_names.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/widgets/adaptive_refresh_scroll_view.dart';
import 'package:mentorix_app/core/widgets/large_title_sliver_app_bar.dart';
import 'package:mentorix_app/core/widgets/sliver_bottom_bar_inset.dart';
import 'package:mentorix_app/features/workout/domain/entities/program_day.dart';
import 'package:mentorix_app/features/workout/domain/usecases/find_next_workout_day.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/day_app_bar.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/next_workout_card.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/rest_day_banner.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/trainer_note_sticker.dart';

/// День отдыха (R-11.6): заголовок «День N · отдых», плашка «отмечать не нужно»,
/// заметки тренера стикерами (если есть) и «Следующая тренировка» по порядку
/// программы. Кнопки «Отметить выполненной» нет.
class RestDayView extends StatelessWidget {
  const RestDayView({
    super.key,
    required this.title,
    required this.trainerId,
    required this.day,
    required this.trainerName,
    required this.onRefresh,
    this.next,
  });

  final String title;
  final String trainerId;
  final ProgramDay day;
  final String trainerName;
  final NextWorkoutDay? next;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final next = this.next;
    final notes = day.notes;

    return AdaptiveRefreshScrollView(
      onRefresh: onRefresh,
      edgeOffset: LargeTitleSliverAppBar.collapsedExtent(context),
      headerSlivers: [DayAppBar(title: title, trainerId: trainerId)],
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.xl,
          ),
          sliver: SliverList.list(
            children: [
              const RestDayBanner(),
              for (final note in notes) ...[
                const SizedBox(height: AppSpacing.lg),
                TrainerNoteSticker(
                  key: ValueKey(note.id),
                  text: note.instruction,
                  trainerName: trainerName,
                ),
              ],
              if (next != null) ...[
                const SizedBox(height: AppSpacing.lg),
                NextWorkoutCard(
                  next: next,
                  onOpen: next.day.dayKey.isEmpty
                      ? null
                      : () => context.push(
                          RouteNames.workoutDayPath(trainerId, next.day.dayKey),
                          extra: context.read<ProgramCubit>(),
                        ),
                ),
              ],
            ],
          ),
        ),
        const SliverBottomBarInset(),
      ],
    );
  }
}
