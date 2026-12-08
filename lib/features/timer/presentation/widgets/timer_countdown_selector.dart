import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/timer/domain/timer_config.dart';
import 'package:mentorix_app/features/timer/presentation/cubit/timer_cubit.dart';
import 'package:mentorix_app/features/timer/presentation/widgets/timer_segmented_control.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Отсчёт перед стартом: 0, 5 или 10 с. Выбор запоминается.
class TimerCountdownSelector extends StatelessWidget {
  const TimerCountdownSelector({super.key, required this.value});

  final int value;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.timerCountdownLabel,
          style: textTheme.bodySmall?.copyWith(color: context.themeExt.mutedForeground),
        ),
        const SizedBox(height: AppSpacing.sm),
        TimerSegmentedControl<int>(
          options: [
            for (final seconds in TimerConfig.countdownOptions)
              (l10n.timerSeconds(seconds), seconds),
          ],
          selected: value,
          onSelected: context.read<TimerCubit>().selectCountdown,
        ),
      ],
    );
  }
}
