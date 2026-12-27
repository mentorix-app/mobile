import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/widgets/app_date_picker.dart';
import 'package:mentorix_app/core/theme/app_motion.dart';
import 'package:mentorix_app/core/theme/app_opacity.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_round_icon_button.dart';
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
    required this.onPickDate,
  });

  final CalendarMonthState state;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final ValueChanged<DateTime> onDay;

  /// Дата из родного выбора даты (тап по названию месяца).
  final ValueChanged<DateTime> onPickDate;

  /// На сколько лет назад можно уйти выбором даты.
  static const _pickerYears = 5;

  Future<void> _pickDate(BuildContext context) async {
    final today = state.today;
    final last = DateTime(state.month.year, state.month.month + 1, 0);
    final picked = await AppDatePicker.show(
      context,
      title: AppLocalizations.of(context).calendarPickDate,
      initialDate: state.selectedDay ?? (last.isAfter(today) ? today : last),
      firstDate: DateTime(today.year - _pickerYears),
      lastDate: today,
    );
    if (picked != null) onPickDate(picked);
  }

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
                AppRoundIconButton(
                  icon: Icons.chevron_left,
                  color: tokens.foreground,
                  onPressed: onPrevious,
                  semanticLabel: l10n.calendarPrevMonth,
                ),
                Expanded(
                  child: Semantics(
                    button: true,
                    hint: l10n.calendarPickDate,
                    child: InkWell(
                      onTap: () => _pickDate(context),
                      borderRadius: BorderRadius.circular(AppRadii.component),
                      child: SizedBox(
                        height: AppDimens.buttonHeightCompact,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleMedium,
                              ),
                            ),
                            Icon(
                              Icons.arrow_drop_down,
                              color: tokens.mutedForeground,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Opacity(
                  opacity: state.canGoNext ? 1 : AppOpacity.disabled,
                  child: IgnorePointer(
                    ignoring: !state.canGoNext,
                    child: AppRoundIconButton(
                      icon: Icons.chevron_right,
                      color: tokens.foreground,
                      onPressed: onNext,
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
                duration: AppMotion.of(context, AppMotion.short),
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
