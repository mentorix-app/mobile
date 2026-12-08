import 'package:mentorix_app/core/logging/debug_log.dart';
import 'package:mentorix_app/features/arena/domain/failures/arena_failure.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Локализованный текст ошибки Арены. Список исчерпывающий (без `_`).
extension ArenaFailureMessage on ArenaFailure {
  String message(AppLocalizations l10n, {bool? debug}) {
    final info = (debug ?? DebugLog.enabled) ? details?.summary : null;
    final text = _text(l10n);
    return info == null || info.isEmpty ? text : '$text ($info)';
  }

  String _text(AppLocalizations l10n) => switch (this) {
    ArenaNetworkFailure() => l10n.errorNetwork,
    ArenaServerUnavailableFailure() => l10n.errorServerUnavailable,
    ArenaTooManyRequestsFailure() => l10n.errorTooManyRequests,
    ArenaSessionExpiredFailure() => l10n.errorSessionExpired,
    ArenaInvalidRequestFailure() => l10n.errorInvalidRequest,
    ArenaUnknownFailure() => l10n.errorUnknown,
    ArenaNotFoundFailure() => l10n.arenaErrorNotFound,
    ArenaInvalidScoreFailure() => l10n.arenaErrorInvalidScore,
    ArenaProgramChangedFailure() => l10n.arenaErrorProgramChanged,
    ArenaLockedFailure() => l10n.arenaErrorLocked,
    ArenaOwnResultFailure() => l10n.arenaErrorOwnResult,
  };
}
