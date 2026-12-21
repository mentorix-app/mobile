import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mentorix_app/core/theme/app_radii.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/timer/domain/timer_mode.dart';
import 'package:mentorix_app/features/timer/presentation/cubit/timer_cubit.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Счётчик раундов по тапу (For Time — текущий раунд «3 / 3», AMRAP — закрытые
/// раунды). Тап — следующий, долгое нажатие — отменить ошибочный.
class TimerRoundCounter extends StatelessWidget {
  const TimerRoundCounter({
    super.key,
    required this.mode,
    required this.value,
    this.total,
  });

  final TimerMode mode;
  final int value;
  final int? total;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ext = context.themeExt;
    final textTheme = Theme.of(context).textTheme;
    final cubit = context.read<TimerCubit>();
    final isForTime = mode == TimerMode.forTime;
    final valueText = isForTime && total != null ? '$value / $total' : '$value';
    return Semantics(
      button: true,
      label: '${isForTime ? l10n.timerRoundChip : l10n.timerRoundsChip} $valueText',
      hint: l10n.timerRoundCounterHint,
      excludeSemantics: true,
      child: Material(
        color: ext.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.component),
          side: BorderSide(color: ext.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            cubit.tapRound();
          },
          onLongPress: () {
            HapticFeedback.mediumImpact();
            cubit.undoRound();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: [
                // Крупный шрифт: подпись и число сжимаются, а не вылезают.
                Flexible(
                  flex: 3,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: ext.secondary,
                          borderRadius: BorderRadius.circular(AppRadii.component),
                        ),
                        child: Text(
                          isForTime ? l10n.timerRoundChip : l10n.timerRoundsChip,
                          style: textTheme.labelSmall?.copyWith(
                            color: ext.secondaryForeground,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Text(
                        valueText,
                        style: textTheme.headlineMedium?.copyWith(
                          color: ext.foreground,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  flex: 2,
                  child: Text(
                    isForTime ? l10n.timerTapNextRound : l10n.timerTapAddRound,
                    textAlign: TextAlign.end,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(color: ext.mutedForeground),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
