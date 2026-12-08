import 'package:flutter/material.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/timer/domain/timer_mode.dart';
import 'package:mentorix_app/features/timer/domain/timer_result.dart';
import 'package:mentorix_app/features/timer/presentation/timer_format.dart';
import 'package:mentorix_app/features/timer/presentation/widgets/timer_glass_button.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Итог: время (или CAP), раунды и действия. «Записать результат» — только
/// если экран открыли с колбэком; у таймера отдыха — «Ещё раз».
class TimerResultPanel extends StatelessWidget {
  const TimerResultPanel({
    super.key,
    required this.mode,
    required this.result,
    required this.onDone,
    this.onSave,
    this.onAgain,
  });

  final TimerMode mode;
  final TimerResult result;
  final VoidCallback onDone;
  final VoidCallback? onSave;
  final VoidCallback? onAgain;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ext = context.themeExt;
    final textTheme = Theme.of(context).textTheme;
    final rounds = result.rounds;
    final lines = [
      if (mode != TimerMode.rest) formatTimerMs(result.timeSec * 1000),
      if (result.isCapped) l10n.timerResultCapped,
      if (rounds != null && mode != TimerMode.rest) l10n.timerResultRounds(rounds),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (lines.isNotEmpty)
          Semantics(
            liveRegion: true,
            child: Column(
              children: [
                Text(
                  l10n.timerResultTitle,
                  style: textTheme.bodySmall?.copyWith(color: ext.mutedForeground),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  lines.join(' · '),
                  textAlign: TextAlign.center,
                  style: textTheme.headlineMedium,
                ),
              ],
            ),
          ),
        const SizedBox(height: AppSpacing.lg),
        if (onSave case final save?)
          TimerGlassButton(primary: true, label: l10n.timerResultSave, onPressed: save),
        if (onAgain case final again?)
          TimerGlassButton(
            primary: true,
            icon: Icons.replay_rounded,
            label: l10n.timerAgain,
            onPressed: again,
          ),
        const SizedBox(height: AppSpacing.sm),
        TimerGlassButton(label: l10n.timerResultDone, onPressed: onDone),
      ],
    );
  }
}
