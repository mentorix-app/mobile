import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:mentorix_app/core/theme/app_spacing.dart';
import 'package:mentorix_app/core/theme/app_theme_extension.dart';
import 'package:mentorix_app/features/arena/arena_entry.dart';
import 'package:mentorix_app/features/arena/domain/arena_score_validator.dart';
import 'package:mentorix_app/features/arena/presentation/arena_score_format.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_number_stepper.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_result_draft.dart';
import 'package:mentorix_app/features/arena/presentation/widgets/arena_time_wheel.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Поля S-17 под `score_type`: колесо мм:сс и «Не уложился в кэп» → повторы;
/// раунды + повторы; кг с шагом 0,25; повторы, метры, ккал.
class ArenaResultForm extends StatelessWidget {
  const ArenaResultForm({super.key, required this.request, required this.draft});

  final ArenaResultRequest request;
  final ArenaResultDraft draft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ext = context.themeExt;
    final text = Theme.of(context).textTheme;
    final hint = text.bodySmall?.copyWith(color: ext.mutedForeground);
    final fromTimer = request.timerResult == null
        ? null
        : Text(l10n.arenaFromTimer, style: hint, textAlign: TextAlign.center);

    return switch (request.scoreType) {
      ScoreType.time => ValueListenableBuilder<bool>(
        valueListenable: draft.capped,
        builder: (context, capped, _) {
          final cap = request.timeCapSec;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (cap != null) ...[
                GlassSegmentedControl(
                  key: ValueKey(l10n.localeName),
                  useOwnLayer: true,
                  quality: GlassQuality.premium,
                  selectedIndex: capped ? 1 : 0,
                  onSegmentSelected: (i) {
                    HapticFeedback.selectionClick();
                    draft.capped.value = i == 1;
                  },
                  selectedTextStyle: TextStyle(
                    color: ext.foreground,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  unselectedTextStyle: TextStyle(
                    color: ext.mutedForeground,
                    fontSize: 14,
                  ),
                  segments: [
                    GlassSegment(label: l10n.arenaTimeFinished),
                    GlassSegment(label: l10n.arenaTimeCapped),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              if (capped && cap != null) ...[
                ArenaNumberStepper(
                  controller: draft.primary,
                  label: l10n.arenaCappedQuestion(ArenaScoreFormat.duration(cap)),
                  max: ArenaScoreValidator.maxCappedReps,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(l10n.arenaCappedHint, style: hint),
              ] else ...[
                ArenaTimeWheel(
                  minutes: draft.minutes,
                  seconds: draft.seconds,
                  maxMinutes: cap != null
                      ? cap ~/ 60
                      : ArenaScoreValidator.maxTimeSec ~/ 60,
                ),
                ?fromTimer,
              ],
            ],
          );
        },
      ),
      ScoreType.roundsReps => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ArenaNumberStepper(
            controller: draft.primary,
            label: l10n.arenaRoundsLabel,
            max: ArenaScoreValidator.maxRounds,
          ),
          const SizedBox(height: AppSpacing.md),
          ArenaNumberStepper(
            controller: draft.secondary,
            label: l10n.arenaRoundRepsLabel,
            max: ArenaScoreValidator.maxRoundReps,
          ),
          const SizedBox(height: AppSpacing.sm),
          ListenableBuilder(
            listenable: Listenable.merge([draft.primary, draft.secondary]),
            builder: (context, _) {
              final score = draft.score(ScoreType.roundsReps);
              return Text(
                [
                  ?fromTimer?.data,
                  if (score != null)
                    l10n.arenaTotal(
                      ArenaScoreFormat.format(score, ScoreType.roundsReps, l10n),
                    ),
                ].join('  '),
                style: hint,
                textAlign: TextAlign.center,
              );
            },
          ),
        ],
      ),
      ScoreType.reps => ArenaNumberStepper(
        controller: draft.primary,
        label: l10n.arenaRepsLabel,
        min: 1,
        max: ArenaScoreValidator.maxReps,
      ),
      ScoreType.loadKg => ArenaNumberStepper(
        controller: draft.primary,
        label: l10n.arenaLoadLabel,
        step: ArenaScoreValidator.loadStepKg,
        min: ArenaScoreValidator.minLoadKg,
        max: ArenaScoreValidator.maxLoadKg,
        decimal: true,
      ),
      ScoreType.distanceM => ArenaNumberStepper(
        controller: draft.primary,
        label: l10n.arenaDistanceLabel,
        step: 100,
        min: 1,
        max: ArenaScoreValidator.maxDistanceM,
      ),
      ScoreType.calories => ArenaNumberStepper(
        controller: draft.primary,
        label: l10n.arenaCaloriesLabel,
        min: 1,
        max: ArenaScoreValidator.maxCalories,
      ),
    };
  }
}
