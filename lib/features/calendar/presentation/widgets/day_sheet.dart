import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/widgets/skeleton_box.dart';
import 'package:mentorix_app/features/calendar/presentation/calendar_navigation.dart';
import 'package:mentorix_app/features/calendar/presentation/completions_failure_message.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/day_sheet_cubit.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/day_sheet_state.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/load_status.dart';
import 'package:mentorix_app/features/calendar/presentation/widgets/day_details.dart';
import 'package:mentorix_app/features/today/presentation/widgets/today_block_error.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Лист дня S-32 на дату [date] (полоса недели, календарь) или на отметку
/// [completionId] (push «Тренер ответил», маршрут `/completions/:completionId`).
/// Поверх оболочки (корневой навигатор), Liquid Glass.
Future<void> showDaySheet(
  BuildContext context, {
  DateTime? date,
  String? completionId,
}) {
  assert(date != null || completionId != null);
  return GlassSheet.show<void>(
    context: context,
    useRootNavigator: true,
    builder: (context) => BlocProvider(
      create: (_) {
        final cubit = GetIt.I<DaySheetCubit>();
        if (completionId != null) {
          cubit.openCompletion(completionId);
        } else {
          cubit.openDay(date!);
        }
        return cubit;
      },
      child: const DaySheetBody(),
    ),
  );
}

class DaySheetBody extends StatelessWidget {
  const DaySheetBody({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.8;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: BlocBuilder<DaySheetCubit, DaySheetState>(
        builder: (context, state) {
          final date = state.date;
          // Скелетон → содержимое: высота листа меняется плавно, без скачка.
          return AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: CustomScrollView(
            shrinkWrap: true,
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.xl,
                ),
                sliver: SliverToBoxAdapter(
                  child: date == null
                      ? (state.status == LoadStatus.failure &&
                                state.failure != null
                            ? TodayBlockError(
                                message: state.failure!.message(l10n),
                              )
                            : const SkeletonBox(height: AppDimens.skeletonHero))
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              toBeginningOfSentenceCase(
                                DateFormat(
                                  'EEEE, d MMMM',
                                  l10n.localeName,
                                ).format(date),
                              ),
                              style: textTheme.titleLarge,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            DayDetails(
                              date: date,
                              status: state.status,
                              failure: state.failure,
                              completions: state.completions,
                              stickerStatus: state.stickerStatus,
                              sticker: state.sticker,
                              onRetry: context.read<DaySheetCubit>().refresh,
                              closeSheetAfterSticker: true,
                              onOpenDay: (completion) {
                                Navigator.of(context).pop();
                                CalendarNavigation.openDay(context, completion);
                              },
                            ),
                          ],
                        ),
                ),
              ),
            ],
            ),
          );
        },
      ),
    );
  }
}
