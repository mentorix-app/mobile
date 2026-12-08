import 'package:mentorix_app/features/calendar/domain/failures/completions_failure.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Текст ошибки отметок. Исчерпывающий `switch`: новый подтип не
/// компилируется без текста.
extension CompletionsFailureMessage on CompletionsFailure {
  String message(AppLocalizations l10n) => switch (this) {
    CompletionsNetworkFailure() => l10n.todayErrorNetwork,
    CompletionsServerUnavailableFailure() => l10n.todayErrorServer,
    CompletionsTooManyRequestsFailure() => l10n.todayErrorTooManyRequests,
    CompletionsSessionExpiredFailure() => l10n.todayErrorSession,
    CompletionsNotFoundFailure() => l10n.calendarErrorNotFound,
    CompletionsInvalidRequestFailure() ||
    CompletionsUnknownFailure() => l10n.todayErrorGeneric,
  };
}
