import 'package:mentorix_app/features/arena/domain/arena_score_validator.dart';
import 'package:mentorix_app/features/arena/presentation/arena_score_format.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Текст ошибки проверки результата. Список исчерпывающий.
extension ArenaScoreErrorMessage on ArenaScoreError {
  String message(AppLocalizations l10n, {int? timeCapSec}) => switch (this) {
    ArenaScoreError.missingValue => l10n.arenaErrorMissing,
    ArenaScoreError.timeOutOfRange => l10n.arenaErrorTimeRange,
    ArenaScoreError.timeOverCap => l10n.arenaErrorTimeOverCap(
      ArenaScoreFormat.duration(timeCapSec ?? 0),
    ),
    ArenaScoreError.capNotAllowed => l10n.arenaErrorCapNotAllowed,
    ArenaScoreError.cappedRepsOutOfRange => l10n.arenaErrorCappedReps,
    ArenaScoreError.roundsOutOfRange => l10n.arenaErrorRounds,
    ArenaScoreError.roundRepsOutOfRange => l10n.arenaErrorRoundReps,
    ArenaScoreError.repsOutOfRange => l10n.arenaErrorReps,
    ArenaScoreError.loadOutOfRange => l10n.arenaErrorLoad,
    ArenaScoreError.loadStep => l10n.arenaErrorLoadStep,
    ArenaScoreError.distanceOutOfRange => l10n.arenaErrorDistance,
    ArenaScoreError.caloriesOutOfRange => l10n.arenaErrorCalories,
    ArenaScoreError.noteTooLong => l10n.arenaErrorNoteTooLong,
  };
}
