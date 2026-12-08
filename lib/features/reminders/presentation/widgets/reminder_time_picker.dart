import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_dimens.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/core/widgets/app_segmented_control.dart';
import 'package:mentorix_app/features/reminders/presentation/widgets/time_spinner_column.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Время напоминания на месте, без модального часового циферблата (подход
/// `ReminderTimePicker` Addicted Gym): минуты шагом 5, перекат минут двигает
/// час; русский — 24 часа, английский — 12 с AM/PM.
class ReminderTimePicker extends StatelessWidget {
  const ReminderTimePicker({
    super.key,
    required this.hour,
    required this.minute,
    required this.onChanged,
  });

  final int hour;
  final int minute;
  final void Function(int hour, int minute) onChanged;

  static const minuteStep = 5;

  static (int, int) shiftMinutes(int hour, int minute, int steps) {
    final total = hour * 60 + minute + steps * minuteStep;
    final normalized = (total % (24 * 60) + 24 * 60) % (24 * 60);
    return (normalized ~/ 60, normalized % 60);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.themeExt;
    final uses12Hour = l10n.localeName != 'ru';
    final shownHour = uses12Hour ? (hour % 12 == 0 ? 12 : hour % 12) : hour;
    final isAm = hour < 12;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        TimeSpinnerColumn(
          value: shownHour,
          semanticsLabel: l10n.remindersTimeHours,
          onIncrement: () => onChanged((hour + 1) % 24, minute),
          onDecrement: () => onChanged((hour + 23) % 24, minute),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Text(
            ':',
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
              color: tokens.mutedForeground,
            ),
          ),
        ),
        TimeSpinnerColumn(
          value: minute,
          semanticsLabel: l10n.remindersTimeMinutes,
          onIncrement: () {
            final (h, m) = shiftMinutes(hour, minute, 1);
            onChanged(h, m);
          },
          onDecrement: () {
            final (h, m) = shiftMinutes(hour, minute, -1);
            onChanged(h, m);
          },
        ),
        if (uses12Hour) ...[
          const SizedBox(width: AppSpacing.lg),
          SizedBox(
            width: AppDimens.timeColumnWidth,
            child: AppSegmentedControl<bool>(
              options: [
                (l10n.remindersTimeAm, true),
                (l10n.remindersTimePm, false),
              ],
              selected: isAm,
              onSelected: (wantAm) {
                if (wantAm == isAm) return;
                onChanged(wantAm ? hour - 12 : hour + 12, minute);
              },
            ),
          ),
        ],
      ],
    );
  }
}
