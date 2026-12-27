import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/calendar_month_cubit.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/calendar_month_state.dart';
import 'package:mentorix_app/features/calendar/presentation/widgets/calendar_legend.dart';
import 'package:mentorix_app/features/calendar/presentation/widgets/day_details.dart';
import 'package:mentorix_app/features/calendar/presentation/widgets/month_calendar_card.dart';

/// Сегмент «Тренировки» вкладки «Прогресс» (S-19, MOB-10.3) — сливер: календарь
/// месяца, легенда и под ним содержимое выбранного дня (то же, что S-32).
/// Нужен `CalendarMonthCubit` выше по дереву (`TodayRouteBuilders.calendar`).
class CalendarMonthView extends StatelessWidget {
  const CalendarMonthView({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CalendarMonthCubit>();

    return BlocBuilder<CalendarMonthCubit, CalendarMonthState>(
      builder: (context, state) {
        final selected = state.selectedDay;
        return SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(
              child: MonthCalendarCard(
                state: state,
                onPrevious: cubit.previous,
                onNext: cubit.next,
                onDay: cubit.select,
                onPickDate: cubit.openDay,
              ),
            ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: CalendarLegend(),
              ),
            ),
            if (selected != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: DayDetails(
                    key: ValueKey(selected),
                    date: selected,
                    status: state.status,
                    failure: state.failure,
                    completions: state.completionsOn(selected),
                    stickerStatus: state.status,
                    sticker: state.stickers[selected],
                    onRetry: cubit.refresh,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
