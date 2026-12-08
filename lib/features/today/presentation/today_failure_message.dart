import 'package:mentorix_app/features/today/domain/failures/today_failure.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

extension TodayFailureMessage on TodayFailure {
  String message(AppLocalizations l10n) => switch (this) {
    TodayNetworkFailure() => l10n.todayErrorNetwork,
    TodaySessionExpiredFailure() => l10n.todayErrorSession,
    TodayUnavailableFailure() => l10n.todayErrorGeneric,
  };
}
