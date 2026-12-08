import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/timer/domain/timer_config.dart';
import 'package:mentorix_app/features/timer/presentation/cubit/timer_cubit.dart';
import 'package:mentorix_app/features/timer/presentation/timer_format.dart';
import 'package:mentorix_app/features/timer/presentation/widgets/timer_segmented_control.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Длина таймера отдыха: 60, 90, 120, 180 с или своя — «−/+» по 15 с
/// на Liquid Glass (подход `StepperControl` и сегментов Addicted Gym: без
/// ввода с клавиатуры).
class TimerRestSelector extends StatelessWidget {
  const TimerRestSelector({super.key, required this.restSec});

  final int restSec;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ext = context.themeExt;
    final textTheme = Theme.of(context).textTheme;
    final cubit = context.read<TimerCubit>();
    final isPreset = TimerConfig.restPresets.contains(restSec);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.timerRestLabel,
          style: textTheme.bodySmall?.copyWith(color: ext.mutedForeground),
        ),
        const SizedBox(height: AppSpacing.sm),
        TimerSegmentedControl<int?>(
          options: [
            for (final seconds in TimerConfig.restPresets)
              (formatTimerSec(seconds), seconds),
            (l10n.timerRestCustom, null),
          ],
          selected: isPreset ? restSec : null,
          onSelected: (seconds) => seconds == null
              ? cubit.adjustRest(TimerConfig.restStepSec)
              : cubit.selectRest(seconds),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            GlassIconButton(
              semanticLabel: l10n.timerRestLess,
              useOwnLayer: true,
              quality: GlassQuality.premium,
              onPressed: restSec > TimerConfig.restMinSec
                  ? () => cubit.adjustRest(-TimerConfig.restStepSec)
                  : null,
              icon: Icon(Icons.remove, color: ext.foreground),
            ),
            Expanded(
              child: Text(
                formatTimerSec(restSec),
                textAlign: TextAlign.center,
                style: textTheme.headlineMedium?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            GlassIconButton(
              semanticLabel: l10n.timerRestMore,
              useOwnLayer: true,
              quality: GlassQuality.premium,
              onPressed: restSec < TimerConfig.restMaxSec
                  ? () => cubit.adjustRest(TimerConfig.restStepSec)
                  : null,
              icon: Icon(Icons.add, color: ext.foreground),
            ),
          ],
        ),
      ],
    );
  }
}
