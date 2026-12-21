import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/widgets/skeleton_box.dart';
import 'package:mentorix_app/features/calendar/domain/entities/day_completion.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/completion_details_cubit.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/load_status.dart';
import 'package:mentorix_app/features/today/presentation/cubit/today_block_state.dart';
import 'package:mentorix_app/features/workout/domain/entities/completion_record.dart';
import 'package:mentorix_app/features/workout/domain/entities/trainer_comment.dart';
import 'package:mentorix_app/features/workout/presentation/widgets/day_completion_details.dart';

/// Результат и ответ тренера внутри «Выполнено» (S-11): грузит отметку по
/// [completionId]. Ошибка загрузки карточку не ломает — остаётся одна дата.
class CompletionDetailsLoader extends StatelessWidget {
  const CompletionDetailsLoader({super.key, required this.completionId});

  final String completionId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        GetIt.I<CompletionDetailsCubit>(param1: completionId)..load(),
    child: BlocBuilder<CompletionDetailsCubit, TodayBlockState<DayCompletion>>(
      builder: (context, state) {
        final completion = state.data;
        if (completion != null) {
          return DayCompletionDetails(record: _record(completion));
        }
        if (state.status == LoadStatus.loading) {
          return const SkeletonBox(
            height: AppDimens.skeletonCardSm,
            radius: AppRadii.component,
          );
        }
        return const SizedBox.shrink();
      },
    ),
  );

  static CompletionRecord _record(DayCompletion completion) {
    final reply = completion.trainerComment;

    return CompletionRecord(
      id: completion.completionId,
      completedAt: completion.completedAt,
      resultText: completion.resultText,
      comments: [
        if (reply != null)
          TrainerComment(
            id: completion.completionId,
            text: reply.text,
            createdAt: reply.createdAt,
          ),
      ],
    );
  }
}
