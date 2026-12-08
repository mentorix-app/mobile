import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/calendar/domain/calendar_date.dart';
import 'package:mentorix_app/features/reminders/domain/entities/reminder_settings.dart';
import 'package:mentorix_app/features/reminders/presentation/widgets/glass_switch_tile.dart';
import 'package:mentorix_app/features/reminders/presentation/widgets/reminder_day_chip.dart';
import 'package:mentorix_app/features/reminders/presentation/widgets/reminder_time_picker.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Напоминание о тренировке: переключатель, дни недели и время (MOB-3.3).
class ReminderSection extends StatelessWidget {
  const ReminderSection({
    super.key,
    required this.reminder,
    required this.onEnabled,
    required this.onWeekday,
    required this.onTime,
  });

  final ReminderSettings reminder;
  final ValueChanged<bool> onEnabled;
  final ValueChanged<int> onWeekday;
  final void Function(int hour, int minute) onTime;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final textTheme = Theme.of(context).textTheme;
    // Известный понедельник — для названий дней на языке приложения.
    final monday = DateTime(2024, 1, 1);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassSwitchTile(
            title: l10n.remindersWorkoutSwitch,
            subtitle: l10n.remindersWorkoutNote,
            value: reminder.enabled,
            onChanged: onEnabled,
          ),
          if (reminder.enabled)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.remindersWorkoutDays,
                    style: textTheme.labelMedium?.copyWith(
                      color: tokens.mutedForeground,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      for (var i = 0; i < 7; i++) ...[
                        if (i > 0) const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          key: ValueKey(i),
                          child: ReminderDayChip(
                            label: DateFormat.E(l10n.localeName)
                                .format(CalendarDate.addDays(monday, i)),
                            semanticLabel: DateFormat.EEEE(l10n.localeName)
                                .format(CalendarDate.addDays(monday, i)),
                            selected: reminder.weekdays.contains(i + 1),
                            onTap: () => onWeekday(i + 1),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    l10n.remindersWorkoutTime,
                    style: textTheme.labelMedium?.copyWith(
                      color: tokens.mutedForeground,
                    ),
                  ),
                  ReminderTimePicker(
                    hour: reminder.hour,
                    minute: reminder.minute,
                    onChanged: onTime,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
