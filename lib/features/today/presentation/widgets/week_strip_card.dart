import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/skeleton_box.dart';
import 'package:mentorix_app/features/calendar/domain/calendar_date.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/load_status.dart';
import 'package:mentorix_app/features/calendar/presentation/widgets/day_sheet.dart';
import 'package:mentorix_app/features/today/presentation/cubit/week_strip_cubit.dart';
import 'package:mentorix_app/features/today/presentation/cubit/week_strip_state.dart';
import 'package:mentorix_app/features/today/presentation/widgets/week_day_cell.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Полоса недели S-08 (MOB-10.1): Пн–Вс, сегодня выделено, точки и стикеры,
/// чип «N тренировок на неделе». Свайп вправо — прошлые недели (страница 0 —
/// текущая, `reverse`). Тап по дню — лист S-32.
class WeekStripCard extends StatefulWidget {
  const WeekStripCard({super.key});

  static const _pageHeight = 74.0;

  @override
  State<WeekStripCard> createState() => _WeekStripCardState();
}

class _WeekStripCardState extends State<WeekStripCard> {
  final _pages = PageController();

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final textTheme = Theme.of(context).textTheme;
    final cubit = context.read<WeekStripCubit>();

    return BlocBuilder<WeekStripCubit, WeekStripState>(
      builder: (context, state) {
        final end = CalendarDate.addDays(state.weekStart, 6);
        final sameMonth = end.month == state.weekStart.month;
        final range = l10n.todayWeekRange(
          DateFormat(sameMonth ? 'd' : 'd MMM', l10n.localeName)
              .format(state.weekStart),
          DateFormat('d MMMM', l10n.localeName).format(end),
        );

        return Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  // Wrap: на узком экране и крупном шрифте чип уходит под
                  // диапазон дат, а не за край.
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      Text(range, style: textTheme.titleSmall),
                      if (state.status == LoadStatus.loading &&
                          state.weekCompletions == 0)
                        const SkeletonBox(width: AppDimens.skeletonWidthSm, height: AppDimens.skeletonTitle)
                      else if (state.status == LoadStatus.failure)
                        Text(
                          l10n.todayWeekError,
                          style: textTheme.labelSmall?.copyWith(
                            color: tokens.mutedForeground,
                          ),
                        )
                      else
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: context.themeExt.brand.success.withValues(alpha: AppOpacity.soft),
                            borderRadius: BorderRadius.circular(AppRadii.component),
                          ),
                          child: Text(
                            l10n.todayWeekWorkouts(state.weekCompletions),
                            style: textTheme.labelSmall?.copyWith(
                              color: context.themeExt.brand.successText,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: WeekStripCard._pageHeight,
                  child: PageView.builder(
                    controller: _pages,
                    reverse: true,
                    itemCount: WeekStripCubit.maxWeeksBack + 1,
                    onPageChanged: cubit.showWeek,
                    itemBuilder: (context, page) {
                      final start = CalendarDate.addDays(
                        state.currentWeekStart,
                        -7 * page,
                      );
                      // Отступ внутри страницы, а не вокруг: `PageView` режет
                      // содержимое по краю, и стикер воскресенья обрезался.
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                        ),
                        child: Row(
                          children: [
                            for (var i = 0; i < 7; i++)
                              Expanded(
                                child: WeekDayCell(
                                  key: ValueKey(CalendarDate.addDays(start, i)),
                                  date: CalendarDate.addDays(start, i),
                                  completions:
                                      state.completionsByDay[CalendarDate.addDays(
                                        start,
                                        i,
                                      )] ??
                                      const [],
                                  sticker: state
                                      .stickers[CalendarDate.addDays(start, i)],
                                  isToday:
                                      CalendarDate.addDays(start, i) == state.today,
                                  onTap: () => showDaySheet(
                                    context,
                                    date: CalendarDate.addDays(start, i),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '${l10n.todayWeekLegendWorkout} · ${l10n.todayWeekLegendSticker} · ${l10n.todayWeekLegendTap}',
                  textAlign: TextAlign.center,
                  style: textTheme.labelSmall?.copyWith(
                    color: tokens.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
