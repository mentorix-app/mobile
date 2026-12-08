import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/features/timer/domain/timer_config.dart';
import 'package:mentorix_app/features/timer/domain/timer_mode.dart';
import 'package:mentorix_app/features/timer/presentation/cubit/timer_cubit.dart';
import 'package:mentorix_app/features/timer/presentation/cubit/timer_state.dart';
import 'package:mentorix_app/features/timer/presentation/widgets/timer_countdown_selector.dart';
import 'package:mentorix_app/features/timer/presentation/widgets/timer_glass_button.dart';
import 'package:mentorix_app/features/timer/presentation/widgets/timer_rest_selector.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// До старта: длина отдыха (таймер отдыха) или отсчёт перед стартом, и «Старт».
class TimerSetupPanel extends StatelessWidget {
  const TimerSetupPanel({super.key, required this.state});

  final TimerState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isRest = state.config.mode == TimerMode.rest;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isRest)
          TimerRestSelector(
            restSec: state.config.restSec ?? TimerConfig.defaultRestSec,
          )
        else
          TimerCountdownSelector(value: state.countdownSec),
        const SizedBox(height: AppSpacing.xl),
        TimerGlassButton(
          primary: true,
          icon: Icons.play_arrow_rounded,
          label: l10n.timerStart,
          onPressed: () {
            HapticFeedback.mediumImpact();
            context.read<TimerCubit>().start();
          },
        ),
      ],
    );
  }
}
