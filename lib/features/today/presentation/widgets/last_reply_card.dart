import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/skeleton_box.dart';
import 'package:mentorix_app/features/calendar/domain/entities/day_completion.dart';
import 'package:mentorix_app/features/calendar/domain/failures/completions_failure.dart';
import 'package:mentorix_app/features/calendar/presentation/completions_failure_message.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/load_status.dart';
import 'package:mentorix_app/features/calendar/presentation/widgets/day_sheet.dart';
import 'package:mentorix_app/features/today/presentation/cubit/last_reply_cubit.dart';
import 'package:mentorix_app/features/today/presentation/cubit/today_block_state.dart';
import 'package:mentorix_app/features/today/presentation/widgets/today_block_error.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// «Последний ответ тренера» (F7): свежая отметка с ответом за 30 дней. Тап —
/// лист этого дня. Ответов нет — блок скрыт.
class LastReplyCard extends StatelessWidget {
  const LastReplyCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final textTheme = Theme.of(context).textTheme;

    return BlocBuilder<LastReplyCubit, TodayBlockState<DayCompletion?>>(
      builder: (context, state) {
        final completion = state.data;
        final reply = completion?.trainerComment;
        if (completion == null || reply == null) {
          return switch (state.status) {
            LoadStatus.loading => const Padding(
              padding: EdgeInsets.only(top: AppSpacing.md),
              child: SkeletonBox(height: AppDimens.skeletonCardLg, radius: AppRadii.component),
            ),
            LoadStatus.failure => Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: TodayBlockError(
                message: state.failure is CompletionsFailure
                    ? (state.failure! as CompletionsFailure).message(l10n)
                    : l10n.todayLastReplyError,
                onRetry: context.read<LastReplyCubit>().load,
              ),
            ),
            LoadStatus.loaded => const SizedBox.shrink(),
          };
        }
        return Padding(
          padding: const EdgeInsets.only(top: AppSpacing.md),
          child: Card(
            clipBehavior: Clip.antiAlias,
            child: Semantics(
              button: true,
              child: InkWell(
                onTap: () => showDaySheet(
                  context,
                  date: completion.completedAt.toLocal(),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.todayLastReplyTitle, style: textTheme.titleSmall),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        completion.trainerDisplayName,
                        style: textTheme.labelMedium?.copyWith(
                          color: context.themeExt.brand.skyText,
                        ),
                      ),
                      Text(
                        reply.text,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.calendarCompletionWeekDay(
                          completion.weekNumber,
                          completion.dayNumber,
                        ),
                        style: textTheme.bodySmall?.copyWith(
                          color: tokens.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
