import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:mentorix_app/core/theme/app_motion.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/widgets/app_sheet.dart';
import 'package:mentorix_app/core/widgets/app_sheet_frame.dart';
import 'package:mentorix_app/core/widgets/app_sheet_header.dart';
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
/// [completionId] (push «Тренер ответил»: `PushNavigator`).
/// Матовый лист `AppSheet` поверх оболочки.
Future<void> showDaySheet(
  BuildContext context, {
  DateTime? date,
  String? completionId,
}) {
  assert(date != null || completionId != null);
  return AppSheet.show<void>(
    context,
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

    return BlocBuilder<DaySheetCubit, DaySheetState>(
      builder: (context, state) {
        final date = state.date;
        final failure = state.failure;

        // Скелетон → содержимое: высота листа меняется плавно, без скачка.
        return AnimatedSize(
          duration: AppMotion.of(context, AppMotion.short),
          curve: AppMotion.settle,
          alignment: Alignment.topCenter,
          child: AppSheetFrame(
            header: date == null
                ? null
                : AppSheetHeader(
                    title: toBeginningOfSentenceCase(
                      DateFormat('EEEE, d MMMM', l10n.localeName).format(date),
                    ),
                  ),
            child: date == null
                ? (state.status == LoadStatus.failure && failure != null
                      ? TodayBlockError(message: failure.message(l10n))
                      : const SkeletonBox(height: AppDimens.skeletonHero))
                : DayDetails(
                    date: date,
                    status: state.status,
                    failure: failure,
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
          ),
        );
      },
    );
  }
}
