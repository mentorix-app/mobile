import 'package:mentorix_app/features/health/domain/failures/health_failure.dart';
import 'package:mentorix_app/l10n/generated/app_localizations.dart';

/// Локализованный текст ошибки. Список исчерпывающий (без `_`).
extension HealthFailureMessage on HealthFailure {
  String message(AppLocalizations l10n) => switch (this) {
    HealthNetworkFailure() => l10n.errorNetwork,
    HealthServerUnavailableFailure() => l10n.errorServerUnavailable,
    HealthTooManyRequestsFailure() => l10n.errorTooManyRequests,
    HealthSessionExpiredFailure() => l10n.errorSessionExpired,
    HealthNotInstalledFailure() => l10n.healthErrorNotInstalled,
    HealthNotSupportedFailure() => l10n.healthErrorNotSupported,
    HealthAccessDeniedFailure() => l10n.healthErrorDenied,
    HealthReadFailure() => l10n.healthErrorRead,
    HealthUnknownFailure() => l10n.errorUnknown,
  };
}
