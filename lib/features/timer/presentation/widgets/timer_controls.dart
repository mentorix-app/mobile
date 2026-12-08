import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/features/timer/presentation/cubit/timer_cubit.dart';
import 'package:mentorix_app/features/timer/presentation/cubit/timer_state.dart';
import 'package:mentorix_app/features/timer/presentation/widgets/timer_circle_button.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Пауза / продолжить и «Финиш» запущенного таймера.
class TimerControls extends StatelessWidget {
  const TimerControls({super.key, required this.status, required this.showFinish});

  final TimerStatus status;

  /// «Финиш» — у всех режимов, кроме таймера отдыха (там «Пропустить» не нужен:
  /// отдых просто закрывают).
  final bool showFinish;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<TimerCubit>();
    final paused = status == TimerStatus.paused;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: TimerCircleButton(
            caption: paused ? l10n.timerResume : l10n.timerPause,
            onPressed: () {
              HapticFeedback.lightImpact();
              paused ? cubit.resume() : cubit.pause();
            },
            child: Icon(paused ? Icons.play_arrow_rounded : Icons.pause_rounded),
          ),
        ),
        if (showFinish) ...[
          const SizedBox(width: AppSpacing.xl * 2),
          Flexible(
            child: TimerCircleButton(
              emphasized: true,
              caption: l10n.timerFinishHint,
              semanticLabel: l10n.timerFinish,
              onPressed: cubit.finish,
              child: Text(l10n.timerFinish),
            ),
          ),
        ],
      ],
    );
  }
}
