import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/calendar/domain/calendar_date.dart';
import 'package:mentorix_app/features/calendar/presentation/cubit/calendar_month_state.dart';
import 'package:mentorix_app/features/calendar/presentation/widgets/calendar_day_cell.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Месяц S-19: «‹ Ноябрь 2026 ›», дни недели с понедельника, клетки дней.
/// Подход — `HistoryCalendar` Addicted Gym: свайп листает месяц, дни
/// сменяются плавно; «вперёд» на текущем месяце остаётся на месте, только
/// бледнеет, чтобы заголовок не прыгал.
class MonthCalendarCard extends StatelessWidget {
  const MonthCalendarCard({
    super.key,
    required this.state,
    required this.onPrevious,
    required this.onNext,
    required this.onDay,
  });

  final CalendarMonthState state;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final ValueChanged<DateTime> onDay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final textTheme = Theme.of(context).textTheme;
    final locale = l10n.localeName;
    final month = state.month;
    final title = toBeginningOfSentenceCase(
      DateFormat.yMMMM(locale).format(month),
    );
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    final lead = month.weekday - DateTime.monday;
    final rows = ((lead + days) / 7).ceil();
    // Известный понедельник — для подписей дней недели на языке приложения.
    final monday = DateTime(2024, 1, 1);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.sm,
          AppSpacing.xs,
          AppSpacing.sm,
          AppSpacing.sm,
        ),
        child: Column(
          children: [
            Row(
              children: [
                GlassIconButton(
                  icon: Icon(Icons.chevron_left, color: tokens.foreground),
                  onPressed: onPrevious,
                  useOwnLayer: true,
                  quality: GlassQuality.premium,
                  semanticLabel: l10n.calendarPrevMonth,
                ),
                Expanded(
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: textTheme.titleMedium,
                  ),
                ),
                Opacity(
                  opacity: state.canGoNext ? 1 : 0.3,
                  child: IgnorePointer(
                    ignoring: !state.canGoNext,
                    child: GlassIconButton(
                      icon: Icon(Icons.chevron_right, color: tokens.foreground),
                      onPressed: onNext,
                      useOwnLayer: true,
                      quality: GlassQuality.premium,
                      semanticLabel: l10n.calendarNextMonth,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            ExcludeSemantics(
              child: Row(
                children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: Text(
                        DateFormat.E(locale)
                            .format(CalendarDate.addDays(monday, i))
                            .toLowerCase(),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                        style: textTheme.labelSmall?.copyWith(
                          color: tokens.mutedForeground,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            GestureDetector(
              behavior: HitTestBehavior.translucent,
              onHorizontalDragEnd: (details) {
                final velocity = details.primaryVelocity ?? 0;
                if (velocity < -300 && state.canGoNext) onNext();
                if (velocity > 300) onPrevious();
              },
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: Column(
                  key: ValueKey(month),
                  children: [
                    for (var r = 0; r < rows; r++)
                      Row(
                        children: [
                          for (var c = 0; c < 7; c++)
                            Expanded(
                              child: switch (r * 7 + c - lead + 1) {
                                final day when day < 1 || day > days =>
                                  const SizedBox(
                                    height: CalendarDayCell.height,
                                  ),
                                final day => CalendarDayCell(
                                  key: ValueKey(
                                    DateTime(month.year, month.month, day),
                                  ),
                                  date: DateTime(month.year, month.month, day),
                                  completions: state.completionsOn(
                                    DateTime(month.year, month.month, day),
                                  ),
                                  sticker: state.stickers[
                                      DateTime(month.year, month.month, day)],
                                  isToday:
                                      DateTime(month.year, month.month, day) ==
                                      state.today,
                                  isSelected:
                                      DateTime(month.year, month.month, day) ==
                                      state.selectedDay,
                                  onTap: () => onDay(
                                    DateTime(month.year, month.month, day),
                                  ),
                                ),
                              },
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
